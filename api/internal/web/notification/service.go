package notification

import error_responses "elearning-social-platform/api/pkg/responses"

type NotificationService interface {
	Create(userID, actorID int, notifType string, postID *int) error
	Show(userID, page, perPage int) (*NotificationListResponse, *error_responses.ErrorResponse)
	MarkRead(id, userID int) *error_responses.ErrorResponse
	MarkAllRead(userID int) *error_responses.ErrorResponse
	Delete(id, userID int) *error_responses.ErrorResponse  
}

type NotificationServiceImpl struct {
	Repo NotificationRepo
}

func NewNotificationServiceImpl(repo NotificationRepo) *NotificationServiceImpl {
	return &NotificationServiceImpl{Repo: repo}
}

func (s *NotificationServiceImpl) Create(userID, actorID int, notifType string, postID *int) error {
	return s.Repo.Create(userID, actorID, notifType, postID)
}

func (s *NotificationServiceImpl) Show(userID, page, perPage int) (*NotificationListResponse, *error_responses.ErrorResponse) {
	if page < 1 {
		page = 1
	}
	if perPage < 1 {
		perPage = 20
	}
	offset := (page - 1) * perPage

	items, total, err := s.Repo.ShowByUser(userID, perPage, offset)
	if err != nil {
		return nil, err
	}

	unread, uerr := s.Repo.CountUnread(userID)
	if uerr != nil {
		unread = 0
	}

	return &NotificationListResponse{
		Notifications: items,
		Total:         total,
		UnreadCount:   unread,
	}, nil
}

func (s *NotificationServiceImpl) MarkRead(id, userID int) *error_responses.ErrorResponse {
	return s.Repo.MarkRead(id, userID)
}

func (s *NotificationServiceImpl) MarkAllRead(userID int) *error_responses.ErrorResponse {
	return s.Repo.MarkAllRead(userID)
}

func (s *NotificationServiceImpl) Delete(id, userID int) *error_responses.ErrorResponse {
	return s.Repo.Delete(id, userID)
}