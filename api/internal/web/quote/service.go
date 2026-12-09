package quote

import (
	error_responses "elearning-social-platform/api/pkg/responses"
	"elearning-social-platform/api/pkg/share"
)

type QuoteService interface {
	Show(req QuoteShowRequest, currentUserID int) (*QuoteFeedResponse, *error_responses.ErrorResponse)
	ShowOne(id int, currentUserID int) (*QuoteFeedItem, *error_responses.ErrorResponse)
	Create(req *CreateQuoteRequest, uCtx *share.UserContext) (*QuoteFeedItem, *error_responses.ErrorResponse)
	React(quoteID, userID int, reactionType string) *error_responses.ErrorResponse
	Unreact(quoteID, userID int) *error_responses.ErrorResponse
	IncrementView(quoteID int) *error_responses.ErrorResponse
	DeleteQuote(quoteID, userID int) *error_responses.ErrorResponse
	TopQuotes(limit int, currentUserID int) ([]QuoteFeedItem, *error_responses.ErrorResponse)
}

type QuoteServiceImpl struct {
	Repo QuoteRepo
}

func NewQuoteServiceImpl(repo QuoteRepo) *QuoteServiceImpl {
	return &QuoteServiceImpl{Repo: repo}
}

func (s *QuoteServiceImpl) Show(req QuoteShowRequest, currentUserID int) (*QuoteFeedResponse, *error_responses.ErrorResponse) {
	return s.Repo.Show(req, currentUserID)
}

func (s *QuoteServiceImpl) ShowOne(id int, currentUserID int) (*QuoteFeedItem, *error_responses.ErrorResponse) {
	return s.Repo.ShowOne(id, currentUserID)
}

func (s *QuoteServiceImpl) Create(req *CreateQuoteRequest, uCtx *share.UserContext) (*QuoteFeedItem, *error_responses.ErrorResponse) {
	return s.Repo.Create(req, uCtx)
}

func (s *QuoteServiceImpl) React(quoteID, userID int, reactionType string) *error_responses.ErrorResponse {
	return s.Repo.React(quoteID, userID, reactionType)
}

func (s *QuoteServiceImpl) Unreact(quoteID, userID int) *error_responses.ErrorResponse {
	return s.Repo.Unreact(quoteID, userID)
}

func (s *QuoteServiceImpl) IncrementView(quoteID int) *error_responses.ErrorResponse {
	return s.Repo.IncrementView(quoteID)
}

func (s *QuoteServiceImpl) DeleteQuote(quoteID, userID int) *error_responses.ErrorResponse {
	return s.Repo.DeleteQuote(quoteID, userID)
}

func (s *QuoteServiceImpl) TopQuotes(limit int, currentUserID int) ([]QuoteFeedItem, *error_responses.ErrorResponse) {
	return s.Repo.TopQuotes(limit, currentUserID)
}