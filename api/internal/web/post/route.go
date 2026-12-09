package post

import (
	
	"elearning-social-platform/api/internal/web/notification"
	"github.com/gofiber/fiber/v3"
	"github.com/jmoiron/sqlx"
	"github.com/gofiber/fiber/v3/middleware/static"
)

type PostRoute struct {
	handler *PostHandler
	app     *fiber.App
}

func NewPostRoute(app *fiber.App, db *sqlx.DB, notifSvc notification.NotificationService) *PostRoute {
	repo := NewPostRepoImpl(db)
	svc := NewPostServiceImpl(repo, notifSvc)
	h := NewPostHandler(svc)

	v1 := app.Group("/api/v1/web")
	posts := v1.Group("/posts")

	app.Use("/uploads", static.New("./uploads"))

	posts.Get("/", h.Show)
	posts.Get("/me", h.ShowMyPosts)
	posts.Get("/saved", h.ShowSavedPosts)
	posts.Get("/popular", h.ShowPopular)
	posts.Get("/hashtag/:tag", h.ShowByHashtag)
	posts.Get("/:id", h.ShowOne)
	posts.Post("/", h.Create)
	posts.Post("/:id/react", h.React)
	posts.Delete("/:id/react", h.Unreact)
	posts.Post("/:id/comments", h.CreateComment)
	posts.Get("/:id/comments", h.ShowComments)
	posts.Get("/user/:userId", h.ShowUserPosts)
	posts.Delete("/comments/:commentId", h.DeleteComment)
	posts.Post("/:id/view", h.IncrementView)
	posts.Post("/:id/share", h.SharePost)
	posts.Post("/share-quote/:quoteId", h.ShareQuote)
	posts.Post("/share-article/:articleId", h.ShareArticle)
	posts.Post("/:id/save", h.SavePost)
	posts.Delete("/:id/save", h.UnsavePost)
	posts.Delete("/user/:userId", h.DeletePostsByUser)
	posts.Put("/:id", h.UpdatePost)
	posts.Delete("/:id", h.DeletePost)

	return &PostRoute{handler: h, app: app}
}