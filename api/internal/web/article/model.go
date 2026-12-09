package article

import (
	"time"

	"github.com/gofiber/fiber/v3"

	"elearning-social-platform/api/pkg/utls"
)

type Article struct {
	Id           int        `json:"id" db:"id"`
	Title        string     `json:"title" db:"title"`
	Description  *string    `json:"description" db:"description"`
	Content      string     `json:"content" db:"content"`
	CoverImage   *string    `json:"cover_image" db:"cover_image"`
	CategoryId   *int       `json:"category_id" db:"category_id"`
	CategoryName *string    `json:"category_name" db:"category_name"`
	Tags         []string   `json:"tags" db:"tags"`
	AuthorId     int        `json:"author_id" db:"author_id"`
	AuthorName   *string    `json:"author_name" db:"author_name"`
	AuthorAvatar *string    `json:"author_avatar" db:"author_avatar"`
	ViewCount    int        `json:"view_count" db:"view_count"`
	LikeCount    int        `json:"like_count" db:"like_count"`
	CreatedAt    time.Time  `json:"created_at" db:"created_at"`
	UpdatedAt    *time.Time `json:"updated_at" db:"updated_at"`
	IsSaved      bool       `json:"is_saved,omitempty" db:"-"`
}

type ArticleCategory struct {
	Id   int    `json:"id" db:"id"`
	Name string `json:"name" db:"name"`
}

type ArticleListResponse struct {
	Articles []Article `json:"articles"`
	Total    int       `json:"total"`
}

// Request for creating an article
type CreateArticleRequest struct {
	Title       string `form:"title" json:"title" validate:"required"`
	Description string `form:"description" json:"description"`
	Content     string `form:"content" json:"content" validate:"required"`
	CategoryId  int    `form:"category_id" json:"category_id" validate:"required"`
	Tags        string `form:"tags" json:"tags"` // comma-separated, parsed in handler
	CoverImage  string `form:"-" json:"-"`        // set internally after file upload
}

func (r *CreateArticleRequest) bind(c fiber.Ctx, v *utls.Validator) error {
	if err := c.Bind().Body(r); err != nil {
		return err
	}
	if err := v.Validate(r); err != nil {
		return err
	}
	return nil
}

// Request for updating an article
type UpdateArticleRequest struct {
	Title       string `form:"title" json:"title" validate:"required"`
	Description string `form:"description" json:"description"`
	Content     string `form:"content" json:"content" validate:"required"`
	CategoryId  int    `form:"category_id" json:"category_id" validate:"required"`
	Tags        string `form:"tags" json:"tags"`
	CoverImage  string `form:"-" json:"-"`
}

func (r *UpdateArticleRequest) bind(c fiber.Ctx, v *utls.Validator) error {
	if err := c.Bind().Body(r); err != nil {
		return err
	}
	if err := v.Validate(r); err != nil {
		return err
	}
	return nil
}

// List query params: filter=popular|latest|following, category_id, search, page, per_page
type ArticleListRequest struct {
	Filter     string `query:"filter"`
	CategoryId int    `query:"category_id"`
	Search     string `query:"q"`
	Page       int    `query:"page"`
	PerPage    int    `query:"per_page"`
}

func (r *ArticleListRequest) bind(c fiber.Ctx) error {
	if err := c.Bind().Query(r); err != nil {
		return err
	}
	if r.Page == 0 {
		r.Page = 1
	}
	if r.PerPage == 0 {
		r.PerPage = 20
	}
	if r.Filter == "" {
		r.Filter = "popular"
	}
	return nil
}