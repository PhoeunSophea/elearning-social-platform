package notification

import (
	"github.com/gofiber/fiber/v3"
	"github.com/jmoiron/sqlx"
)

type NotificationRoute struct {
	handler *NotificationHandler
	app     *fiber.App
	Service NotificationService
}

func NewNotificationRoute(app *fiber.App, db *sqlx.DB) *NotificationRoute {
	repo := NewNotificationRepoImpl(db)
	svc := NewNotificationServiceImpl(repo)
	h := NewNotificationHandler(svc)

	v1 := app.Group("/api/v1/web")
	notifs := v1.Group("/notifications")

	notifs.Get("/", h.Show)
	notifs.Put("/:id/read", h.MarkRead)
	notifs.Put("/read-all", h.MarkAllRead)
	notifs.Delete("/:id", h.Delete)

	return &NotificationRoute{handler: h, app: app, Service: svc} 

}