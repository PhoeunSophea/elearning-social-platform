package user

import (
	// Community package
	"fmt"
	"os"
	"strconv"
	"strings"
	"time"

	"github.com/gofiber/fiber/v3"
	"github.com/google/uuid"
	"github.com/jmoiron/sqlx"

	"elearning-social-platform/api/pkg/logs"
	"elearning-social-platform/api/pkg/share"
	"elearning-social-platform/api/pkg/sql"
	"elearning-social-platform/api/pkg/utls"
)

// Mirrors the auth table
type User struct {
	Id           int        `json:"id" db:"id"`
	FirstName    *string    `json:"first_name" db:"first_name"`
	LastName     *string    `json:"last_name" db:"last_name"`
	UserName     string     `json:"user_name" db:"user_name"`
	Email        *string    `json:"email" db:"email"`
	AvatarUrl    *string `json:"avatar_url" db:"avatar_url"` 
	CoverUrl     *string    `json:"cover_url" db:"cover_url"`
	RoleName     string     `json:"role_name" db:"role_name"`
	Password     string     `json:"-" db:"password"`
	RoleId       int        `json:"role_id" db:"role_id"`
	IsAdmin      bool       `json:"is_admin" db:"is_admin"`
	LoginSession *string    `json:"login_session" db:"login_session"`
	LastLogin    *time.Time `json:"last_login" db:"last_login"`
	CurrencyId   *int       `json:"currency_id" db:"currency_id"`
	LanguageId   *int       `json:"language_id" db:"language_id"`
	StatusId     *int       `json:"status_id" db:"status_id"`
	Order        *int       `json:"order" db:"order"`
	CreatedBy    *int       `json:"created_by" db:"created_by"`
	CreatedAt    time.Time  `json:"created_at" db:"created_at"`
	UpdatedBy    *int       `json:"updated_by" db:"updated_by"`
	UpdatedAt    *time.Time `json:"updated_at" db:"updated_at"`
	DeletedBy    *int       `json:"deleted_by" db:"deleted_by"`
	DeletedAt    *time.Time `json:"deleted_at" db:"deleted_at"`
}

// Request for creating a user
type UserCreateRequest struct {
	ID        int    `json:"id"`
	FirstName string `json:"first_name" validate:"required"`
	LastName  string `json:"last_name" validate:"required"`
	UserName  string `json:"user_name" validate:"required,min=4"`
	Email     string `json:"email" validate:"required,email"`
	Password  string `json:"password,omitempty" validate:"required,min=8"`
	RoleName  string `json:"role_name"`
	RoleId    int    `json:"role_id" validate:"required"`
	IsAdmin   bool   `json:"is_admin"`
	StatusId  uint8  `json:"status_id"`
	CreatedBy int    `json:"created_by"`
}

// Request for updating a user
type UpdateUserRequest struct {
	FirstName string `json:"first_name"`
	LastName  string `json:"last_name"`
	UserName  string `json:"user_name"`
	Email     string `json:"email"`
	Password  string `json:"password"`
	RoleName  string `json:"role_name"`
	RoleId    int    `json:"role_id"`
	StatusId  int    `json:"status_id"`
}

func (r *UpdateUserRequest) bind(c fiber.Ctx, v *utls.Validator) error {
	if err := c.Bind().Body(r); err != nil {
		return err
	}
	if err := v.Validate(r); err != nil {
		return err
	}
	return nil
}

// UserResponse is the API response struct for user data.
type UserResponse struct {
	Users []User `json:"users"`
	Total int
}

type UserShowRequest struct {
	PageOption share.Paging   `json:"paging_options" query:"paging_options"`
	Sorts      []share.Sort   `json:"sorts,omitempty" query:"sorts"`
	Filters    []share.Filter `json:"filters.omitempty" query:"filters"`
	Search     string         `json:"q,omitempty" query:"q"`
	CurrencyID int            `json:"currency_id,omitempty" query:"currency_id"`
}

type PagingRequest struct {
	Page    int `query:"page" validate:"min=1"`
	PerPage int `query:"per_page" validate:"min=1,max=100"`
}

func (u *UserShowRequest) bind(c fiber.Ctx, v *utls.Validator) error {
	if err := c.Bind().Query(u); err != nil {
		return err
	}

	if u.PageOption.Page == 0 {
		u.PageOption.Page = 1
	}
	if u.PageOption.Perpage == 0 {
		u.PageOption.Perpage = 20
	}

	for i := range u.Filters {
		// request takes &filters[index][value]= int,
		value := c.Query(fmt.Sprintf("filters[%d][value]", i))
		if intValue, err := strconv.Atoi(value); err == nil {
			u.Filters[i].Value = intValue
		} else if boolValue, err := strconv.ParseBool(value); err == nil {
			u.Filters[i].Value = boolValue
		} else {
			u.Filters[i].Value = value
		}
	}
	if u.Search == "" {
		u.Search = c.Query("q")
	}
	if u.CurrencyID == 0 {
		if v := strings.TrimSpace(c.Query("currency_id")); v != "" {
			if n, err := strconv.Atoi(v); err == nil {
				u.CurrencyID = n
			}
		}
	}

	if err := v.Validate(u); err != nil {
		return err
	}
	return nil
}

func (r *UserCreateRequest) bind(c fiber.Ctx, v *utls.Validator) error {
	if err := c.Bind().Body(r); err != nil {
		return err
	}
	if err := v.Validate(r); err != nil {
		return err
	}
	return nil
}

func (u *User) New(userReq *UserCreateRequest, uCtx *share.UserContext, db_pool *sqlx.DB) error {
	if uCtx.RoleID > userReq.RoleId {
		return fmt.Errorf("Your role can not create this user")
	}

	login_session, err := uuid.NewV7()
	if err != nil {
		logs.NewCustomLog("get_uuid_failed", err.Error(), "error")
		return err
	}

	app_timezone := os.Getenv("TIME_ZONE")
	location, err := time.LoadLocation(app_timezone)
	if err != nil {
		return fmt.Errorf("failed to load location: %w", err)
	}
	local_now := time.Now().In(location)

	userName := strings.TrimSpace(userReq.UserName)
	is_username, err := sql.IsExits("tbl_users", "user_name", userName, db_pool)
	if err != nil {
		return err
	} else {
		if is_username {
			return fmt.Errorf("username:`%s` already exists", userReq.UserName)
		}
	}

	createdByID, err := sql.GetUserIdByField("tbl_users", "user_name", uCtx.UserName, db_pool)
	if err != nil {
		return err
	}

	u.FirstName = &userReq.FirstName
	u.LastName = &userReq.LastName
	u.UserName = userName
	u.Password = userReq.Password
	u.Email = &userReq.Email
	u.RoleName = userReq.RoleName
	u.RoleId = userReq.RoleId
	u.IsAdmin = userReq.IsAdmin
	sid := int(userReq.StatusId)
	u.StatusId = &sid
	sessionStr := login_session.String()
	u.LoginSession = &sessionStr
	u.CreatedBy = createdByID
	u.CreatedAt = local_now

	return nil
}

type RegisterRequest struct {
	FirstName string `json:"first_name" validate:"required"`
	LastName  string `json:"last_name" validate:"required"`
	Username  string `json:"username" validate:"required,min=4"`
	Email     string `json:"email" validate:"required,email"`
	Password  string `json:"password" validate:"required,min=6"`
}

func (r *RegisterRequest) bind(c fiber.Ctx, v *utls.Validator) error {
	if err := c.Bind().Body(r); err != nil {
		return err
	}
	if err := v.Validate(r); err != nil {
		return err
	}
	return nil
}

type RegisterResponse struct {
	Id        int    `json:"id"`
	FirstName string `json:"first_name"`
	LastName  string `json:"last_name"`
	Username  string `json:"username"`
	Email     string `json:"email"`
}

type UpdateProfileRequest struct {
	FirstName string `form:"first_name" json:"first_name"`
	LastName  string `form:"last_name" json:"last_name"`
	UserName  string `form:"user_name" json:"user_name"`
	AvatarUrl string `form:"-" json:"-"` 
	CoverUrl  string `form:"-" json:"-"`
}

type Follow struct {
	Id          int       `json:"id" db:"id"`
	FollowerId  int       `json:"follower_id" db:"follower_id"`
	FollowingId int       `json:"following_id" db:"following_id"`
	CreatedAt   time.Time `json:"created_at" db:"created_at"`
}

type ProfileResponse struct {
	*User
	Posts       int  `json:"posts"`
	Following   int  `json:"following"`
	Followers   int  `json:"followers"`
	IsFollowing bool `json:"is_following"`
	IsFollowedBy bool `json:"is_followed_by"`
	IsMe        bool `json:"is_me"`
}

// type UpdateProfileRequest struct {
// 	FirstName string `json:"first_name"`
// 	LastName  string `json:"last_name"`
// 	UserName  string `json:"user_name" validate:"omitempty,min=4"`
// 	Bio       string `json:"bio"`
// 	Location  string `json:"location"`
// 	AvatarUrl string `json:"avatar_url"`
// 	CoverUrl  string `json:"cover_url"`
// }

// func (r *UpdateProfileRequest) bind(c fiber.Ctx, v *utls.Validator) error {
// 	if err := c.Bind().Body(r); err != nil {
// 		return err
// 	}
// 	if err := v.Validate(r); err != nil {
// 		return err
// 	}
// 	return nil
// }
