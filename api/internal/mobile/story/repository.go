package story

import (
	"fmt"
	"time"
	error_responses "elearning-social-platform/api/pkg/responses"

	"github.com/jmoiron/sqlx"
)

type StoryRepo interface {
	Create(userID int, imageURL string) (*Story, *error_responses.ErrorResponse)
	ShowActive(currentUserID int) ([]StoryGroup, *error_responses.ErrorResponse)
	Delete(storyID, userID int) *error_responses.ErrorResponse
}

type StoryRepoImpl struct {
	db *sqlx.DB
}

func NewStoryRepoImpl(db *sqlx.DB) *StoryRepoImpl {
	return &StoryRepoImpl{db: db}
}

func (r *StoryRepoImpl) Create(userID int, imageURL string) (*Story, *error_responses.ErrorResponse) {
	msg := error_responses.ErrorResponse{}

	var newID int
	err := r.db.QueryRowx(
		`INSERT INTO tbl_stories (user_id, image_url, expires_at, created_by, created_at)
		 VALUES ($1, $2, NOW() + INTERVAL '24 hours', $3, NOW()) RETURNING id`,
		userID, imageURL, userID,
	).Scan(&newID)
	if err != nil {
		return nil, msg.NewErrorResponse("create_story_failed", fmt.Errorf("failed to create story: %w", err))
	}

	var story Story
	if err := r.db.Get(&story, `SELECT * FROM tbl_stories WHERE id = $1`, newID); err != nil {
		return nil, msg.NewErrorResponse("database_error", err)
	}
	return &story, nil
}

// flatStoryRow is the raw joined row before grouping.
type flatStoryRow struct {
	StoryId   int     `db:"story_id"`
	ImageUrl  string  `db:"image_url"`
	CreatedAt time.Time `db:"created_at"`
	UserId    int     `db:"user_id"`
	UserName  string  `db:"user_name"`
	FirstName *string `db:"first_name"`
	LastName  *string `db:"last_name"`
	AvatarUrl *string `db:"avatar_url"`
}

func (r *StoryRepoImpl) ShowActive(currentUserID int) ([]StoryGroup, *error_responses.ErrorResponse) {
	msg := error_responses.ErrorResponse{}

	query := `
		SELECT
			s.id AS story_id, s.image_url, s.created_at,
			u.id AS user_id, u.user_name, u.first_name, u.last_name, u.avatar_url
		FROM tbl_stories s
		JOIN tbl_users u ON u.id = s.user_id
		WHERE s.deleted_at IS NULL AND s.expires_at > NOW()
		ORDER BY (s.user_id = $1) DESC, s.user_id, s.created_at ASC
	`
	var rows []flatStoryRow
	if err := r.db.Select(&rows, query, currentUserID); err != nil {
		return nil, msg.NewErrorResponse("database_error", err)
	}

	// Group flat rows by user_id, preserving the order returned by SQL
	// (current user's group first, thanks to the ORDER BY above).
	groupIndex := make(map[int]int)
	var groups []StoryGroup

	for _, row := range rows {
		idx, exists := groupIndex[row.UserId]
		if !exists {
			groups = append(groups, StoryGroup{
				UserId:    row.UserId,
				UserName:  row.UserName,
				FirstName: row.FirstName,
				LastName:  row.LastName,
				AvatarUrl: row.AvatarUrl,
				Stories:   []StoryItem{},
			})
			idx = len(groups) - 1
			groupIndex[row.UserId] = idx
		}

		groups[idx].Stories = append(groups[idx].Stories, StoryItem{
			Id:        row.StoryId,
			ImageUrl:  row.ImageUrl,
			CreatedAt: row.CreatedAt,
		})
	}

	return groups, nil
}

func (r *StoryRepoImpl) Delete(storyID, userID int) *error_responses.ErrorResponse {
	msg := error_responses.ErrorResponse{}

	var ownerID int
	if err := r.db.Get(&ownerID, `SELECT user_id FROM tbl_stories WHERE id = $1`, storyID); err != nil {
		return msg.NewErrorResponse("story_not_found", err)
	}
	if ownerID != userID {
		return msg.NewErrorResponse("unauthorized", fmt.Errorf("not the story owner"))
	}

	_, err := r.db.Exec(`UPDATE tbl_stories SET deleted_at = NOW(), deleted_by = $1 WHERE id = $2`, userID, storyID)
	if err != nil {
		return msg.NewErrorResponse("delete_story_failed", fmt.Errorf("failed to delete story: %w", err))
	}
	return nil
}