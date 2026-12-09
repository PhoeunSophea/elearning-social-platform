package auth

import (

	// Community pacakges
	"context"
	"fmt"

	"github.com/google/uuid"
	"github.com/jmoiron/sqlx"
	"github.com/redis/go-redis/v9"
	"golang.org/x/crypto/bcrypt"

	// internal pacakges
	error_responses "elearning-social-platform/api/pkg/responses"
	share "elearning-social-platform/api/pkg/share"
)

type AuthServiceImpl struct {
	Repo  AuthRepo
	Redis *redis.Client
}

type AuthService interface {
	Login(username string, password string) (*AuthLoginReponse, *error_responses.ErrorResponse)
	CheckRedisSession(loginSession string, userID int64) (*Auth, *error_responses.ErrorResponse)
	CheckSession(loginSession string, userID int64) (bool, error)
}

func NewAuthServiceImpl(db *sqlx.DB, rdb *redis.Client) *AuthServiceImpl {
	r := NewAuthRepoImpl(db)
	return &AuthServiceImpl{
		Repo:  r,
		Redis: rdb,
	}
}

func (s *AuthServiceImpl) Login(username string, password string) (*AuthLoginReponse, *error_responses.ErrorResponse) {
	msg := error_responses.ErrorResponse{}

	// Step 1: find user (repo only does DB work)
	user, err := s.Repo.Login(username)
	if err != nil {
		return nil, err
	}
	if err := bcrypt.CompareHashAndPassword([]byte(user.Password), []byte(password)); err != nil {
		// Migrate legacy plain-text passwords on their first successful login.
		// New users are always stored and verified with bcrypt.
		if user.Password != password {
			return nil, msg.NewErrorResponse("invalid_credentials", err)
		}

		passwordHash, hashErr := bcrypt.GenerateFromPassword([]byte(password), bcrypt.DefaultCost)
		if hashErr != nil {
			return nil, msg.NewErrorResponse("password_hashed_failed", hashErr)
		}
		if updateErr := s.Repo.UpdatePasswordHash(user.ID, string(passwordHash)); updateErr != nil {
			return nil, updateErr
		}
	}

	// Step 2: generate login session UUID
	loginSession := uuid.New().String()

	// Step 5: generate access token (business logic — lives in service)
	accessToken, _, jerr := share.GenerateToken(int64(user.ID), user.UserName, loginSession, user.RoleID)
	if jerr != nil {
		return nil, msg.NewErrorResponse("token_generation_failed", jerr)
	}

	// Step 5: store login session in Redis
	s.Redis.Set(context.Background(),
		fmt.Sprintf("session:%d", user.ID), loginSession,
		0, // no expiry — lives until manual delete
	)

	// Step 6: store login session in database (audit trail)
	if err := s.Repo.UpdateLoginSession(int64(user.ID), loginSession); err != nil {
		return nil, err
	}

	var au AuthLoginReponse
	au.Auth.Token = accessToken
	au.Auth.TokenType = "jwt"
	return &au, nil
}

func (s *AuthServiceImpl) CheckRedisSession(loginSession string, userID int64) (*Auth, *error_responses.ErrorResponse) {
	msg := error_responses.ErrorResponse{}

	// Fast path: Redis
	key := fmt.Sprintf("session:%d", userID)
	stored, redisErr := s.Redis.Get(context.Background(), key).Result()
	if redisErr == nil && stored == loginSession {
		return &Auth{ID: int(userID)}, nil
	}

	// Slow path: PostgreSQL fallback (Redis down or key missing)
	user, dbErr := s.Repo.CheckDatabaseLoginSession(userID, loginSession)
	if dbErr == nil {
		return user, nil
	}

	return nil, msg.NewErrorResponse("invalid_session", fmt.Errorf("session mismatch"))
}

func (s *AuthServiceImpl) CheckSession(loginSession string, userID int64) (bool, error) {
	_, err := s.CheckRedisSession(loginSession, userID)
	if err != nil {
		return false, err
	}
	return true, nil
}
