package user

import (
	"database/sql"
	"fmt"
	"strings"

	error_responses "elearning-social-platform/api/pkg/responses"
	"elearning-social-platform/api/pkg/share"
	custom_sql "elearning-social-platform/api/pkg/sql"

	"github.com/jmoiron/sqlx"
	"golang.org/x/crypto/bcrypt"
)

type UserRepo interface {
	Show(u UserShowRequest) (*UserResponse, *error_responses.ErrorResponse)
	ShowOne(id int) (*UserResponse, *error_responses.ErrorResponse)
	GetProfile(id int) (*User, *error_responses.ErrorResponse) 
	GetUserStats(userID int) (posts int, following int, followers int, err error)  
	UpdateProfile(id int, req UpdateProfileRequest) error
	Create(req *UserCreateRequest, uCtx *share.UserContext) *error_responses.ErrorResponse
	Update(id int, req UpdateUserRequest) error
	Delete(id int) error
	Register(req RegisterRequest) (*RegisterResponse, *error_responses.ErrorResponse)
	Follow(followerID, followingID int) *error_responses.ErrorResponse
	IsFollowing(followerID, targetID int) (bool, error)
	IsFollowedBy(currentUserID, targetID int) (bool, error)
	Unfollow(followerID, followingID int) *error_responses.ErrorResponse
	ShowFollowing(currentUserID int, search string, limit int) ([]User, *error_responses.ErrorResponse)
}

type UserRepoImpl struct {
	db *sqlx.DB
}

func NewUserRepoImpl(db *sqlx.DB) *UserRepoImpl {
	return &UserRepoImpl{db: db}
}

func (r *UserRepoImpl) Show(userRequest UserShowRequest) (*UserResponse, *error_responses.ErrorResponse) {
	var per_page = userRequest.PageOption.Perpage
	var page = userRequest.PageOption.Page
	var limit_clause string
	if page > 0 && per_page > 0 {
		var offset = (page - 1) * per_page
		limit_clause = fmt.Sprintf(" LIMIT %d OFFSET %d", per_page, offset)
	}
	var sql_orderby = custom_sql.BuildSQLSort(userRequest.Sorts)

	sql_filters, args_filters := custom_sql.BuildSQLFilter(userRequest.Filters)
	if len(args_filters) > 0 {
		sql_filters = " AND " + sql_filters
	}

	if searchClause, searchArgs := custom_sql.BuildSQLSearch(
		[]string{"u.user_name", "u.first_name", "u.last_name", "u.email"},
		userRequest.Search, len(args_filters)+1,
	); searchClause != "" {
		sql_filters += " AND " + searchClause
		args_filters = append(args_filters, searchArgs...)
	}

	msg := error_responses.ErrorResponse{}

	var total int
	countQuery := fmt.Sprintf(
		`SELECT COUNT(*) FROM tbl_users u WHERE deleted_at IS NULL %s`,
		sql_filters)
	err := r.db.Get(&total, countQuery, args_filters...)
	if err != nil {
		return nil, msg.NewErrorResponse("database_error", err)
	}

		var users []User
	query := fmt.Sprintf(
		`SELECT id, user_name, first_name, last_name, email, avatar_url, role_name, role_id, is_admin,
     login_session, last_login, currency_id, language_id, status_id, created_at, updated_at
     FROM tbl_users u
    WHERE deleted_at IS NULL
    %s %s %s`, sql_filters, sql_orderby, limit_clause)

	// fmt.Printf(query)

	err = r.db.Select(&users, query, args_filters...)
	if err != nil {
		return nil, msg.NewErrorResponse("database_error", err)
	}
	return &UserResponse{Users: users,
		Total: total}, nil
}

func (r *UserRepoImpl) ShowOne(id int) (*UserResponse, *error_responses.ErrorResponse) {
	msg := error_responses.ErrorResponse{}

	var user User
	err := r.db.Get(&user,
		`SELECT id, user_name, first_name, last_name, email, avatar_url, role_name, role_id, is_admin,
		login_session, last_login, currency_id, language_id, status_id, created_at, updated_at
		 FROM tbl_users WHERE id = $1 AND deleted_at IS NULL LIMIT 1`, id,
	)
	if err != nil {
		return nil, msg.NewErrorResponse("user_not_found", err)
	}
	return &UserResponse{
		Users: []User{user}, Total: 1,
	}, nil
}

func (r *UserRepoImpl) GetProfile(id int) (*User, *error_responses.ErrorResponse) {
	msg := error_responses.ErrorResponse{}

	var user User
	err := r.db.Get(&user,
		`SELECT id, user_name, first_name, last_name, email, avatar_url, cover_url, role_name, role_id, is_admin,
		login_session, last_login, currency_id, language_id, status_id, created_at, updated_at
		 FROM tbl_users WHERE id = $1 AND deleted_at IS NULL LIMIT 1`, id,
	)
	if err != nil {
		return nil, msg.NewErrorResponse("user_not_found", err)
	}
	return &user, nil
}

func (r *UserRepoImpl) UpdateProfile(id int, req UpdateProfileRequest) error {
	// ➕ Check username uniqueness if the person is trying to change it
	if req.UserName != "" {
		var existingID int
		err := r.db.Get(&existingID,
			`SELECT id FROM tbl_users WHERE user_name = $1 AND id != $2 AND deleted_at IS NULL LIMIT 1`,
			req.UserName, id,
		)
		if err == nil {
			// a row was found => some other user already has this username
			return fmt.Errorf("username already exists")
		}
		if err != sql.ErrNoRows {
			return fmt.Errorf("failed to check username: %w", err)
		}
	}

	setClauses := []string{"first_name = $1", "last_name = $2", "updated_at = NOW()"}
	args := []interface{}{req.FirstName, req.LastName}
	argPos := 3

	if req.UserName != "" {
		setClauses = append(setClauses, fmt.Sprintf("user_name = $%d", argPos))
		args = append(args, req.UserName)
		argPos++
	}
	if req.AvatarUrl != "" {
		setClauses = append(setClauses, fmt.Sprintf("avatar_url = $%d", argPos))
		args = append(args, req.AvatarUrl)
		argPos++
	}
	if req.CoverUrl != "" {
		setClauses = append(setClauses, fmt.Sprintf("cover_url = $%d", argPos))
		args = append(args, req.CoverUrl)
		argPos++
	}

	args = append(args, id)
	query := fmt.Sprintf(
		"UPDATE tbl_users SET %s WHERE id = $%d",
		strings.Join(setClauses, ", "), argPos,
	)

	_, err := r.db.Exec(query, args...)
	if err != nil {
		return fmt.Errorf("failed to update profile: %w", err)
	}
	return nil
}

func (r *UserRepoImpl) Create(req *UserCreateRequest, uCtx *share.UserContext) *error_responses.ErrorResponse {
	msg := &error_responses.ErrorResponse{}

	var user User
	if err := user.New(req, uCtx, r.db); err != nil {
		return msg.NewErrorResponse("invalid", err)
	}

	var newID int
	if err := r.db.QueryRowx(
		`INSERT INTO tbl_users (first_name, last_name, user_name, email, password, role_name, role_id, is_admin, status_id, login_session, "order", created_by, created_at) VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12, $13) RETURNING id`,
		user.FirstName, user.LastName, user.UserName, user.Email, user.Password, user.RoleName, user.RoleId, user.IsAdmin, user.StatusId, user.LoginSession, user.Order, user.CreatedBy, user.CreatedAt,
	).Scan(&newID); err != nil {
		return msg.NewErrorResponse("create_failed", fmt.Errorf("failed to create user: %w", err))
	}

	req.ID = newID
	req.CreatedBy = *user.CreatedBy
	return nil
}

func (r *UserRepoImpl) Update(id int, req UpdateUserRequest) error {
	_, err := r.db.Exec(
		`UPDATE tbl_users 
         SET first_name = $1, last_name = $2, user_name = $3, 
             email = $4, password = $5, role_name = $6, 
             role_id = $7, status_id = $8, updated_at = NOW() 
         WHERE id = $9`,
		req.FirstName, req.LastName, req.UserName,
		req.Email, req.Password, req.RoleName,
		req.RoleId, req.StatusId, id,
	)
	if err != nil {
		return fmt.Errorf("failed to update user: %w", err)
	}
	return nil
}

func (r *UserRepoImpl) Delete(id int) error {
	_, err := r.db.Exec("DELETE FROM tbl_users WHERE id = $1", id)
	if err != nil {
		return fmt.Errorf("failed to delete user: %w", err)
	}
	return nil
}

func (r *UserRepoImpl) Register(req RegisterRequest) (*RegisterResponse, *error_responses.ErrorResponse) {
	msg := error_responses.ErrorResponse{}
	username := strings.TrimSpace(req.Username)

	exists, err := custom_sql.IsExits("tbl_users", "user_name", username, r.db)
	if err != nil {
		return nil, msg.NewErrorResponse("database_error", err)
	}
	if exists {
		return nil, msg.NewErrorResponse("register_username_exists", fmt.Errorf("username already exists"))
	}

	hashed, err := bcrypt.GenerateFromPassword([]byte(req.Password), bcrypt.DefaultCost)
	if err != nil {
		return nil, msg.NewErrorResponse("register_failed", fmt.Errorf("failed to hash password"))
	}

	orderValue, err := custom_sql.GetSeqNextVal("tbl_users_id_seq", r.db)
	if err != nil {
		return nil, msg.NewErrorResponse("register_failed", fmt.Errorf("failed to generate order value"))
	}

	var newID int
	err = r.db.QueryRowx(
		`INSERT INTO tbl_users (first_name, last_name, user_name, email, password, role_name, role_id, is_admin, status_id, "order", created_by, created_at)
	 VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, NOW()) RETURNING id`,
		req.FirstName, req.LastName, username, req.Email, string(hashed), "User", 3, false, 1, *orderValue, 0,
	).Scan(&newID)
	if err != nil {
		return nil, msg.NewErrorResponse("register_failed", fmt.Errorf("failed to create user: %w", err))
	}

	return &RegisterResponse{
		Id:        newID,
		FirstName: req.FirstName,
		LastName:  req.LastName,
		Username:  username,
		Email:     req.Email,
	}, nil
}


//function follow
func (r *UserRepoImpl) Follow(followerID, followingID int) *error_responses.ErrorResponse {
	msg := error_responses.ErrorResponse{}

	if followerID == followingID {
		return msg.NewErrorResponse("cannot_follow_self", fmt.Errorf("cannot follow yourself"))
	}

	_, err := r.db.Exec(
		`INSERT INTO tbl_follows (follower_id, following_id) VALUES ($1, $2)
		 ON CONFLICT (follower_id, following_id) DO NOTHING`,
		followerID, followingID,
	)
	if err != nil {
		return msg.NewErrorResponse("follow_failed", fmt.Errorf("failed to follow: %w", err))
	}
	return nil
}

func (r *UserRepoImpl) Unfollow(followerID, followingID int) *error_responses.ErrorResponse {
	msg := error_responses.ErrorResponse{}

	_, err := r.db.Exec(
		`DELETE FROM tbl_follows WHERE follower_id = $1 AND following_id = $2`,
		followerID, followingID,
	)
	if err != nil {
		return msg.NewErrorResponse("unfollow_failed", fmt.Errorf("failed to unfollow: %w", err))
	}
	return nil
}

//getuser
func (r *UserRepoImpl) GetUserStats(userID int) (posts int, following int, followers int, err error) {
	if err = r.db.Get(&posts, `SELECT COUNT(*) FROM tbl_posts WHERE user_id = $1 AND deleted_at IS NULL`, userID); err != nil {
		return
	}
	if err = r.db.Get(&following, `SELECT COUNT(*) FROM tbl_follows WHERE follower_id = $1`, userID); err != nil {
		return
	}
	if err = r.db.Get(&followers, `SELECT COUNT(*) FROM tbl_follows WHERE following_id = $1`, userID); err != nil {
		return
	}
	return
}

func (r *UserRepoImpl) IsFollowing(followerID, targetID int) (bool, error) {
	var count int
	err := r.db.Get(&count,
		`SELECT COUNT(*) FROM tbl_follows WHERE follower_id = $1 AND following_id = $2`,
		followerID, targetID,
	)
	if err != nil {
		return false, err
	}
	return count > 0, nil
}

// IsFollowedBy
func (r *UserRepoImpl) IsFollowedBy(currentUserID, targetID int) (bool, error) {
	var count int
	err := r.db.Get(&count,
		`SELECT COUNT(*) FROM tbl_follows WHERE follower_id = $1 AND following_id = $2`,
		targetID, currentUserID,
	)
	if err != nil {
		return false, err
	}
	return count > 0, nil
}

// ShowFollowing
func (r *UserRepoImpl) ShowFollowing(currentUserID int, search string, limit int) ([]User, *error_responses.ErrorResponse) {
	msg := error_responses.ErrorResponse{}

	pattern := "%" + search + "%"
	var users []User
	err := r.db.Select(&users,
		`SELECT u.id, u.user_name, u.first_name, u.last_name, u.avatar_url
		 FROM tbl_follows f
		 JOIN tbl_users u ON u.id = f.following_id
		 WHERE f.follower_id = $1
		   AND u.deleted_at IS NULL
		   AND (u.user_name ILIKE $2 OR u.first_name ILIKE $2 OR u.last_name ILIKE $2)
		 ORDER BY u.first_name ASC
		 LIMIT $3`,
		currentUserID, pattern, limit,
	)
	if err != nil {
		return nil, msg.NewErrorResponse("database_error", err)
	}
	return users, nil
}