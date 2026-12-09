package post

import (
	"time"
	"strconv"

	"github.com/gofiber/fiber/v3"

	"elearning-social-platform/api/pkg/share"
	"elearning-social-platform/api/pkg/utls"
)

// Post mirrors tbl_posts.
type Post struct {
	Id        int        `json:"id" db:"id"`
	UserId    int        `json:"user_id" db:"user_id"`
	Content   *string    `json:"content" db:"content"`
	VideoUrl  *string    `json:"video_url" db:"video_url"`
	ViewCount int        `json:"view_count" db:"view_count"`
	StatusId  *int       `json:"status_id" db:"status_id"`
	Order     *int       `json:"order" db:"order"`
	CreatedBy *int       `json:"created_by" db:"created_by"`
	CreatedAt time.Time  `json:"created_at" db:"created_at"`
	UpdatedBy *int       `json:"updated_by" db:"updated_by"`
	UpdatedAt *time.Time `json:"updated_at" db:"updated_at"`
	DeletedBy *int       `json:"deleted_by" db:"deleted_by"`
	DeletedAt *time.Time `json:"deleted_at" db:"deleted_at"`
}

// PostImage mirrors tbl_post_images.
type PostImage struct {
	Id       int    `json:"id" db:"id"`
	PostId   int    `json:"post_id" db:"post_id"`
	ImageUrl string `json:"image_url" db:"image_url"`
	Position int    `json:"position" db:"position"`
}

// PostSticker mirrors tbl_post_stickers.
type PostSticker struct {
	Id        int    `json:"id" db:"id"`
	PostId    int    `json:"post_id" db:"post_id"`
	StickerId string `json:"sticker_id" db:"sticker_id"`
	Position  int    `json:"position" db:"position"`
}

// PostFeedItem 
type PostFeedItem struct {
	Id            int           `json:"id" db:"id"`
	UserId        int           `json:"user_id" db:"user_id"`
	UserName      string        `json:"user_name" db:"user_name"`
	FirstName     *string       `json:"first_name" db:"first_name"`
	LastName      *string       `json:"last_name" db:"last_name"`
	AvatarUrl     *string       `json:"avatar_url" db:"avatar_url"`
	Content       *string       `json:"content" db:"content"`
	VideoUrl      *string       `json:"video_url" db:"video_url"`
	ViewCount     int           `json:"view_count" db:"view_count"`
	CreatedAt     time.Time     `json:"created_at" db:"created_at"`
	Images        []string      `json:"images"`
	Stickers      []string      `json:"stickers"`
	ReactionCount int           `json:"reaction_count" db:"reaction_count"`
	MyReaction    *string       `json:"my_reaction" db:"my_reaction"`
	CommentCount  int           `json:"comment_count" db:"comment_count"`
	ShareCount    int           `json:"share_count" db:"share_count"`
	SaveCount     int           `json:"save_count" db:"save_count"`
	SharedPostId  *int          `json:"-" db:"shared_post_id"`
	SharedPost    *PostFeedItem `json:"shared_post,omitempty"`
	SharedQuoteId *int          `json:"shared_quote_id" db:"shared_quote_id"`   
	SharedQuote   *QuoteMini    `json:"shared_quote,omitempty"`
	SharedArticleId *int          `json:"shared_article_id" db:"shared_article_id"`
	SharedArticle   *ArticleMini  `json:"shared_article,omitempty"`
	IsFollowing   bool          `json:"is_following" db:"is_following"`
	IsFollowedBy  bool          `json:"is_followed_by" db:"is_followed_by"`
	IsSaved       bool          `json:"is_saved" db:"is_saved"`
}

type PostFeedResponse struct {
	Posts []PostFeedItem `json:"posts"`
	Total int            `json:"total"`
}

// PostShowRequest 
type PostShowRequest struct {
	PageOption share.Paging `json:"paging_options" query:"paging_options"`
}

func (r *PostShowRequest) bind(c fiber.Ctx, v *utls.Validator) error {
	page := 1
	perPage := 50

	if value := c.Query("paging_options[page]"); value != "" {
		if parsed, err := strconv.Atoi(value); err == nil && parsed > 0 {
			page = parsed
		}
	}

	if value := c.Query("paging_options[perpage]"); value != "" {
		if parsed, err := strconv.Atoi(value); err == nil && parsed > 0 {
			perPage = parsed
		}
	}

	r.PageOption.Page = page
	r.PageOption.Perpage = perPage

	return nil
}

// CreatePostRequest — body for creating a new post.
type CreatePostRequest struct {
	Content   string   `json:"content" form:"content"`
	ImageUrls []string `json:"image_urls" form:"image_urls"`
	StickerIds []string `json:"sticker_ids" form:"sticker_ids"`
	VideoUrl   string   `json:"video_url" form:"video_url"`
}

func (r *CreatePostRequest) bind(c fiber.Ctx, v *utls.Validator) error {
	if c.IsMultipart() {
		r.Content = c.FormValue("content")
		if form, err := c.MultipartForm(); err == nil {
			r.ImageUrls = append(r.ImageUrls, form.Value["image_urls"]...)
			r.ImageUrls = append(r.ImageUrls, form.Value["image_urls[]"]...)
		} else {
			return err
		}
	} else {
		if err := c.Bind().Body(r); err != nil {
			return err
		}
	}
	if err := v.Validate(r); err != nil {
		return err
	}
	return nil
}

// UpdatePostRequest 
type UpdatePostRequest struct {
	Content     string   `json:"content" form:"content"`
	KeepImages  []string `json:"keep_images" form:"keep_images"`
	ImageUrls   []string `json:"image_urls" form:"image_urls"`
	RemoveVideo bool     `json:"remove_video" form:"remove_video"`
	VideoUrl    string   `json:"video_url" form:"video_url"`
}

func (r *UpdatePostRequest) bind(c fiber.Ctx, v *utls.Validator) error {
	if c.IsMultipart() {
		r.Content = c.FormValue("content")
		r.RemoveVideo = c.FormValue("remove_video") == "true" || c.FormValue("remove_video") == "1"
		if form, err := c.MultipartForm(); err == nil {
			r.KeepImages = append(r.KeepImages, form.Value["keep_images"]...)
			r.KeepImages = append(r.KeepImages, form.Value["keep_images[]"]...)
			r.ImageUrls = append(r.ImageUrls, form.Value["image_urls"]...)
			r.ImageUrls = append(r.ImageUrls, form.Value["image_urls[]"]...)
		} else {
			return err
		}
	} else {
		if err := c.Bind().Body(r); err != nil {
			return err
		}
	}
	return nil
}


type ReactRequest struct {
	ReactionType string `json:"reaction_type" validate:"required,oneof=like love haha wow sad angry"`
}

func (r *ReactRequest) bind(c fiber.Ctx, v *utls.Validator) error {
	if err := c.Bind().Body(r); err != nil {
		return err
	}
	if err := v.Validate(r); err != nil {
		return err
	}
	return nil
}


type Comment struct {
	Id        int        `json:"id" db:"id"`
	PostId    int        `json:"post_id" db:"post_id"`
	UserId    int        `json:"user_id" db:"user_id"`
	UserName  string     `json:"user_name" db:"user_name"`
	FirstName *string    `json:"first_name" db:"first_name"`
	LastName  *string    `json:"last_name" db:"last_name"`
	AvatarUrl *string    `json:"avatar_url" db:"avatar_url"`
	ParentId  *int       `json:"parent_id" db:"parent_id"`
	Content   string     `json:"content" db:"content"`
	CreatedAt time.Time  `json:"created_at" db:"created_at"`
	Replies   []Comment  `json:"replies,omitempty"`
}

type CreateCommentRequest struct {
	Content  string `json:"content" validate:"required"`
	ParentId *int   `json:"parent_id"`
}

func (r *CreateCommentRequest) bind(c fiber.Ctx, v *utls.Validator) error {
	if err := c.Bind().Body(r); err != nil {
		return err
	}
	if err := v.Validate(r); err != nil {
		return err
	}
	return nil
}

// SharePostRequest 
type SharePostRequest struct {
	Content string `json:"content"`
}

type QuoteMini struct {
	Id         int     `json:"id" db:"id"`
	Title      string  `json:"title" db:"title"`
	Content    string  `json:"content" db:"content"`
	Category   string  `json:"category" db:"category"`
	AuthorName string  `json:"author_name" db:"author_name"`
	AuthorAvatar *string `json:"author_avatar" db:"author_avatar"`
}

// ArticleMini 
type ArticleMini struct {
	Id           int     `json:"id" db:"id"`
	Title        string  `json:"title" db:"title"`
	Description  *string `json:"description" db:"description"`
	CoverImage   *string `json:"cover_image" db:"cover_image"`
	AuthorName   string  `json:"author_name" db:"author_name"`
	AuthorAvatar *string `json:"author_avatar" db:"author_avatar"`
}