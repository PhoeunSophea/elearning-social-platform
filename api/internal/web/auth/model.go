package auth

import (
	// Commnunity Pacakges
	"elearning-social-platform/api/pkg/utls"
	"time"

	// Internal Packages
	"github.com/gofiber/fiber/v3"
)

// One struct = 1 table name, if database  tb_user have 100 fields, struct auth MUST have 100  also
type Auth struct {
	ID           int        `json:"id" db:"id"`
	FirstName    *string    `json:"first_name" db:"first_name"`
	LastName     *string    `json:"last_name" db:"last_name"`
	UserName     string     `json:"user_name" db:"user_name"`
	Email        *string    `json:"email" db:"email"`
	Password     string     `json:"password" db:"password"`
	RoleName     string     `json:"role_name" db:"role_name"`
	RoleID       int        `json:"role_id" db:"role_id"`
	IsAdmin      bool       `json:"is_admin" db:"is_admin"`
	LoginSession *string    `json:"login_session" db:"login_session"`
	LastLogin    *time.Time `json:"last_login" db:"last_login"`
	CurrencyID   *int       `json:"currency_id" db:"currency_id"`
	LanguageID   *int       `json:"language_id" db:"language_id"`
	StatusID     *int       `json:"status_id" db:"status_id"`
	Order        int        `json:"order" db:"order"`
	Created_by   int        `json:"created_by" db:"created_by"`
	Created_at   time.Time  `json:"created_at" db:"created_at"`
	Updated_by   int        `json:"updated_by" db:"updated_by"`
	Updated_at   *time.Time `json:"updated_at" db:"updated_at"`
	Deleted_by   int        `json:"deleted_by" db:"deleted_by"`
	Deleted_at   *time.Time `json:"deleted_at" db:"deleted_at"`
}
type LoginRequest struct {
	Username string `json:"username"`
	Password string `json:"password"`
}

type AuthRequest struct {
	Username string `json:"username" validate:"required,min=4"`
	Password string `json:"password" validate:"required"`
}

// functions bind purpose is to be able to add 2+ specail validate , or over standard,
// icase there is more to validated with database......
func (r *AuthRequest) bind(c fiber.Ctx, v *utls.Validator) error {
	if err := c.Bind().Body(&r); err != nil {
		return err
	}
	if err := v.Validate(r); err != nil {
		return err
	}
	return nil
}

type AuthRespone struct {
	//tag field( is a function )
	IsSucces bool   `json:"is_success"`
	Username string `json:"username"`
	Password string `json:"password"`
}

type AuthLoginReponse struct {
	Auth struct {
		Token     string `json:"token"`
		TokenType string `json:"token_type"`
	} `json:"auth"`
}
