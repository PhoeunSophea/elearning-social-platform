package story

import (
	"fmt"
	"os"
	"path/filepath"
	"strconv"

	"elearning-social-platform/api/pkg/constants"
	response "elearning-social-platform/api/pkg/http"
	error_responses "elearning-social-platform/api/pkg/responses"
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
	if file.Size == 0 || file.Size > 15*1024*1024 {
		return storyError(c, fiber.StatusBadRequest, "invalid_request", constants.StatusServerError, fmt.Errorf("image must be between 1 byte and 15 MB"))
	}

	ext, ok := storyImageExtension(file.Header.Get("Content-Type"), file.Filename)
	if !ok {
		return storyError(c, fiber.StatusBadRequest, "invalid_request", constants.StatusServerError, fmt.Errorf("invalid image type"))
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

	story, svcErr := h.Service.Create(int(uCtx.UserID), imageURL)
	if svcErr != nil {
		_ = os.Remove(diskPath)
		return storyError(c, fiber.StatusInternalServerError, "create_story_failed", constants.StatusServerError, svcErr)
	}
	msg, translateErr := translate.TranslateWithError(c, "create_story_success")
	if translateErr != nil {
		msg = "Story created"
	}
	return c.Status(fiber.StatusCreated).JSON(response.NewResponse(msg, constants.Login_success, story))
}

// ShowActive — GET /api/v1/mobile/stories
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

// Delete — DELETE /api/v1/mobile/stories/:id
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

func (h *StoryHandler) ToggleLike(c fiber.Ctx) error {
	return h.toggleReaction(c, "like")
}

func (h *StoryHandler) ToggleSave(c fiber.Ctx) error {
	return h.toggleReaction(c, "save")
}

func (h *StoryHandler) toggleReaction(c fiber.Ctx, reactionType string) error {
	id, err := strconv.Atoi(c.Params("id"))
	if err != nil {
		return storyError(c, fiber.StatusBadRequest, "invalid_id", constants.StatusServerError, err)
	}
	uCtx, ok := c.Locals("UserContext").(share.UserContext)
	if !ok {
		return c.Status(fiber.StatusUnauthorized).JSON(response.NewResponseError("unauthorized", constants.Unauthorized, nil))
	}
	var active bool
	var svcErr *error_responses.ErrorResponse
	if reactionType == "like" {
		active, svcErr = h.Service.ToggleLike(id, int(uCtx.UserID))
	} else {
		active, svcErr = h.Service.ToggleSave(id, int(uCtx.UserID))
	}
	if svcErr != nil {
		return storyError(c, fiber.StatusInternalServerError, "database_error", constants.StatusServerError, svcErr)
	}
	key := "liked"
	if reactionType == "save" {
		key = "saved"
	}
	return storySuccess(c, "success", fiber.Map{key: active})
}
