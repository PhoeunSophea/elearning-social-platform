package handler

import (
	"elearning-social-platform/api/internal/mobile/auth"
	"elearning-social-platform/api/internal/mobile/post"
	"elearning-social-platform/api/internal/mobile/song" 
	"elearning-social-platform/api/internal/mobile/story"
	"elearning-social-platform/api/internal/mobile/user"
	"elearning-social-platform/api/internal/mobile/websocket"

	webauth "elearning-social-platform/api/internal/web/auth"
	webpost "elearning-social-platform/api/internal/web/post"
	webquote "elearning-social-platform/api/internal/web/quote"
	websong "elearning-social-platform/api/internal/web/song"
	webstory "elearning-social-platform/api/internal/web/story"
	webarticle "elearning-social-platform/api/internal/web/article"
	webuser "elearning-social-platform/api/internal/web/user"
	webnotification "elearning-social-platform/api/internal/web/notification"

	"elearning-social-platform/api/pkg/middlewares"
	"github.com/gofiber/fiber/v3/middleware/static"
	"github.com/gofiber/fiber/v3"
	"github.com/jmoiron/sqlx"
	"github.com/redis/go-redis/v9"
)

type ServiceHandlers struct {
	Mobile *MobileService
	Web    *WebService
}

func NewServiceHandlers(a *fiber.App, db *sqlx.DB, rdb *redis.Client, wsmgr *websocket.WebSocketManager) *ServiceHandlers {
	a.Use("/uploads", static.New("./uploads"))
	//  Register public routes (
	mobileAuthRoute := auth.NewAuthRoute(a, db, rdb)
	webAuthRoute := webauth.NewAuthRoute(a, db, rdb)
	mobilePublicUserRoute := user.NewPublicUserRoute(a, db, rdb)
	webPublicUserRoute := webuser.NewPublicUserRoute(a, db, rdb)

	// JWT middleware 
	middlewares.NewJwtMinddleWare(a, db, rdb)

	//  Register protected routes 
	return &ServiceHandlers{
		Mobile: NewMobileService(a, db, rdb, mobileAuthRoute, mobilePublicUserRoute),
		Web:    NewWebService(a, db, rdb, webAuthRoute, webPublicUserRoute),
	}
}

type MobileService struct {
	Auth       *auth.AuthRoute
	PublicUser *user.UserRoute
	User       *user.UserRoute
	Post       *post.PostRoute
	Story      *story.StoryRoute
	Song       *song.SongRoute 
}

func NewMobileService(a *fiber.App, db *sqlx.DB, rdb *redis.Client, authRoute *auth.AuthRoute, publicUserRoute *user.UserRoute) *MobileService {
	userRoute := user.NewUserRoute(a, db, rdb)
	postRoute := post.NewPostRoute(a, db)
	storyRoute := story.NewStoryRoute(a, db)
	songRoute := song.NewSongRoute(a, db) 

	return &MobileService{
		Auth:       authRoute,
		PublicUser: publicUserRoute,
		User:       userRoute,
		Post:       postRoute,
		Story:      storyRoute,
		Song:       songRoute, 
	}
}

type WebService struct {
	Auth       *webauth.AuthRoute
	PublicUser *webuser.UserRoute
	User       *webuser.UserRoute
	Post       *webpost.PostRoute
	Story      *webstory.StoryRoute
	Quote      *webquote.QuoteRoute
	Song       *websong.SongRoute
	Article    *webarticle.ArticleRoute
	Notification *webnotification.NotificationRoute
}

func NewWebService(a *fiber.App, db *sqlx.DB, rdb *redis.Client, authRoute *webauth.AuthRoute, publicUserRoute *webuser.UserRoute) *WebService {
	notificationRoute := webnotification.NewNotificationRoute(a, db)  

	userRoute := webuser.NewUserRoute(a, db, rdb, notificationRoute.Service)  
	postRoute := webpost.NewPostRoute(a, db, notificationRoute.Service)   

	storyRoute := webstory.NewStoryRoute(a, db)
	quoteRoute := webquote.NewQuoteRoute(a, db)
	songRoute := websong.NewSongRoute(a, db)
	articleRoute := webarticle.NewArticleRoute(a, db, rdb)

	return &WebService{
		Auth:       authRoute,
		PublicUser: publicUserRoute,
		User:       userRoute,
		Post:       postRoute,
		Story:      storyRoute,
		Quote:      quoteRoute,
		Song:       songRoute,
		Article: articleRoute,
		Notification: notificationRoute,  
	}
}