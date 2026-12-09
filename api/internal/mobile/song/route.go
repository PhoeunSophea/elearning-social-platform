package song

import (
	"github.com/gofiber/fiber/v3"
	"github.com/jmoiron/sqlx"
)

type SongRoute struct {
	handler *SongHandler
	app     *fiber.App
}

func NewSongRoute(app *fiber.App, db *sqlx.DB) *SongRoute {
	repo := NewSongRepoImpl(db)
	svc := NewSongServiceImpl(repo)
	h := NewSongHandler(svc)

	v1 := app.Group("/api/v1/mobile")
	songs := v1.Group("/songs")

	songs.Get("/", h.Show)
	songs.Get("/top", h.TopSongs)
	songs.Get("/continue-listening", h.ContinueListening)
	songs.Get("/liked", h.LikedSongs)
	songs.Get("/:id", h.ShowOne)
	songs.Post("/", h.Create)
	songs.Post("/:id/like", h.Like)
	songs.Delete("/:id/like", h.Unlike)
	songs.Post("/:id/play", h.IncrementPlayCount)

	return &SongRoute{handler: h, app: app}
}