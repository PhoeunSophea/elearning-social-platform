package notification

import "time"

type Notification struct {
	Id        int       `json:"id" db:"id"`
	UserId    int       `json:"user_id" db:"user_id"`
	ActorId   int       `json:"actor_id" db:"actor_id"`
	Type      string    `json:"type" db:"type"`
	PostId    *int      `json:"post_id" db:"post_id"`
	IsRead    bool      `json:"is_read" db:"is_read"`
	CreatedAt time.Time `json:"created_at" db:"created_at"`
}

// NotificationItem — joined with actor's info for display
type NotificationItem struct {
	Id          int       `json:"id" db:"id"`
	Type        string    `json:"type" db:"type"`
	PostId      *int      `json:"post_id" db:"post_id"`
	IsRead      bool      `json:"is_read" db:"is_read"`
	CreatedAt   time.Time `json:"created_at" db:"created_at"`
	ActorId     int       `json:"actor_id" db:"actor_id"`
	ActorName   string    `json:"actor_name" db:"actor_name"`
	ActorAvatar *string   `json:"actor_avatar" db:"actor_avatar"`
	IsFollowing bool      `json:"is_following" db:"is_following"`
}

type NotificationListResponse struct {
	Notifications []NotificationItem `json:"notifications"`
	Total         int                `json:"total"`
	UnreadCount   int                `json:"unread_count"`
}