package user

import (
	"github.com/gofiber/fiber/v3"
	"github.com/jmoiron/sqlx"
	"github.com/redis/go-redis/v9"

	"elearning-social-platform/api/internal/web/notification"
)

type UserRoute struct {
	handler *UserHandler
	app     *fiber.App
}

func NewPublicUserRoute(app *fiber.App, db_pool *sqlx.DB, rdb *redis.Client) *UserRoute {
	repo := NewUserRepoImpl(db_pool)
	svc := NewUserServiceImpl(repo, rdb, nil)
	h := NewUserHandler(svc)

	app.Post("/api/v1/web/users/register", h.Register)
	return &UserRoute{
		handler: h,
		app:     app,
	}
}

func NewUserRoute(app *fiber.App, db *sqlx.DB, rdb *redis.Client, notifSvc notification.NotificationService) *UserRoute {
	repo := NewUserRepoImpl(db)
	svc := NewUserServiceImpl(repo, rdb, notifSvc)
	h := NewUserHandler(svc)

	v1 := app.Group("/api/v1/web")
	users := v1.Group("/users")

	users.Get("/", h.Show)
	users.Get("/me", h.Me)
	users.Get("/following", h.ShowFollowingUsers)
	users.Put("/me", h.UpdateMe)
	users.Get("/me/stats", h.MeStats)
	users.Post("/:id/follow", h.Follow)
	users.Get("/:id/profile", h.ShowProfile)
	users.Delete("/:id/follow", h.Unfollow)
	users.Get("/:id", h.ShowOne)
	users.Post("/create", h.UserCreate)
	users.Put("/update/:id", h.UpdatedUser)
	users.Delete("/delete/:id", h.DeleteUser)

	users.Get("/form/create", h.GetUserFormCreate)
	users.Get("/form/update/:id", h.GetUserFormUpdate)

	return &UserRoute{handler: h, app: app}
}
