package quote

import (
	"fmt"

	error_responses "elearning-social-platform/api/pkg/responses"
	"elearning-social-platform/api/pkg/share"

	"github.com/jmoiron/sqlx"
)

type QuoteRepo interface {
	Show(req QuoteShowRequest, currentUserID int) (*QuoteFeedResponse, *error_responses.ErrorResponse)
	ShowOne(id int, currentUserID int) (*QuoteFeedItem, *error_responses.ErrorResponse)
	Create(req *CreateQuoteRequest, uCtx *share.UserContext) (*QuoteFeedItem, *error_responses.ErrorResponse)
	React(quoteID, userID int, reactionType string) *error_responses.ErrorResponse
	Unreact(quoteID, userID int) *error_responses.ErrorResponse
	IncrementView(quoteID int) *error_responses.ErrorResponse
	DeleteQuote(quoteID, userID int) *error_responses.ErrorResponse
	TopQuotes(limit int, currentUserID int) ([]QuoteFeedItem, *error_responses.ErrorResponse)
}

type QuoteRepoImpl struct {
	db *sqlx.DB
}

func NewQuoteRepoImpl(db *sqlx.DB) *QuoteRepoImpl {
	return &QuoteRepoImpl{db: db}
}

func (r *QuoteRepoImpl) Show(req QuoteShowRequest, currentUserID int) (*QuoteFeedResponse, *error_responses.ErrorResponse) {
	msg := error_responses.ErrorResponse{}

	page := req.Page
	perPage := req.Perpage
	offset := (page - 1) * perPage

	// Count total
	countQuery := `SELECT COUNT(*) FROM tbl_quotes WHERE deleted_at IS NULL`
	countArgs := []interface{}{}
	if req.Category != "" {
		countQuery += ` AND category = $1`
		countArgs = append(countArgs, req.Category)
	}

	var total int
	if err := r.db.Get(&total, countQuery, countArgs...); err != nil {
		return nil, msg.NewErrorResponse("database_error", err)
	}

	// Sort
	orderBy := "reaction_count DESC, q.created_at DESC"
	if req.Sort == "latest" {
		orderBy = "q.created_at DESC"
	}

	// Build query + args together so placeholders always line up
	whereCategory := ""
	args := []interface{}{perPage, offset, currentUserID}
	if req.Category != "" {
		whereCategory = " AND q.category = $4"
		args = append(args, req.Category)
	}

	query := fmt.Sprintf(`
		SELECT
			q.id, q.user_id, u.user_name, u.first_name, u.last_name, u.avatar_url,
			q.title, q.content, q.category, q.visibility, q.view_count, q.share_count, q.created_at,
			(SELECT COUNT(*) FROM tbl_quote_reactions r WHERE r.quote_id = q.id) AS reaction_count,
			(SELECT reaction_type FROM tbl_quote_reactions r WHERE r.quote_id = q.id AND r.user_id = $3) AS my_reaction
		FROM tbl_quotes q
		JOIN tbl_users u ON u.id = q.user_id
		WHERE q.deleted_at IS NULL AND q.visibility = 'public'%s
		ORDER BY %s
		LIMIT $1 OFFSET $2
	`, whereCategory, orderBy)

	var quotes []QuoteFeedItem
	if err := r.db.Select(&quotes, query, args...); err != nil {
		return nil, msg.NewErrorResponse("database_error", err)
	}

	return &QuoteFeedResponse{Quotes: quotes, Total: total}, nil
}

func (r *QuoteRepoImpl) ShowOne(id int, currentUserID int) (*QuoteFeedItem, *error_responses.ErrorResponse) {
	msg := error_responses.ErrorResponse{}

	var q QuoteFeedItem
	query := `
		SELECT
			q.id, q.user_id, u.user_name, u.first_name, u.last_name, u.avatar_url,
			q.title, q.content, q.category, q.visibility, q.view_count, q.share_count, q.created_at,
			(SELECT COUNT(*) FROM tbl_quote_reactions r WHERE r.quote_id = q.id) AS reaction_count,
			(SELECT reaction_type FROM tbl_quote_reactions r WHERE r.quote_id = q.id AND r.user_id = $2) AS my_reaction
		FROM tbl_quotes q
		JOIN tbl_users u ON u.id = q.user_id
		WHERE q.id = $1 AND q.deleted_at IS NULL
		LIMIT 1
	`
	if err := r.db.Get(&q, query, id, currentUserID); err != nil {
		return nil, msg.NewErrorResponse("quote_not_found", err)
	}
	return &q, nil
}

func (r *QuoteRepoImpl) Create(req *CreateQuoteRequest, uCtx *share.UserContext) (*QuoteFeedItem, *error_responses.ErrorResponse) {
	msg := error_responses.ErrorResponse{}

	var newID int
	err := r.db.QueryRowx(
		`INSERT INTO tbl_quotes (user_id, title, content, category, visibility, created_by, created_at)
		 VALUES ($1, $2, $3, $4, $5, $6, NOW()) RETURNING id`,
		uCtx.UserID, req.Title, req.Content, req.Category, req.Visibility, uCtx.UserID,
	).Scan(&newID)
	if err != nil {
		return nil, msg.NewErrorResponse("create_quote_failed", fmt.Errorf("failed to create quote: %w", err))
	}

	return r.ShowOne(newID, int(uCtx.UserID))
}

func (r *QuoteRepoImpl) React(quoteID, userID int, reactionType string) *error_responses.ErrorResponse {
	msg := error_responses.ErrorResponse{}
	_, err := r.db.Exec(
		`INSERT INTO tbl_quote_reactions (quote_id, user_id, reaction_type)
		 VALUES ($1, $2, $3)
		 ON CONFLICT (quote_id, user_id)
		 DO UPDATE SET reaction_type = EXCLUDED.reaction_type, created_at = NOW()`,
		quoteID, userID, reactionType,
	)
	if err != nil {
		return msg.NewErrorResponse("react_failed", fmt.Errorf("failed to react: %w", err))
	}
	return nil
}

func (r *QuoteRepoImpl) Unreact(quoteID, userID int) *error_responses.ErrorResponse {
	msg := error_responses.ErrorResponse{}
	_, err := r.db.Exec(
		`DELETE FROM tbl_quote_reactions WHERE quote_id = $1 AND user_id = $2`,
		quoteID, userID,
	)
	if err != nil {
		return msg.NewErrorResponse("unreact_failed", fmt.Errorf("failed to remove reaction: %w", err))
	}
	return nil
}

func (r *QuoteRepoImpl) IncrementView(quoteID int) *error_responses.ErrorResponse {
	msg := error_responses.ErrorResponse{}
	_, err := r.db.Exec(`UPDATE tbl_quotes SET view_count = view_count + 1 WHERE id = $1`, quoteID)
	if err != nil {
		return msg.NewErrorResponse("increment_view_failed", fmt.Errorf("failed to increment view: %w", err))
	}
	return nil
}

func (r *QuoteRepoImpl) DeleteQuote(quoteID, userID int) *error_responses.ErrorResponse {
	msg := error_responses.ErrorResponse{}

	var ownerID int
	if err := r.db.Get(&ownerID, `SELECT user_id FROM tbl_quotes WHERE id = $1 AND deleted_at IS NULL`, quoteID); err != nil {
		return msg.NewErrorResponse("quote_not_found", err)
	}
	if ownerID != userID {
		return msg.NewErrorResponse("unauthorized", fmt.Errorf("not the quote owner"))
	}

	_, err := r.db.Exec(
		`UPDATE tbl_quotes SET deleted_at = NOW(), deleted_by = $1 WHERE id = $2`,
		userID, quoteID,
	)
	if err != nil {
		return msg.NewErrorResponse("delete_quote_failed", fmt.Errorf("failed to delete quote: %w", err))
	}
	return nil
}

func (r *QuoteRepoImpl) TopQuotes(limit int, currentUserID int) ([]QuoteFeedItem, *error_responses.ErrorResponse) {
	msg := error_responses.ErrorResponse{}

	query := `
		SELECT
			q.id, q.user_id, u.user_name, u.first_name, u.last_name, u.avatar_url,
			q.title, q.content, q.category, q.visibility, q.view_count, q.share_count, q.created_at,
			(SELECT COUNT(*) FROM tbl_quote_reactions r WHERE r.quote_id = q.id) AS reaction_count,
			(SELECT reaction_type FROM tbl_quote_reactions r WHERE r.quote_id = q.id AND r.user_id = $2) AS my_reaction
		FROM tbl_quotes q
		JOIN tbl_users u ON u.id = q.user_id
		WHERE q.deleted_at IS NULL AND q.visibility = 'public'
		ORDER BY reaction_count DESC
		LIMIT $1
	`
	var quotes []QuoteFeedItem
	if err := r.db.Select(&quotes, query, limit, currentUserID); err != nil {
		return nil, msg.NewErrorResponse("database_error", err)
	}
	return quotes, nil
}