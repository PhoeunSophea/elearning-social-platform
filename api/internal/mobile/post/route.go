package post

import (
	

	// jwtware "github.com/gofiber/contrib/v3/jwt"
	"github.com/gofiber/fiber/v3"
	"github.com/jmoiron/sqlx"
	"github.com/gofiber/fiber/v3/middleware/static"
)

type PostRoute struct {
	handler *PostHandler
	app     *fiber.App
}

func NewPostRoute(app *fiber.App, db *sqlx.DB) *PostRoute {
	repo := NewPostRepoImpl(db)
	svc := NewPostServiceImpl(repo)
	h := NewPostHandler(svc)

	v1 := app.Group("/api/v1/mobile")
	posts := v1.Group("/posts")

	app.Use("/uploads", static.New("./uploads"))

	posts.Get("/", h.Show)
	posts.Get("/me", h.ShowMyPosts)
	posts.Get("/:id", h.ShowOne)
	posts.Post("/", h.Create)
	posts.Post("/:id/react", h.React)
	posts.Delete("/:id/react", h.Unreact)
	posts.Post("/:id/comments", h.CreateComment)
	posts.Get("/:id/comments", h.ShowComments)
	posts.Delete("/comments/:commentId", h.DeleteComment)
	posts.Post("/comments/:commentId/react", h.ReactComment)
    posts.Delete("/comments/:commentId/react", h.UnreactComment)
	posts.Post("/:id/view", h.IncrementView)
	posts.Post("/:id/share", h.SharePost)

	return &PostRoute{handler: h, app: app}
}