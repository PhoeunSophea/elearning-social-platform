package user

import (
	"fmt"
	error_responses "elearning-social-platform/api/pkg/responses"
	"elearning-social-platform/api/pkg/share"
	"elearning-social-platform/api/internal/web/notification" 
	

	"github.com/redis/go-redis/v9"
	"golang.org/x/crypto/bcrypt"
)

type UserService interface {
	Show(userRequest UserShowRequest) (*UserResponse, *error_responses.ErrorResponse)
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

type UserServiceImpl struct {
	Repo  UserRepo
	Redis *redis.Client
	NotifService notification.NotificationService 
}


func NewUserServiceImpl(repo UserRepo, rdb *redis.Client, notifSvc notification.NotificationService) *UserServiceImpl {
	return &UserServiceImpl{Repo: repo, Redis: rdb, NotifService: notifSvc}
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


//function follow
func (s *UserServiceImpl) Follow(followerID, followingID int) *error_responses.ErrorResponse {
	err := s.Repo.Follow(followerID, followingID)
	if err == nil && s.NotifService != nil {
		_ = s.NotifService.Create(followingID, followerID, "follow", nil)
	}
	return err
}

func (s *UserServiceImpl) Unfollow(followerID, followingID int) *error_responses.ErrorResponse {
	return s.Repo.Unfollow(followerID, followingID)
}

func (s *UserServiceImpl) GetUserStats(userID int) (posts int, following int, followers int, err error) {
	return s.Repo.GetUserStats(userID)
}

func (s *UserServiceImpl) IsFollowing(followerID, targetID int) (bool, error) {
	return s.Repo.IsFollowing(followerID, targetID)
}

func (s *UserServiceImpl) IsFollowedBy(currentUserID, targetID int) (bool, error) {
	return s.Repo.IsFollowedBy(currentUserID, targetID)
}

func (s *UserServiceImpl) ShowFollowing(currentUserID int, search string, limit int) ([]User, *error_responses.ErrorResponse) {
	return s.Repo.ShowFollowing(currentUserID, search, limit)
}