package user

import (
	error_responses "elearning-social-platform/api/pkg/responses"
	"elearning-social-platform/api/pkg/share"
	"fmt"

	"github.com/redis/go-redis/v9"
	"golang.org/x/crypto/bcrypt"
)

type UserService interface {
	Show(userRequest UserShowRequest) (*UserResponse, *error_responses.ErrorResponse)
	ShowOne(id int) (*UserResponse, *error_responses.ErrorResponse)
	GetProfile(id int) (*User, *error_responses.ErrorResponse)
	GetUserStats(userID int) (posts int, following int, followers int, saved int, err error)
	UpdateProfile(id int, req UpdateProfileRequest) error
	Create(req *UserCreateRequest, uCtx *share.UserContext) *error_responses.ErrorResponse
	Update(id int, req UpdateUserRequest) error
	Delete(id int) error
	Register(req RegisterRequest) (*RegisterResponse, *error_responses.ErrorResponse)
	Follow(followerID, followingID int) *error_responses.ErrorResponse
	Unfollow(followerID, followingID int) *error_responses.ErrorResponse
}

type UserServiceImpl struct {
	Repo  UserRepo
	Redis *redis.Client
}

func NewUserServiceImpl(repo UserRepo, rdb *redis.Client) *UserServiceImpl {
	return &UserServiceImpl{Repo: repo, Redis: rdb}
}

func (s *UserServiceImpl) Show(userRequest UserShowRequest) (*UserResponse, *error_responses.ErrorResponse) {
	return s.Repo.Show(userRequest)
}

func (s *UserServiceImpl) ShowOne(id int) (*UserResponse, *error_responses.ErrorResponse) {
	return s.Repo.ShowOne(id)
}

func (s *UserServiceImpl) GetProfile(id int) (*User, *error_responses.ErrorResponse) {
	return s.Repo.GetProfile(id)
}

func (s *UserServiceImpl) UpdateProfile(id int, req UpdateProfileRequest) error {
	return s.Repo.UpdateProfile(id, req)
}

func (s *UserServiceImpl) Create(u *UserCreateRequest, uCtx *share.UserContext) *error_responses.ErrorResponse {
	msg := &error_responses.ErrorResponse{}

	hashed, err := bcrypt.GenerateFromPassword([]byte(u.Password), bcrypt.DefaultCost)
	if err != nil {
		return msg.NewErrorResponse("password_hashed_failed", fmt.Errorf("failed to hashed password: %w", err))
	}

	u.Password = string(hashed)

	return s.Repo.Create(u, uCtx)
}

func (s *UserServiceImpl) Update(id int, req UpdateUserRequest) error {
	return s.Repo.Update(id, req)
}

func (s *UserServiceImpl) Delete(id int) error {
	return s.Repo.Delete(id)
}

func (s *UserServiceImpl) Register(req RegisterRequest) (*RegisterResponse, *error_responses.ErrorResponse) {
	return s.Repo.Register(req)
}

// follow
func (s *UserServiceImpl) Follow(followerID, followingID int) *error_responses.ErrorResponse {
	return s.Repo.Follow(followerID, followingID)
}

func (s *UserServiceImpl) Unfollow(followerID, followingID int) *error_responses.ErrorResponse {
	return s.Repo.Unfollow(followerID, followingID)
}

func (s *UserServiceImpl) GetUserStats(userID int) (posts int, following int, followers int, saved int, err error) {
	return s.Repo.GetUserStats(userID)
}
