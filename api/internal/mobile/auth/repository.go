package auth

import (

	//community package
	// "fmt"
	"github.com/jmoiron/sqlx"

	// Internal packages
	error_responses "elearning-social-platform/api/pkg/responses"
)

type AuthRepo interface {
	Login(username string) (*Auth, *error_responses.ErrorResponse)
	UpdatePasswordHash(userID int, passwordHash string) *error_responses.ErrorResponse
	UpdateLoginSession(userID int64, loginSession string) *error_responses.ErrorResponse
	CheckDatabaseLoginSession(userID int64, loginSession string) (*Auth, *error_responses.ErrorResponse)
}

type AuthRepoImpl struct {
	db *sqlx.DB
}

func NewAuthRepoImpl(db *sqlx.DB) AuthRepo {
	return &AuthRepoImpl{db: db}
}

func (r *AuthRepoImpl) Login(username string) (*Auth, *error_responses.ErrorResponse) {
	msg := error_responses.ErrorResponse{}

	var user Auth
	err := r.db.Get(&user,
		`SELECT id, user_name, password, role_id
		 FROM tbl_users
		 WHERE user_name = $1 AND deleted_at IS NULL
		 LIMIT 1`,
		username,
	)

	if err != nil {
		return nil, msg.NewErrorResponse("invalid_credentials", err)
	}

	return &user, nil
}

func (r *AuthRepoImpl) UpdatePasswordHash(userID int, passwordHash string) *error_responses.ErrorResponse {
	msg := error_responses.ErrorResponse{}
	if _, err := r.db.Exec(`UPDATE tbl_users SET password = $1, updated_at = NOW() WHERE id = $2`, passwordHash, userID); err != nil {
		return msg.NewErrorResponse("database_error", err)
	}
	return nil
}

func (r *AuthRepoImpl) UpdateLoginSession(userID int64, loginSession string) *error_responses.ErrorResponse {
	msg := error_responses.ErrorResponse{}
	_, err := r.db.Exec(
		`UPDATE tbl_users SET login_session = $1, last_login = NOW() WHERE id = $2`,
		loginSession, userID,
	)
	if err != nil {
		return msg.NewErrorResponse("database_error", err)
	}

	//build cache redis
	// Set redis data
	// key := fmt.Sprintf("user_info_id:%d", user.ID)
	// rdb := redis_util.NewRedisUtil(a.redis)
	// rdb.SetCacheKey(key, claims, context.Background())

	return nil
}

func (r *AuthRepoImpl) CheckDatabaseLoginSession(userID int64, loginSession string) (*Auth, *error_responses.ErrorResponse) {
	msg := error_responses.ErrorResponse{}

	var user Auth
	err := r.db.Get(&user,
		`SELECT id, user_name, role_id, login_session
		 FROM tbl_users
		 WHERE id = $1 AND login_session = $2 AND deleted_at IS NULL
		 LIMIT 1`,
		userID, loginSession,
	)
	if err != nil {
		return nil, msg.NewErrorResponse("invalid_session", err)
	}

	return &user, nil
}
