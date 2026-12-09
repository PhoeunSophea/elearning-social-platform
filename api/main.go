package main

import (
	//community package
	"fmt"

	//internal packages
	config "elearning-social-platform/api/config"
	"elearning-social-platform/api/config/database"
	"elearning-social-platform/api/config/redis"
	"elearning-social-platform/api/handler"
	"elearning-social-platform/api/internal/mobile/websocket"
	"elearning-social-platform/api/pkg/logs"
	"elearning-social-platform/api/pkg/translate"
	"elearning-social-platform/api/router"
	"log"
)

func main() {

	//Initalize config
	app_configs := config.NewConfig()

	//Initalize database e.g '20+connections opened'
	db_pool := database.GetDB()
	defer db_pool.Close()

	// Initialize Redis client
	rdb := redis.NewRedisClient()

	//Initalize WebSocket Manager

	ws_manager := websocket.NewWebSocketManager()

	//SetupRouter
	app := router.New()

	if err := translate.Init(); err != nil {
		logs.NewCustomLog("FailedInitializeI18n", err.Err.Error(), "error")
	}

	//Initalize Service handler e.g 'admin', 'front'
	h := handler.NewServiceHandlers(app, db_pool, rdb, ws_manager)
	_ = h

	
	//start Http Server (entering even loop)
	if err := app.Listen(fmt.Sprintf("%s:%d", app_configs.AppHost, app_configs.AppPort)); err != nil {
		log.Fatal(err)
	}

}
