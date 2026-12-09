package story

import (
	error_responses "elearning-social-platform/api/pkg/responses"
)

type StoryService interface {
	Create(userID int, imageURL string, mediaType string) (*Story, *error_responses.ErrorResponse)   // ➕ បន្ថែម mediaType
	ShowActive(currentUserID int) ([]StoryGroup, *error_responses.ErrorResponse)
	Delete(storyID, userID int) *error_responses.ErrorResponse
	ToggleLike(storyID, userID int) (bool, *error_responses.ErrorResponse)
	ToggleSave(storyID, userID int) (bool, *error_responses.ErrorResponse)
}

type StoryServiceImpl struct {
	Repo StoryRepo
}

func NewStoryServiceImpl(repo StoryRepo) *StoryServiceImpl {
	return &StoryServiceImpl{Repo: repo}
}

func (s *StoryServiceImpl) Create(userID int, imageURL string, mediaType string) (*Story, *error_responses.ErrorResponse) {   // ➕
	return s.Repo.Create(userID, imageURL, mediaType)   
}

func (s *StoryServiceImpl) ShowActive(currentUserID int) ([]StoryGroup, *error_responses.ErrorResponse) {
	return s.Repo.ShowActive(currentUserID)
}

func (s *StoryServiceImpl) Delete(storyID, userID int) *error_responses.ErrorResponse {
	return s.Repo.Delete(storyID, userID)
}

func (s *StoryServiceImpl) ToggleLike(storyID, userID int) (bool, *error_responses.ErrorResponse) {
	return s.Repo.ToggleReaction(storyID, userID, "like")
}

func (s *StoryServiceImpl) ToggleSave(storyID, userID int) (bool, *error_responses.ErrorResponse) {
	return s.Repo.ToggleReaction(storyID, userID, "save")
}