package notification

import (
	"fmt"
	error_responses "elearning-social-platform/api/pkg/responses"

	"github.com/jmoiron/sqlx"
)

type NotificationRepo interface {
	Create(userID, actorID int, notifType string, postID *int) error
	ShowByUser(userID, limit, offset int) ([]NotificationItem, int, *error_responses.ErrorResponse)
	CountUnread(userID int) (int, error)
	MarkRead(id, userID int) *error_responses.ErrorResponse
	MarkAllRead(userID int) *error_responses.ErrorResponse
	Delete(id, userID int) *error_responses.ErrorResponse
}

type NotificationRepoImpl struct {
	db *sqlx.DB
}

func NewNotificationRepoImpl(db *sqlx.DB) *NotificationRepoImpl {
	return &NotificationRepoImpl{db: db}
}

// Create — ➕ Skip creating a notification if the actor is acting on their own content
func (r *NotificationRepoImpl) Create(userID, actorID int, notifType string, postID *int) error {
	if userID == actorID {
		return nil // កុំបង្កើត notification ដល់ខ្លួនឯង (ឧ. react post ខ្លួនឯង)
	}
	_, err := r.db.Exec(
		`INSERT INTO tbl_notifications (user_id, actor_id, type, post_id, created_at)
		 VALUES ($1, $2, $3, $4, NOW())`,
		userID, actorID, notifType, postID,
	)
	if err != nil {
		return fmt.Errorf("failed to create notification: %w", err)
	}
	return nil
}

func (r *NotificationRepoImpl) ShowByUser(userID, limit, offset int) ([]NotificationItem, int, *error_responses.ErrorResponse) {
	msg := error_responses.ErrorResponse{}

	var total int
	if err := r.db.Get(&total, `SELECT COUNT(*) FROM tbl_notifications WHERE user_id = $1`, userID); err != nil {
		return nil, 0, msg.NewErrorResponse("database_error", err)
	}

	var items []NotificationItem
	query := `
		SELECT
			n.id, n.type, n.post_id, n.is_read, n.created_at,
			n.actor_id,
			COALESCE(NULLIF(TRIM(CONCAT(u.first_name, ' ', u.last_name)), ''), u.user_name) AS actor_name,
			u.avatar_url AS actor_avatar,
			EXISTS(
				SELECT 1 FROM tbl_follows f
				WHERE f.follower_id = $1 AND f.following_id = n.actor_id
			) AS is_following
		FROM tbl_notifications n
		JOIN tbl_users u ON u.id = n.actor_id
		WHERE n.user_id = $1
		ORDER BY n.created_at DESC
		LIMIT $2 OFFSET $3
	`
	if err := r.db.Select(&items, query, userID, limit, offset); err != nil {
		return nil, 0, msg.NewErrorResponse("database_error", err)
	}

	return items, total, nil
}

func (r *NotificationRepoImpl) CountUnread(userID int) (int, error) {
	var count int
	err := r.db.Get(&count, `SELECT COUNT(*) FROM tbl_notifications WHERE user_id = $1 AND is_read = FALSE`, userID)
	return count, err
}

func (r *NotificationRepoImpl) MarkRead(id, userID int) *error_responses.ErrorResponse {
	msg := error_responses.ErrorResponse{}
	_, err := r.db.Exec(
		`UPDATE tbl_notifications SET is_read = TRUE WHERE id = $1 AND user_id = $2`,
		id, userID,
	)
	if err != nil {
		return msg.NewErrorResponse("mark_read_failed", fmt.Errorf("failed to mark notification read: %w", err))
	}
	return nil
}

func (r *NotificationRepoImpl) MarkAllRead(userID int) *error_responses.ErrorResponse {
	msg := error_responses.ErrorResponse{}
	_, err := r.db.Exec(
		`UPDATE tbl_notifications SET is_read = TRUE WHERE user_id = $1 AND is_read = FALSE`,
		userID,
	)
	if err != nil {
		return msg.NewErrorResponse("mark_all_read_failed", fmt.Errorf("failed to mark all read: %w", err))
	}
	return nil
}

func (r *NotificationRepoImpl) Delete(id, userID int) *error_responses.ErrorResponse {
	msg := error_responses.ErrorResponse{}
	_, err := r.db.Exec(
		`DELETE FROM tbl_notifications WHERE id = $1 AND user_id = $2`,
		id, userID,
	)
	if err != nil {
		return msg.NewErrorResponse("delete_notification_failed", fmt.Errorf("failed to delete notification: %w", err))
	}
	return nil
}