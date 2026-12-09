package song

import (
	"fmt"
	"strconv"

	"elearning-social-platform/api/pkg/constants"
	response "elearning-social-platform/api/pkg/http"
	"elearning-social-platform/api/pkg/share"
	"elearning-social-platform/api/pkg/translate"
	"elearning-social-platform/api/pkg/utls"

	"github.com/gofiber/fiber/v3"
)

type SongHandler struct {
	Service SongService
}

func NewSongHandler(svc *SongServiceImpl) *SongHandler {
	return &SongHandler{Service: svc}
}

func songError(c fiber.Ctx, status int, messageID string, statusCode int, err error) error {
	msg, e_msg := translate.TranslateWithError(c, messageID)
	if e_msg != nil {
		return c.Status(fiber.StatusBadRequest).JSON(
			response.NewResponseError(e_msg.Err.Error(), constants.Translate_Failed, e_msg.Err),
		)
	}
	if err == nil {
		err = fmt.Errorf("%s", msg)
	}
	return c.Status(status).JSON(
		response.NewResponseError(msg, statusCode, err),
	)
}

func songSuccess(c fiber.Ctx, messageID string, data interface{}) error {
	msg, e_msg := translate.TranslateWithError(c, messageID)
	if e_msg != nil {
		return c.Status(fiber.StatusOK).JSON(
			response.NewResponse(messageID, constants.Login_success, data),
		)
	}
	return c.Status(fiber.StatusOK).JSON(
		response.NewResponse(msg, constants.Login_success, data),
	)
}

// Show
func (h *SongHandler) Show(c fiber.Ctx) error {
	req := &SongShowRequest{}
	if err := req.bind(c, utls.NewValidator()); err != nil {
		return songError(c, fiber.StatusBadRequest, "invalid_request", constants.StatusServerError, err)
	}

	uCtx, ok := c.Locals("UserContext").(share.UserContext)
	currentUserID := 0
	if ok {
		currentUserID = int(uCtx.UserID)
	}

	songs, svcErr := h.Service.Show(*req, currentUserID)
	if svcErr != nil {
		return songError(c, fiber.StatusInternalServerError, "get_songs_failed", constants.StatusServerError, svcErr.Err)
	}
	return songSuccess(c, "get_songs_success", songs)
}

// ShowOne
func (h *SongHandler) ShowOne(c fiber.Ctx) error {
	id, err := strconv.Atoi(c.Params("id"))
	if err != nil {
		return songError(c, fiber.StatusBadRequest, "invalid_id", constants.StatusServerError, err)
	}

	uCtx, ok := c.Locals("UserContext").(share.UserContext)
	currentUserID := 0
	if ok {
		currentUserID = int(uCtx.UserID)
	}

	s, svcErr := h.Service.ShowOne(id, currentUserID)
	if svcErr != nil {
		return songError(c, fiber.StatusNotFound, "get_song_failed", constants.StatusServerError, svcErr.Err)
	}
	return songSuccess(c, "get_song_success", s)
}

// Create (admin / uploader only)
func (h *SongHandler) Create(c fiber.Ctx) error {
	req := &CreateSongRequest{}
	if err := req.bind(c, utls.NewValidator()); err != nil {
		return songError(c, fiber.StatusBadRequest, "invalid_request", constants.StatusServerError, err)
	}

	uCtx, ok := c.Locals("UserContext").(share.UserContext)
	if !ok {
		return c.Status(fiber.StatusUnauthorized).JSON(
			response.NewResponseError("unauthorized", constants.Unauthorized, nil),
		)
	}

	s, svcErr := h.Service.Create(req, &uCtx)
	if svcErr != nil {
		return songError(c, fiber.StatusInternalServerError, "create_song_failed", constants.StatusServerError, svcErr.Err)
	}
	return songSuccess(c, "create_song_success", s)
}

// Like
func (h *SongHandler) Like(c fiber.Ctx) error {
	id, err := strconv.Atoi(c.Params("id"))
	if err != nil {
		return songError(c, fiber.StatusBadRequest, "invalid_id", constants.StatusServerError, err)
	}

	uCtx, ok := c.Locals("UserContext").(share.UserContext)
	if !ok {
		return c.Status(fiber.StatusUnauthorized).JSON(
			response.NewResponseError("unauthorized", constants.Unauthorized, nil),
		)
	}

	if svcErr := h.Service.Like(id, int(uCtx.UserID)); svcErr != nil {
		return songError(c, fiber.StatusInternalServerError, "like_failed", constants.StatusServerError, svcErr.Err)
	}
	return songSuccess(c, "like_success", nil)
}

// Unlike
func (h *SongHandler) Unlike(c fiber.Ctx) error {
	id, err := strconv.Atoi(c.Params("id"))
	if err != nil {
		return songError(c, fiber.StatusBadRequest, "invalid_id", constants.StatusServerError, err)
	}

	uCtx, ok := c.Locals("UserContext").(share.UserContext)
	if !ok {
		return c.Status(fiber.StatusUnauthorized).JSON(
			response.NewResponseError("unauthorized", constants.Unauthorized, nil),
		)
	}

	if svcErr := h.Service.Unlike(id, int(uCtx.UserID)); svcErr != nil {
		return songError(c, fiber.StatusInternalServerError, "unlike_failed", constants.StatusServerError, svcErr.Err)
	}
	return songSuccess(c, "unlike_success", nil)
}

// IncrementPlayCount
func (h *SongHandler) IncrementPlayCount(c fiber.Ctx) error {
	id, err := strconv.Atoi(c.Params("id"))
	if err != nil {
		return songError(c, fiber.StatusBadRequest, "invalid_id", constants.StatusServerError, err)
	}

	if svcErr := h.Service.IncrementPlayCount(id); svcErr != nil {
		return songError(c, fiber.StatusInternalServerError, "increment_play_count_failed", constants.StatusServerError, svcErr.Err)
	}

	// Record history បើ user login (មិន block response បើ fail)
	if uCtx, ok := c.Locals("UserContext").(share.UserContext); ok {
		_ = h.Service.RecordPlayHistory(int(uCtx.UserID), id)
	}

	return songSuccess(c, "increment_play_count_success", nil)
}

// TopSongs
func (h *SongHandler) TopSongs(c fiber.Ctx) error {
	limit := 5
	if value := c.Query("limit"); value != "" {
		if parsed, err := strconv.Atoi(value); err == nil && parsed > 0 {
			limit = parsed
		}
	}

	uCtx, ok := c.Locals("UserContext").(share.UserContext)
	currentUserID := 0
	if ok {
		currentUserID = int(uCtx.UserID)
	}

	songs, svcErr := h.Service.TopSongs(limit, currentUserID)
	if svcErr != nil {
		return songError(c, fiber.StatusInternalServerError, "get_top_songs_failed", constants.StatusServerError, svcErr.Err)
	}
	return songSuccess(c, "get_top_songs_success", songs)
}

// ContinueListening
func (h *SongHandler) ContinueListening(c fiber.Ctx) error {
	limit := 10
	if value := c.Query("limit"); value != "" {
		if parsed, err := strconv.Atoi(value); err == nil && parsed > 0 {
			limit = parsed
		}
	}

	uCtx, ok := c.Locals("UserContext").(share.UserContext)
	if !ok {
		return c.Status(fiber.StatusUnauthorized).JSON(
			response.NewResponseError("unauthorized", constants.Unauthorized, nil),
		)
	}

	songs, svcErr := h.Service.ContinueListening(int(uCtx.UserID), limit)
	if svcErr != nil {
		return songError(c, fiber.StatusInternalServerError, "get_continue_listening_failed", constants.StatusServerError, svcErr.Err)
	}
	return songSuccess(c, "get_continue_listening_success", songs)
}

// LikedSongs
func (h *SongHandler) LikedSongs(c fiber.Ctx) error {
	limit := 50
	if value := c.Query("limit"); value != "" {
		if parsed, err := strconv.Atoi(value); err == nil && parsed > 0 {
			limit = parsed
		}
	}

	uCtx, ok := c.Locals("UserContext").(share.UserContext)
	if !ok {
		return c.Status(fiber.StatusUnauthorized).JSON(
			response.NewResponseError("unauthorized", constants.Unauthorized, nil),
		)
	}

	songs, svcErr := h.Service.LikedSongs(int(uCtx.UserID), limit)
	if svcErr != nil {
		return songError(c, fiber.StatusInternalServerError, "get_liked_songs_failed", constants.StatusServerError, svcErr.Err)
	}
	return songSuccess(c, "get_liked_songs_success", songs)
}