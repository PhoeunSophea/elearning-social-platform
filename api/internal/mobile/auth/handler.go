package auth

import (
	// Commnunity Pacakges
	"fmt"

	"github.com/gofiber/fiber/v3"
	"github.com/jmoiron/sqlx"
	"github.com/redis/go-redis/v9"

	// Internal Packages
	contants "elearning-social-platform/api/pkg/constants"
	response "elearning-social-platform/api/pkg/http"
	"elearning-social-platform/api/pkg/translate"
	"elearning-social-platform/api/pkg/utls"
)

type AuthHandler struct {
	Services AuthService
	db       *sqlx.DB
}

func NewAuthHandler(a *fiber.App, db *sqlx.DB, rdb *redis.Client) *AuthHandler { //for export use in other
	s := NewAuthServiceImpl(db, rdb)
	return &AuthHandler{
		Services: s,
		db:       db,
	}
}

// handler -> service -> repository
// functions reciver that point to AuthHandler struct
// payload = http body response // request
func (a *AuthHandler) Login(c fiber.Ctx) error { //ការ declare vaible 3 jea struct
	fmt.Printf("Body: %s\n", c.Body())

	req := &AuthRequest{}
	// validator is dev package,
	v := utls.NewValidator()
	if err := req.bind(c, v); err != nil {
		return err
	}

	rs, e := a.Services.Login(req.Username, req.Password) //យក data ពី AuthRequest នៅក្នុង model

	// conditions for database error
	if e != nil {
		msg, e_msg := translate.TranslateWithError(c, e.MessageID)
		if e_msg != nil {
			return c.Status(fiber.StatusBadRequest).JSON(
				response.NewResponseError(
					e_msg.Err.Error(),
					contants.Translate_Failed,
					e_msg.Err,
				),
			)
		}
		c.Status(fiber.StatusInternalServerError)
		return c.Status(fiber.StatusBadRequest).JSON(
			response.NewResponseError(
				msg,
				contants.Login_failed,
				e.Err,
			),
		)
	} else {
		msg, e_msg := translate.TranslateWithError(c, "login_success")
		if e_msg != nil {
			return c.Status(fiber.StatusBadRequest).JSON(
				response.NewResponseError(
					e_msg.Err.Error(),
					contants.Translate_Failed,
					e_msg.Err,
				),
			)
		}
		return c.Status(fiber.StatusOK).JSON(
			response.NewResponse(msg, contants.Login_success, rs),
		)
	}
}

// func (h *AuthHandler) Show(c fiber.Ctx) error {

// 	var users []Auth

// 	err := h.db.Select(&users, `
//     SELECT id, first_name, last_name, user_name
//     FROM tbl_users
//   `)
// 	if err != nil {
// 		return c.Status(500).JSON(fiber.Map{
// 			"error": "cannot fetch users",
// 		})
// 	}

// 	return c.JSON(fiber.Map{
// 		"message": "Show all users",
// 		"data":    users,
// 	})
// }
