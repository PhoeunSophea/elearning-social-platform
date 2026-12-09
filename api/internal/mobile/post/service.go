package post

import (
	error_responses "elearning-social-platform/api/pkg/responses"
	"elearning-social-platform/api/pkg/share"
)

type PostService interface {
	Show(req PostShowRequest, currentUserID int) (*PostFeedResponse, *error_responses.ErrorResponse)
	ShowOne(id int, currentUserID int) (*PostFeedItem, *error_responses.ErrorResponse)
	ShowByUser(userID int, page, perPage, currentUserID int) (*PostFeedResponse, *error_responses.ErrorResponse)
	Create(req *CreatePostRequest, uCtx *share.UserContext) (*PostFeedItem, *error_responses.ErrorResponse)
	React(postID, userID int, reactionType string) *error_responses.ErrorResponse
	Unreact(postID, userID int) *error_responses.ErrorResponse
	CreateComment(postID, userID int, req CreateCommentRequest) (*Comment, *error_responses.ErrorResponse)
	ReactComment(commentID, userID int) *error_responses.ErrorResponse
	UnreactComment(commentID, userID int) *error_responses.ErrorResponse
	ShowComments(postID int, currentUserID int) ([]Comment, *error_responses.ErrorResponse) // ប្តូរ signature
	DeleteComment(commentID, userID int) *error_responses.ErrorResponse
	IncrementView(postID int) *error_responses.ErrorResponse
	SharePost(postID, userID int, content string) (*PostFeedItem, *error_responses.ErrorResponse)
	
}

type PostServiceImpl struct {
	Repo PostRepo
}

func NewPostServiceImpl(repo PostRepo) *PostServiceImpl {
	return &PostServiceImpl{Repo: repo}
}

func (s *PostServiceImpl) Show(req PostShowRequest, currentUserID int) (*PostFeedResponse, *error_responses.ErrorResponse) {
	return s.Repo.Show(req, currentUserID)
}

func (s *PostServiceImpl) ShowOne(id int, currentUserID int) (*PostFeedItem, *error_responses.ErrorResponse) {
	return s.Repo.ShowOne(id, currentUserID)
}

func (s *PostServiceImpl) Create(req *CreatePostRequest, uCtx *share.UserContext) (*PostFeedItem, *error_responses.ErrorResponse) {
	return s.Repo.Create(req, uCtx)
}

func (s *PostServiceImpl) React(postID, userID int, reactionType string) *error_responses.ErrorResponse {
	return s.Repo.React(postID, userID, reactionType)
}

func (s *PostServiceImpl) Unreact(postID, userID int) *error_responses.ErrorResponse {
	return s.Repo.Unreact(postID, userID)
}

//function comment

func (s *PostServiceImpl) CreateComment(postID, userID int, req CreateCommentRequest) (*Comment, *error_responses.ErrorResponse) {
	return s.Repo.CreateComment(postID, userID, req)
}

func (s *PostServiceImpl) ReactComment(commentID, userID int) *error_responses.ErrorResponse {
	return s.Repo.ReactComment(commentID, userID)
}

func (s *PostServiceImpl) UnreactComment(commentID, userID int) *error_responses.ErrorResponse {
	return s.Repo.UnreactComment(commentID, userID)
}

func (s *PostServiceImpl) ShowComments(postID int, currentUserID int) ([]Comment, *error_responses.ErrorResponse) {
	return s.Repo.ShowComments(postID, currentUserID)
}

func (s *PostServiceImpl) DeleteComment(commentID, userID int) *error_responses.ErrorResponse {
	return s.Repo.DeleteComment(commentID, userID)
}

//for count view
func (s *PostServiceImpl) IncrementView(postID int) *error_responses.ErrorResponse {
	return s.Repo.IncrementView(postID)
}

//share post
func (s *PostServiceImpl) SharePost(postID, userID int, content string) (*PostFeedItem, *error_responses.ErrorResponse) {
	return s.Repo.SharePost(postID, userID, content)
}


func (s *PostServiceImpl) ShowByUser(userID int, page, perPage, currentUserID int) (*PostFeedResponse, *error_responses.ErrorResponse) {
	return s.Repo.ShowByUser(userID, page, perPage, currentUserID)
}