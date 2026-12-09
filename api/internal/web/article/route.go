package article

import (
	"github.com/gofiber/fiber/v3"
	"github.com/jmoiron/sqlx"
	"github.com/redis/go-redis/v9"
)

type ArticleRoute struct {
	handler *ArticleHandler
	app     *fiber.App
}

func NewArticleRoute(app *fiber.App, db *sqlx.DB, rdb *redis.Client) *ArticleRoute {
	repo := NewArticleRepoImpl(db)
	svc := NewArticleServiceImpl(repo)
	h := NewArticleHandler(svc)

	v1 := app.Group("/api/v1/web")
	articles := v1.Group("/articles")

	articles.Get("/", h.List)
	articles.Get("/categories", h.GetCategories)
	articles.Get("/:id", h.GetOne)
	articles.Post("/", h.Create)
	articles.Put("/:id", h.Update)
	articles.Delete("/:id", h.Delete)
	articles.Post("/:id/view", h.IncrementView)
	articles.Post("/:id/save", h.ToggleSave)

	return &ArticleRoute{handler: h, app: app}
}