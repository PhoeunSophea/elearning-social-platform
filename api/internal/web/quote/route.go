package quote

import (
	"github.com/gofiber/fiber/v3"
	"github.com/jmoiron/sqlx"
)

type QuoteRoute struct {
	handler *QuoteHandler
	app     *fiber.App
}

func NewQuoteRoute(app *fiber.App, db *sqlx.DB) *QuoteRoute {
	repo := NewQuoteRepoImpl(db)
	svc := NewQuoteServiceImpl(repo)
	h := NewQuoteHandler(svc)

	v1 := app.Group("/api/v1/web")
	quotes := v1.Group("/quotes")

	quotes.Get("/", h.Show)
	quotes.Get("/top", h.TopQuotes)
	quotes.Get("/:id", h.ShowOne)
	quotes.Post("/", h.Create)
	quotes.Post("/:id/react", h.React)
	quotes.Delete("/:id/react", h.Unreact)
	quotes.Post("/:id/view", h.IncrementView)
	quotes.Delete("/:id", h.DeleteQuote)

	return &QuoteRoute{handler: h, app: app}
}