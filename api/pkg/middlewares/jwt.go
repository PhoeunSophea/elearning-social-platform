package middlewares

import (
	"fmt"
	"elearning-social-platform/api/internal/mobile/auth"
	response "elearning-social-platform/api/pkg/http"
	types "elearning-social-platform/api/pkg/share"
	"elearning-social-platform/api/pkg/translate"
	"log"
	"net/http"
	"os"
	"strconv"
	"strings"
	"time"

	jwtware "github.com/gofiber/contrib/v3/jwt"
	"github.com/gofiber/fiber/v3"
	"github.com/golang-jwt/jwt/v5"
	"github.com/jmoiron/sqlx"
	"github.com/joho/godotenv"
	"github.com/redis/go-redis/v9"
)

func NewJwtMinddleWare(app *fiber.App, db_pool *sqlx.DB, redis *redis.Client) {
	errs := godotenv.Load()
	if errs != nil {
		log.Fatalf("Error loading .env file")
	}
	secret_key := jwtSecret()

	app.Use(func(c fiber.Ctx) error {
		if websocketUpgrade := c.Get("Upgrade"); websocketUpgrade == "websocket" {
			webSocketProtocol := c.Get("Sec-webSocket-Protocol")
			if webSocketProtocol == "" {
				return c.Status(http.StatusUnauthorized).JSON(fiber.Map{
					"error": "Missing WebSocket protocol for authentication",
				})
			}

			parts := strings.Split(webSocketProtocol, ",")
			if len(parts) != 2 || strings.TrimSpace(parts[0]) != "Bearer" {
				return c.Status(http.StatusUnauthorized).JSON(fiber.Map{
					"error": "Invalid webSocket protocal authenticaion format",
				})
			}

			tokenString := strings.TrimSpace(parts[1])

			token, err := jwt.Parse(tokenString, func(token *jwt.Token) (interface{}, error) {
				if _, ok := token.Method.(*jwt.SigningMethodHMAC); !ok {
					return nil, fmt.Errorf("unexpected signing method")
				}
				return []byte(secret_key), nil
			})
			if err != nil || !token.Valid {
				return authJSONError(c, http.StatusUnauthorized, "invalidToken", -500, err)
			}

			c.Locals("jwt_data", token)
			c.Set("Sec-WebSocket-Protocol", "Bearer")
			return c.Next()
		}

		return jwtware.New(jwtware.Config{
			SigningKey: jwtware.SigningKey{Key: []byte(secret_key)},
			ErrorHandler: func(c fiber.Ctx, err error) error {
				return authJSONError(c, http.StatusUnauthorized, "invalidToken", -500, err)
			},
			SuccessHandler: func(c fiber.Ctx) error {
				if token := jwtware.FromContext(c); token != nil {
					c.Locals("jwt_data", token)
				}
				return c.Next()
			},
		})(c)
	})

	app.Use(func(c fiber.Ctx) error {
		user_token, ok := c.Locals("jwt_data").(*jwt.Token)
		if !ok || user_token == nil {
			return authJSONError(c, http.StatusUnauthorized, "invalidToken", -500, fmt.Errorf("jwt token missing from context"))
		}
		uclaim := user_token.Claims.(jwt.MapClaims)

		if websocketUpgrade := c.Get("Upgrade"); websocketUpgrade == "websocket" {
			return handleUserContext(c, uclaim, db_pool, redis)
		}
		return handleUserContext(c, uclaim, db_pool, redis)
	})
}

func handleUserContext(c fiber.Ctx, uclaim jwt.MapClaims, db *sqlx.DB, redis *redis.Client) error {

	login_session, ok := stringClaim(uclaim, "login_session")
	if !ok || login_session == "" {
		return authJSONError(c, http.StatusUnprocessableEntity, "loginSessionMissing", -500, fmt.Errorf("login session missing"))
	}
	userID, ok := int64Claim(uclaim, "user_id")
	if !ok {
		return authJSONError(c, http.StatusUnauthorized, "invalidToken", -500, fmt.Errorf("user_id claim missing"))
	}
	userName, ok := stringClaim(uclaim, "user_name")
	if !ok {
		userName, ok = stringClaim(uclaim, "username")
		if !ok {
			return authJSONError(c, http.StatusUnauthorized, "invalidToken", -500, fmt.Errorf("user_name claim missing"))
		}
	}
	roleID, ok := floatClaim(uclaim, "role_id")
	if !ok {
		return authJSONError(c, http.StatusUnauthorized, "invalidToken", -500, fmt.Errorf("role_id claim missing"))
	}
	exp, ok := floatClaim(uclaim, "exp")
	if !ok {
		return authJSONError(c, http.StatusUnauthorized, "invalidToken", -500, fmt.Errorf("exp claim missing"))
	}

	uCtx := types.UserContext{
		UserID:       userID,
		UserName:     userName,
		RoleID:       int(roleID),
		LoginSession: login_session,
		Exp:          time.Unix(int64(exp), 0),
		UserAgent:    c.Get("User-Agent", "unknown"),
		Ip:           c.IP(),
	}
	c.Locals("UserContext", uCtx)

	sv := auth.NewAuthServiceImpl(db, redis)
	success, err := sv.CheckSession(login_session, uCtx.UserID)
	if err != nil || !success {
		if err == nil {
			err = fmt.Errorf("login session is invalid")
		}
		return authJSONError(c, http.StatusUnauthorized, "loginSessionInvalid", -500, err)
	}

	return c.Next()
}

func jwtSecret() string {
	secret := os.Getenv("JWT_SECRET_KEY")
	if secret == "" {
		secret = os.Getenv("JWT_SECRET")
	}
	return secret
}

func authJSONError(c fiber.Ctx, status int, messageID string, code int, err error) error {
	msg := translate.Translate(c, messageID)
	if err == nil {
		err = fmt.Errorf("%s", msg)
	}
	return c.Status(status).JSON(response.NewResponseError(msg, code, err))
}

func stringClaim(claims jwt.MapClaims, key string) (string, bool) {
	value, ok := claims[key].(string)
	return value, ok
}

func floatClaim(claims jwt.MapClaims, key string) (float64, bool) {
	switch value := claims[key].(type) {
	case float64:
		return value, true
	case int:
		return float64(value), true
	default:
		return 0, false
	}
}

func int64Claim(claims jwt.MapClaims, key string) (int64, bool) {
	v, ok := claims[key]
	if !ok {
		return 0, false
	}
	switch value := v.(type) {
	case float64:
		return int64(value), true
	case int64:
		return value, true
	case int:
		return int64(value), true
	case string:
		if n, err := strconv.ParseInt(value, 10, 64); err == nil {
			return n, true
		}
		return 0, false
	default:
		return 0, false
	}
}
