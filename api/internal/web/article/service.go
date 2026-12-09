package article

import (
	error_responses "elearning-social-platform/api/pkg/responses"
)

type ArticleService interface {
	List(req ArticleListRequest, currentUserId int) (*ArticleListResponse, *error_responses.ErrorResponse)
	GetOne(id int) (*Article, *error_responses.ErrorResponse)
	Create(req CreateArticleRequest, authorId int, tags []string) (int, *error_responses.ErrorResponse)
	Update(id int, req UpdateArticleRequest, tags []string) *error_responses.ErrorResponse
	Delete(id int) *error_responses.ErrorResponse
	IncrementView(id int) *error_responses.ErrorResponse
	ToggleSave(userId, articleId int) (bool, *error_responses.ErrorResponse)
	GetCategories() ([]ArticleCategory, *error_responses.ErrorResponse)
	GetAuthorId(articleId int) (int, *error_responses.ErrorResponse)
}

type ArticleServiceImpl struct {
	Repo ArticleRepo
}

func NewArticleServiceImpl(repo ArticleRepo) *ArticleServiceImpl {
	return &ArticleServiceImpl{Repo: repo}
}

func (s *ArticleServiceImpl) List(req ArticleListRequest, currentUserId int) (*ArticleListResponse, *error_responses.ErrorResponse) {
	return s.Repo.List(req, currentUserId)
}

func (s *ArticleServiceImpl) GetOne(id int) (*Article, *error_responses.ErrorResponse) {
	return s.Repo.GetOne(id)
}

func (s *ArticleServiceImpl) Create(req CreateArticleRequest, authorId int, tags []string) (int, *error_responses.ErrorResponse) {
	return s.Repo.Create(req, authorId, tags)
}

func (s *ArticleServiceImpl) Update(id int, req UpdateArticleRequest, tags []string) *error_responses.ErrorResponse {
	return s.Repo.Update(id, req, tags)
}

func (s *ArticleServiceImpl) Delete(id int) *error_responses.ErrorResponse {
	return s.Repo.Delete(id)
}

func (s *ArticleServiceImpl) IncrementView(id int) *error_responses.ErrorResponse {
	return s.Repo.IncrementView(id)
}

func (s *ArticleServiceImpl) ToggleSave(userId, articleId int) (bool, *error_responses.ErrorResponse) {
	return s.Repo.ToggleSave(userId, articleId)
}

func (s *ArticleServiceImpl) GetCategories() ([]ArticleCategory, *error_responses.ErrorResponse) {
	return s.Repo.GetCategories()
}

func (s *ArticleServiceImpl) GetAuthorId(articleId int) (int, *error_responses.ErrorResponse) {
	return s.Repo.GetAuthorId(articleId)
}