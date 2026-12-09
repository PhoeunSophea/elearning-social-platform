package story

import (
	"fmt"
	"os"
	"path/filepath"
	"strconv"

	"elearning-social-platform/api/pkg/constants"
	response "elearning-social-platform/api/pkg/http"
	"elearning-social-platform/api/pkg/share"
	"elearning-social-platform/api/pkg/translate"

	"github.com/gofiber/fiber/v3"
	"github.com/google/uuid"
)

const storyUploadDir = "uploads/stories"
const storyURLPrefix = "/uploads/stories"

type StoryHandler struct {
	Service StoryService
}

func NewStoryHandler(svc *StoryServiceImpl) *StoryHandler {
	return &StoryHandler{Service: svc}
}

func storyError(c fiber.Ctx, status int, messageID string, statusCode int, err error) error {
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

func storySuccess(c fiber.Ctx, messageID string, data interface{}) error {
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

// Create — POST /api/v1/mobile/stories
func (h *StoryHandler) Create(c fiber.Ctx) error {
	uCtx, ok := c.Locals("UserContext").(share.UserContext)
	if !ok {
		return c.Status(fiber.StatusUnauthorized).JSON(
			response.NewResponseError("unauthorized", constants.Unauthorized, nil),
		)
	}

	if !c.IsMultipart() {
		return storyError(c, fiber.StatusBadRequest, "invalid_request", constants.StatusServerError, fmt.Errorf("expected multipart form"))
	}

	form, err := c.MultipartForm()
	if err != nil {
		return storyError(c, fiber.StatusBadRequest, "invalid_request", constants.StatusServerError, err)
	}

	files := form.File["image"]
	if len(files) == 0 {
		return storyError(c, fiber.StatusBadRequest, "invalid_request", constants.StatusServerError, fmt.Errorf("no image provided"))
	}
	file := files[0]

	ext, ok := storyImageExtension(file.Header.Get("Content-Type"), file.Filename)
	if !ok {
		return storyError(c, fiber.StatusBadRequest, "invalid_request", constants.StatusServerError, fmt.Errorf("invalid file type"))
	}

	//  កំណត់ mediaType ដោយផ្អែកលើ extension
	mediaType := "image"
	if isVideoExt(ext) {
		mediaType = "video"
	}

	if err := os.MkdirAll(storyUploadDir, 0755); err != nil {
		return storyError(c, fiber.StatusInternalServerError, "create_story_failed", constants.StatusServerError, err)
	}

	name := uuid.NewString() + ext
	diskPath := filepath.Join(storyUploadDir, name)
	if err := c.SaveFile(file, diskPath); err != nil {
		return storyError(c, fiber.StatusInternalServerError, "create_story_failed", constants.StatusServerError, err)
	}

	imageURL := storyURLPrefix + "/" + name

	story, svcErr := h.Service.Create(int(uCtx.UserID), imageURL, mediaType)   // ➕ pass mediaType
	if svcErr != nil {
		_ = os.Remove(diskPath)
		return storyError(c, fiber.StatusInternalServerError, "create_story_failed", constants.StatusServerError, svcErr)
	}
	return storySuccess(c, "create_story_success", story)
}

// ShowActive 
func (h *StoryHandler) ShowActive(c fiber.Ctx) error {
	uCtx, ok := c.Locals("UserContext").(share.UserContext)
	currentUserID := 0
	if ok {
		currentUserID = int(uCtx.UserID)
	}

	groups, svcErr := h.Service.ShowActive(currentUserID)
	if svcErr != nil {
		return storyError(c, fiber.StatusInternalServerError, "get_stories_failed", constants.StatusServerError, svcErr)
	}
	return storySuccess(c, "get_stories_success", groups)
}

// Delete 
func (h *StoryHandler) Delete(c fiber.Ctx) error {
	id, err := strconv.Atoi(c.Params("id"))
	if err != nil {
		return storyError(c, fiber.StatusBadRequest, "invalid_id", constants.StatusServerError, err)
	}

	uCtx, ok := c.Locals("UserContext").(share.UserContext)
	if !ok {
		return c.Status(fiber.StatusUnauthorized).JSON(
			response.NewResponseError("unauthorized", constants.Unauthorized, nil),
		)
	}

	if svcErr := h.Service.Delete(id, int(uCtx.UserID)); svcErr != nil {
		return storyError(c, fiber.StatusInternalServerError, "delete_story_failed", constants.StatusServerError, svcErr)
	}
	return storySuccess(c, "delete_story_success", nil)
}

// ToggleLike — POST /api/v1/mobile/stories/:id/like
func (h *StoryHandler) ToggleLike(c fiber.Ctx) error {
	id, err := strconv.Atoi(c.Params("id"))
	if err != nil {
		return storyError(c, fiber.StatusBadRequest, "invalid_id", constants.StatusServerError, err)
	}

	uCtx, ok := c.Locals("UserContext").(share.UserContext)
	if !ok {
		return c.Status(fiber.StatusUnauthorized).JSON(
			response.NewResponseError("unauthorized", constants.Unauthorized, nil),
		)
	}

	liked, svcErr := h.Service.ToggleLike(id, int(uCtx.UserID))
	if svcErr != nil {
		return storyError(c, fiber.StatusInternalServerError, "toggle_like_failed", constants.StatusServerError, svcErr)
	}
	return storySuccess(c, "toggle_like_success", fiber.Map{"liked": liked})
}

// ToggleSave — POST /api/v1/mobile/stories/:id/save
func (h *StoryHandler) ToggleSave(c fiber.Ctx) error {
	id, err := strconv.Atoi(c.Params("id"))
	if err != nil {
		return storyError(c, fiber.StatusBadRequest, "invalid_id", constants.StatusServerError, err)
	}

	uCtx, ok := c.Locals("UserContext").(share.UserContext)
	if !ok {
		return c.Status(fiber.StatusUnauthorized).JSON(
			response.NewResponseError("unauthorized", constants.Unauthorized, nil),
		)
	}

	saved, svcErr := h.Service.ToggleSave(id, int(uCtx.UserID))
	if svcErr != nil {
		return storyError(c, fiber.StatusInternalServerError, "toggle_save_failed", constants.StatusServerError, svcErr)
	}
	return storySuccess(c, "toggle_save_success", fiber.Map{"saved": saved})
}