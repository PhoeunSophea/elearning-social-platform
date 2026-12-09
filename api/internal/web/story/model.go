package story


import (
	"mime/multipart"
	"time"

	"github.com/gofiber/fiber/v3"

	"elearning-social-platform/api/pkg/utls"
)

// Story mirrors tbl_stories.
type Story struct {
	Id        int        `json:"id" db:"id"`
	UserId    int        `json:"user_id" db:"user_id"`
	ImageUrl  string     `json:"image_url" db:"image_url"`
	MediaType string     `json:"media_type" db:"media_type"`
	ExpiresAt time.Time  `json:"expires_at" db:"expires_at"`
	StatusId  *int       `json:"status_id" db:"status_id"`
	Order     *int       `json:"order" db:"order"`
	CreatedBy *int       `json:"created_by" db:"created_by"`
	CreatedAt time.Time  `json:"created_at" db:"created_at"`
	UpdatedBy *int       `json:"updated_by" db:"updated_by"`
	UpdatedAt *time.Time `json:"updated_at" db:"updated_at"`
	DeletedBy *int       `json:"deleted_by" db:"deleted_by"`
	DeletedAt *time.Time `json:"deleted_at" db:"deleted_at"`
}

// StoryReaction mirrors tbl_story_reactions.
type StoryReaction struct {
	Id        int       `json:"id" db:"id"`
	StoryId   int       `json:"story_id" db:"story_id"`
	UserId    int       `json:"user_id" db:"user_id"`
	Type      string    `json:"type" db:"type"` // "like" | "save"
	CreatedAt time.Time `json:"created_at" db:"created_at"`
}

// StoryItem is a single story row joined with author info (used inside a group).
type StoryItem struct {
	Id        int       `json:"id" db:"id"`
	ImageUrl  string    `json:"image_url" db:"image_url"`
	MediaType string    `json:"media_type" db:"media_type"`
	CreatedAt time.Time `json:"created_at" db:"created_at"`
	LikeCount int        `json:"like_count" db:"like_count"`   
	Liked     bool       `json:"liked" db:"liked"`            
	Saved     bool       `json:"saved" db:"saved"`            
}

// what the Flutter "story circle" list renders (one circle per group).
type StoryGroup struct {
	UserId    int         `json:"user_id"`
	UserName  string      `json:"user_name"`
	FirstName *string     `json:"first_name"`
	LastName  *string     `json:"last_name"`
	AvatarUrl *string     `json:"avatar_url"`
	Stories   []StoryItem `json:"stories"`
}

// CreateStoryRequest — multipart body for POST /stories
type CreateStoryRequest struct {
	ImageUrl string `json:"-"` // set internally after file upload
}

func (r *CreateStoryRequest) bind(c fiber.Ctx, v *utls.Validator) error {
	return nil // validated manually in handler since it's file-upload only
}

func storyImageExtension(contentType string, filename string) (string, bool) {
	switch contentType {
	case "image/jpeg", "image/jpg":
		return ".jpg", true
	case "image/png":
		return ".png", true
	case "image/webp":
		return ".webp", true
	case "video/mp4":
		return ".mp4", true
	case "video/webm":
		return ".webm", true
	case "video/quicktime":
		return ".mov", true
	default:
		return "", false
	}
}

func isVideoExt(ext string) bool {
	switch ext {
	case ".mp4", ".webm", ".mov":
		return true
	default:
		return false
	}
}

var _ = multipart.Form{} 