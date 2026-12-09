package story

import (
	"fmt"
	"time"
	error_responses "elearning-social-platform/api/pkg/responses"

	"github.com/jmoiron/sqlx"
)

type StoryRepo interface {
	Create(userID int, imageURL string, mediaType string) (*Story, *error_responses.ErrorResponse)
	ShowActive(currentUserID int) ([]StoryGroup, *error_responses.ErrorResponse)
	Delete(storyID, userID int) *error_responses.ErrorResponse
	ToggleReaction(storyID, userID int, reactionType string) (bool, *error_responses.ErrorResponse) 
}

type StoryRepoImpl struct {
	db *sqlx.DB
}

func NewStoryRepoImpl(db *sqlx.DB) *StoryRepoImpl {
	return &StoryRepoImpl{db: db}
}

func (r *StoryRepoImpl) Create(userID int, imageURL string, mediaType string) (*Story, *error_responses.ErrorResponse) {   // ➕
	msg := error_responses.ErrorResponse{}

	var newID int
	err := r.db.QueryRowx(
		`INSERT INTO tbl_stories (user_id, image_url, media_type, expires_at, created_by, created_at)
		 VALUES ($1, $2, $3, NOW() + INTERVAL '14 days', $4, NOW()) RETURNING id`,  
		userID, imageURL, mediaType, userID,   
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
	StoryId   int       `db:"story_id"`
	ImageUrl  string    `db:"image_url"`
	MediaType string    `db:"media_type"`  
	CreatedAt time.Time `db:"created_at"`
	UserId    int       `db:"user_id"`
	UserName  string    `db:"user_name"`
	FirstName *string   `db:"first_name"`
	LastName  *string   `db:"last_name"`
	AvatarUrl *string   `db:"avatar_url"`
	LikeCount int        `db:"like_count"`
	Liked     bool       `db:"liked"`     
	Saved     bool       `db:"saved"` 
}
func (r *StoryRepoImpl) ShowActive(currentUserID int) ([]StoryGroup, *error_responses.ErrorResponse) {
	msg := error_responses.ErrorResponse{}

	query := `
		SELECT
			s.id AS story_id, s.image_url, s.media_type, s.created_at,
			u.id AS user_id, u.user_name, u.first_name, u.last_name, u.avatar_url,
			COALESCE(lc.like_count, 0) AS like_count,
			EXISTS(
				SELECT 1 FROM tbl_story_reactions r
				WHERE r.story_id = s.id AND r.user_id = $1 AND r.type = 'like'
			) AS liked,
			EXISTS(
				SELECT 1 FROM tbl_story_reactions r
				WHERE r.story_id = s.id AND r.user_id = $1 AND r.type = 'save'
			) AS saved
		FROM tbl_stories s
		JOIN tbl_users u ON u.id = s.user_id
		LEFT JOIN (
			SELECT story_id, COUNT(*) AS like_count
			FROM tbl_story_reactions
			WHERE type = 'like'
			GROUP BY story_id
		) lc ON lc.story_id = s.id
		WHERE s.deleted_at IS NULL AND s.expires_at > NOW()
		ORDER BY (s.user_id = $1) DESC, s.user_id, s.created_at ASC
	`
	var rows []flatStoryRow
	if err := r.db.Select(&rows, query, currentUserID); err != nil {
		return nil, msg.NewErrorResponse("database_error", err)
	}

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
			MediaType: row.MediaType,
			CreatedAt: row.CreatedAt,
			LikeCount: row.LikeCount,
			Liked:     row.Liked,
			Saved:     row.Saved,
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

func (r *StoryRepoImpl) ToggleReaction(storyID, userID int, reactionType string) (bool, *error_responses.ErrorResponse) {
	msg := error_responses.ErrorResponse{}

	res, err := r.db.Exec(
		`DELETE FROM tbl_story_reactions WHERE story_id = $1 AND user_id = $2 AND type = $3`,
		storyID, userID, reactionType,
	)
	if err != nil {
		return false, msg.NewErrorResponse("database_error", err)
	}
	if n, _ := res.RowsAffected(); n > 0 {
		return false, nil 
	}

	_, err = r.db.Exec(
		`INSERT INTO tbl_story_reactions (story_id, user_id, type, created_at) VALUES ($1, $2, $3, NOW())`,
		storyID, userID, reactionType,
	)
	if err != nil {
		return false, msg.NewErrorResponse("database_error", fmt.Errorf("failed to toggle reaction: %w", err))
	}
	return true, nil 
}