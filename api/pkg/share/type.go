package share

import (
	"os"
	"time"

	"github.com/golang-jwt/jwt/v5"
)

type UserFromCreate struct {
	FistName    string
	LastName    string
	Nationality Nationality
}

type UserFromUpdate struct {
	ID            int64
	FistName      string
	LastName      string
	NationalityID int
	Nationality   Nationality
}

type Nationality struct {
	ID    int64
	value string
}

type UserContext struct {
	UserID       int64     `json:"user_id"`
	UserName     string    `json:"user_name"`
	LoginSession string    `json:"login_session"`
	Exp          time.Time `json:"exp"`
	UserAgent    string    `json:"user_agent"`
	Ip           string    `json:"ip"`
	RoleID       int       `json:"role_id"`
}

type Paging struct {
	Page    int `json:"page" query:"page" validate:"required,min=1"`
	Perpage int `json:"per_page" query:"per_page" validate:"required,min=1"`
}

// sort products column price and asc to desc
type Sort struct {
	Property  string `json:"property" validate:"required"`                 // column database tables
	Direction string `json:"direction" validate:"required,oneof=asc desc"` //keyword database  taable	ORDER BY asc desc
}

// Search products or filter
type Filter struct {
	Property string      `json:"property" validate:"required" query:"property"` // column database table
	Value    interface{} `json:"value" validate:"required" query:"value"`       //value data imn row table
}

type Status struct {
	ID   int    `json:"id"`
	Name string `json:"name"`
}

// StatusData contains predefined status values.
var StatusData = []Status{
	{ID: 1, Name: "Active"},
	{ID: 2, Name: "Inactive"},
	{ID: 3, Name: "Suspended"},
	{ID: 4, Name: "Deleted"},
}

func GenerateToken(userID int64, userName string, loginSession string, roleID int) (string, time.Time, error) {

	expirationTime := time.Now().Add(24 * time.Hour)

	claims := jwt.MapClaims{
		"user_id":       userID,
		"user_name":     userName,
		"login_session": loginSession,
		"exp":           expirationTime.Unix(),
		"role_id":       roleID,
	}

	token := jwt.NewWithClaims(jwt.SigningMethodHS256, claims)

	secret := os.Getenv("JWT_SECRET_KEY")
	if secret == "" {
		secret = os.Getenv("JWT_SECRET")
	}
	tokenString, err := token.SignedString([]byte(secret))
	if err != nil {
		return "", time.Time{}, err
	}

	return tokenString, expirationTime, nil
}
