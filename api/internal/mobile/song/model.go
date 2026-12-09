package song

import (
	"strconv"
	"time"

	"github.com/gofiber/fiber/v3"

	"elearning-social-platform/api/pkg/utls"
)

// Song mirrors tbl_songs.
type Song struct {
	Id              int        `json:"id" db:"id"`
	Title           string     `json:"title" db:"title"`
	Artist          string     `json:"artist" db:"artist"`
	AudioUrl        string     `json:"audio_url" db:"audio_url"`
	CoverUrl        *string    `json:"cover_url" db:"cover_url"`
	DurationSeconds int        `json:"duration_seconds" db:"duration_seconds"`
	Category        string     `json:"category" db:"category"`
	PlayCount       int        `json:"play_count" db:"play_count"`
	CreatedBy       *int       `json:"created_by" db:"created_by"`
	CreatedAt       time.Time  `json:"created_at" db:"created_at"`
	UpdatedBy       *int       `json:"updated_by" db:"updated_by"`
	UpdatedAt       *time.Time `json:"updated_at" db:"updated_at"`
	DeletedBy       *int       `json:"deleted_by" db:"deleted_by"`
	DeletedAt       *time.Time `json:"deleted_at" db:"deleted_at"`
}

// SongFeedItem is the shape returned to the mobile app (list + detail).
type SongFeedItem struct {
	Id              int       `json:"id" db:"id"`
	Title           string    `json:"title" db:"title"`
	Artist          string    `json:"artist" db:"artist"`
	AudioUrl        string    `json:"audio_url" db:"audio_url"`
	CoverUrl        *string   `json:"cover_url" db:"cover_url"`
	DurationSeconds int       `json:"duration_seconds" db:"duration_seconds"`
	Category        string    `json:"category" db:"category"`
	PlayCount       int       `json:"play_count" db:"play_count"`
	CreatedAt       time.Time `json:"created_at" db:"created_at"`
	LikeCount       int       `json:"like_count" db:"like_count"`
	Liked           bool      `json:"liked" db:"liked"`
}

type SongFeedResponse struct {
	Songs []SongFeedItem `json:"songs"`
	Total int            `json:"total"`
}

// SongShowRequest handles list query params (page, perpage, category, sort).
type SongShowRequest struct {
	Page     int    `query:"page"`
	Perpage  int    `query:"perpage"`
	Category string `query:"category"`
	Sort     string `query:"sort"`
}

func (r *SongShowRequest) bind(c fiber.Ctx, v *utls.Validator) error {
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

// CreateSongRequest is used for uploading a new song (admin only for now).
type CreateSongRequest struct {
	Title           string `json:"title" form:"title" validate:"required,min=1,max=255"`
	Artist          string `json:"artist" form:"artist" validate:"required,min=1,max=255"`
	AudioUrl        string `json:"audio_url" form:"audio_url" validate:"required"`
	CoverUrl        string `json:"cover_url" form:"cover_url"`
	Category        string `json:"category" form:"category"`
	DurationSeconds int    `json:"duration_seconds" form:"duration_seconds"`
}

func (r *CreateSongRequest) bind(c fiber.Ctx, v *utls.Validator) error {
	if err := c.Bind().Body(r); err != nil {
		return err
	}
	if r.Category == "" {
		r.Category = "Uncategorized"
	}
	if err := v.Validate(r); err != nil {
		return err
	}
	return nil
}