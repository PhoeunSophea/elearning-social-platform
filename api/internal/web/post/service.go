package post

import (
	error_responses "elearning-social-platform/api/pkg/responses"
	"elearning-social-platform/api/pkg/share"
	"elearning-social-platform/api/internal/web/notification"
)

type PostService interface {
	Show(req PostShowRequest, currentUserID int) (*PostFeedResponse, *error_responses.ErrorResponse)
	ShowByUser(req PostShowRequest, targetUserID int, currentUserID int) (*PostFeedResponse, *error_responses.ErrorResponse)
	ShowOne(id int, currentUserID int) (*PostFeedItem, *error_responses.ErrorResponse)
	Create(req *CreatePostRequest, uCtx *share.UserContext) (*PostFeedItem, *error_responses.ErrorResponse)
	React(postID, userID int, reactionType string) *error_responses.ErrorResponse
	Unreact(postID, userID int) *error_responses.ErrorResponse
	CreateComment(postID, userID int, req CreateCommentRequest) (*Comment, *error_responses.ErrorResponse)
	ShowComments(postID int) ([]Comment, *error_responses.ErrorResponse)
	IncrementView(postID int) *error_responses.ErrorResponse
	SharePost(postID, userID int, content string) (*PostFeedItem, *error_responses.ErrorResponse)
	ShareQuote(quoteID, userID int) (*PostFeedItem, *error_responses.ErrorResponse) 
	ShareArticle(articleID, userID int) (*PostFeedItem, *error_responses.ErrorResponse) 
	DeleteComment(commentID, userID int) *error_responses.ErrorResponse
	DeletePost(postID, userID int) *error_responses.ErrorResponse
	UpdatePost(postID, userID int, req *UpdatePostRequest) (*PostFeedItem, *error_responses.ErrorResponse)
	DeletePostsByUser(targetUserID int) (int64, *error_responses.ErrorResponse)
	SavePost(postID, userID int) *error_responses.ErrorResponse
	UnsavePost(postID, userID int) *error_responses.ErrorResponse
	ShowSavedPosts(req PostShowRequest, userID int) (*PostFeedResponse, *error_responses.ErrorResponse)
	ShowPopular(req PostShowRequest, currentUserID int) (*PostFeedResponse, *error_responses.ErrorResponse)
	ShowByHashtag(req PostShowRequest, tag string, currentUserID int) (*PostFeedResponse, *error_responses.ErrorResponse)
}

type PostServiceImpl struct {
	Repo         PostRepo
	NotifService notification.NotificationService
}

func NewPostServiceImpl(repo PostRepo, notifSvc notification.NotificationService) *PostServiceImpl {   // ➕ param ថ្មី
	return &PostServiceImpl{Repo: repo, NotifService: notifSvc}
}

func (s *PostServiceImpl) Show(req PostShowRequest, currentUserID int) (*PostFeedResponse, *error_responses.ErrorResponse) {
	return s.Repo.Show(req, currentUserID)
}

func (s *PostServiceImpl) ShowByUser(req PostShowRequest, targetUserID int, currentUserID int) (*PostFeedResponse, *error_responses.ErrorResponse) {
	return s.Repo.ShowByUser(req, targetUserID, currentUserID)
}

func (s *PostServiceImpl) ShowOne(id int, currentUserID int) (*PostFeedItem, *error_responses.ErrorResponse) {
	return s.Repo.ShowOne(id, currentUserID)
}

func (s *PostServiceImpl) Create(req *CreatePostRequest, uCtx *share.UserContext) (*PostFeedItem, *error_responses.ErrorResponse) {
	return s.Repo.Create(req, uCtx)
}

func (s *PostServiceImpl) React(postID, userID int, reactionType string) *error_responses.ErrorResponse {
	err := s.Repo.React(postID, userID, reactionType)
	if err == nil && s.NotifService != nil {
		if ownerID, e := s.getPostOwner(postID); e == nil {
			pID := postID
			_ = s.NotifService.Create(ownerID, userID, "reaction", &pID)
		}
	}
	return err
}

func (s *PostServiceImpl) Unreact(postID, userID int) *error_responses.ErrorResponse {
	return s.Repo.Unreact(postID, userID)
}

//function comment
func (s *PostServiceImpl) CreateComment(postID, userID int, req CreateCommentRequest) (*Comment, *error_responses.ErrorResponse) {
	comment, err := s.Repo.CreateComment(postID, userID, req)
	if err == nil && s.NotifService != nil {
		if ownerID, e := s.getPostOwner(postID); e == nil {
			pID := postID
			_ = s.NotifService.Create(ownerID, userID, "comment", &pID)
		}
	}
	return comment, err
}
func (s *PostServiceImpl) ShowComments(postID int) ([]Comment, *error_responses.ErrorResponse) {
	return s.Repo.ShowComments(postID)
}

func (s *PostServiceImpl) DeleteComment(commentID, userID int) *error_responses.ErrorResponse {
	return s.Repo.DeleteComment(commentID, userID)
}

//countview
func (s *PostServiceImpl) IncrementView(postID int) *error_responses.ErrorResponse {
	return s.Repo.IncrementView(postID)
}

//share
func (s *PostServiceImpl) SharePost(postID, userID int, content string) (*PostFeedItem, *error_responses.ErrorResponse) {
	newPost, err := s.Repo.SharePost(postID, userID, content)
	if err == nil && s.NotifService != nil {
		if ownerID, e := s.getPostOwner(postID); e == nil {
			pID := postID
			_ = s.NotifService.Create(ownerID, userID, "share", &pID)
		}
	}
	return newPost, err
}

//share quote
func (s *PostServiceImpl) ShareQuote(quoteID, userID int) (*PostFeedItem, *error_responses.ErrorResponse) {
	newPost, err := s.Repo.ShareQuote(quoteID, userID)
	if err == nil && s.NotifService != nil {
		
	}
	return newPost, err
}

//share article
func (s *PostServiceImpl) ShareArticle(articleID, userID int) (*PostFeedItem, *error_responses.ErrorResponse) {
	return s.Repo.ShareArticle(articleID, userID)
}

//deletepost
func (s *PostServiceImpl) DeletePost(postID, userID int) *error_responses.ErrorResponse {
	return s.Repo.DeletePost(postID, userID)
}

//updatepost
func (s *PostServiceImpl) UpdatePost(postID, userID int, req *UpdatePostRequest) (*PostFeedItem, *error_responses.ErrorResponse) {
	return s.Repo.UpdatePost(postID, userID, req)
}

//deletepost byuser
func (s *PostServiceImpl) DeletePostsByUser(targetUserID int) (int64, *error_responses.ErrorResponse) {
	return s.Repo.DeletePostsByUser(targetUserID)
}

//savepost
func (s *PostServiceImpl) SavePost(postID, userID int) *error_responses.ErrorResponse {
	return s.Repo.SavePost(postID, userID)
}

func (s *PostServiceImpl) UnsavePost(postID, userID int) *error_responses.ErrorResponse {
	return s.Repo.UnsavePost(postID, userID)
}

func (s *PostServiceImpl) ShowSavedPosts(req PostShowRequest, userID int) (*PostFeedResponse, *error_responses.ErrorResponse) {
	return s.Repo.ShowSavedPosts(req, userID)
}

func (s *PostServiceImpl) ShowPopular(req PostShowRequest, currentUserID int) (*PostFeedResponse, *error_responses.ErrorResponse) {
	return s.Repo.ShowPopular(req, currentUserID)
}

func (s *PostServiceImpl) ShowByHashtag(req PostShowRequest, tag string, currentUserID int) (*PostFeedResponse, *error_responses.ErrorResponse) {
	return s.Repo.ShowByHashtag(req, tag, currentUserID)
}

func (s *PostServiceImpl) getPostOwner(postID int) (int, error) {
	return s.Repo.GetPostOwner(postID)
}

