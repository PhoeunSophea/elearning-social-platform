package quote

import (
	"strconv"
	"time"

	"github.com/gofiber/fiber/v3"

	"elearning-social-platform/api/pkg/utls"
)

// Quote mirrors tbl_quotes.
type Quote struct {
	Id         int        `json:"id" db:"id"`
	UserId     int        `json:"user_id" db:"user_id"`
	Title      string     `json:"title" db:"title"`
	Content    string     `json:"content" db:"content"`
	Category   string     `json:"category" db:"category"`
	Visibility string     `json:"visibility" db:"visibility"`
	ViewCount  int        `json:"view_count" db:"view_count"`
	ShareCount int        `json:"share_count" db:"share_count"`
	CreatedBy  *int       `json:"created_by" db:"created_by"`
	CreatedAt  time.Time  `json:"created_at" db:"created_at"`
	UpdatedBy  *int       `json:"updated_by" db:"updated_by"`
	UpdatedAt  *time.Time `json:"updated_at" db:"updated_at"`
	DeletedBy  *int       `json:"deleted_by" db:"deleted_by"`
	DeletedAt  *time.Time `json:"deleted_at" db:"deleted_at"`
}

// QuoteFeedItem 
type QuoteFeedItem struct {
	Id            int       `json:"id" db:"id"`
	UserId        int       `json:"user_id" db:"user_id"`
	UserName      string    `json:"user_name" db:"user_name"`
	FirstName     *string   `json:"first_name" db:"first_name"`
	LastName      *string   `json:"last_name" db:"last_name"`
	AvatarUrl     *string   `json:"avatar_url" db:"avatar_url"`
	Title         string    `json:"title" db:"title"`
	Content       string    `json:"content" db:"content"`
	Category      string    `json:"category" db:"category"`
	Visibility    string    `json:"visibility" db:"visibility"`
	ViewCount     int       `json:"view_count" db:"view_count"`
	ShareCount    int       `json:"share_count" db:"share_count"`
	CreatedAt     time.Time `json:"created_at" db:"created_at"`
	ReactionCount int       `json:"reaction_count" db:"reaction_count"`
	MyReaction    *string   `json:"my_reaction" db:"my_reaction"`
}

type QuoteFeedResponse struct {
	Quotes []QuoteFeedItem `json:"quotes"`
	Total  int             `json:"total"`
}

// QuoteShowRequest 
type QuoteShowRequest struct {
	Page     int    `query:"page"`
	Perpage  int    `query:"perpage"`
	Category string `query:"category"`
	Sort     string `query:"sort"`
}

func (r *QuoteShowRequest) bind(c fiber.Ctx, v *utls.Validator) error {
	page := 1
	perPage := 20

	if value := c.Query("page"); value != "" {
		if parsed, err := strconv.Atoi(value); err == nil && parsed > 0 {
			page = parsed
		}
	}
	if value := c.Query("perpage"); value != "" {
		if parsed, err := strconv.Atoi(value); err == nil && parsed > 0 {
			perPage = parsed
		}
	}

	r.Page = page
	r.Perpage = perPage
	r.Category = c.Query("category")
	r.Sort = c.Query("sort", "popular")

	return nil
}

// CreateQuoteRequest 
type CreateQuoteRequest struct {
	Title      string `json:"title" form:"title" validate:"required,min=3,max=255"`
	Content    string `json:"content" form:"content" validate:"required,min=3,max=1000"`
	Category   string `json:"category" form:"category"`
	Visibility string `json:"visibility" form:"visibility"`
}

func (r *CreateQuoteRequest) bind(c fiber.Ctx, v *utls.Validator) error {
	if err := c.Bind().Body(r); err != nil {
		return err
	}
	if r.Category == "" {
		r.Category = "Motivation"
	}
	if r.Visibility == "" {
		r.Visibility = "public"
	}
	if err := v.Validate(r); err != nil {
		return err
	}
	return nil
}

type ReactQuoteRequest struct {
	ReactionType string `json:"reaction_type" validate:"required,oneof=like love smile wow inlove haha"`
}

func (r *ReactQuoteRequest) bind(c fiber.Ctx, v *utls.Validator) error {
	if err := c.Bind().Body(r); err != nil {
		return err
	}
	if err := v.Validate(r); err != nil {
		return err
	}
	return nil
}