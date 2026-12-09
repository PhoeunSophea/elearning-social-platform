package story

import (
	error_responses "elearning-social-platform/api/pkg/responses"
)

type StoryService interface {
	Create(userID int, imageURL string) (*Story, *error_responses.ErrorResponse)
	ShowActive(currentUserID int) ([]StoryGroup, *error_responses.ErrorResponse)
	Delete(storyID, userID int) *error_responses.ErrorResponse
}

type StoryServiceImpl struct {
	Repo StoryRepo
}

func NewStoryServiceImpl(repo StoryRepo) *StoryServiceImpl {
	return &StoryServiceImpl{Repo: repo}
}

func (s *StoryServiceImpl) Create(userID int, imageURL string) (*Story, *error_responses.ErrorResponse) {
	return s.Repo.Create(userID, imageURL)
}

func (s *StoryServiceImpl) ShowActive(currentUserID int) ([]StoryGroup, *error_responses.ErrorResponse) {
	return s.Repo.ShowActive(currentUserID)
}

func (s *StoryServiceImpl) Delete(storyID, userID int) *error_responses.ErrorResponse {
	return s.Repo.Delete(storyID, userID)
}