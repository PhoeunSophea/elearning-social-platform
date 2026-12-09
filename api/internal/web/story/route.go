package story

import (
	"github.com/gofiber/fiber/v3"
	"github.com/jmoiron/sqlx"
)

type StoryRoute struct {
	handler *StoryHandler
	app     *fiber.App
}

func NewStoryRoute(app *fiber.App, db *sqlx.DB) *StoryRoute {
	repo := NewStoryRepoImpl(db)
	svc := NewStoryServiceImpl(repo)
	h := NewStoryHandler(svc)

	v1 := app.Group("/api/v1/web")
	stories := v1.Group("/stories")

	stories.Get("/", h.ShowActive)
	stories.Post("/", h.Create)
	stories.Delete("/:id", h.Delete)
	stories.Post("/:id/like", h.ToggleLike)  
    stories.Post("/:id/save", h.ToggleSave)

	return &StoryRoute{handler: h, app: app}
}