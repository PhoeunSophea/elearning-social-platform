package notification

import (
	"strconv"

	"elearning-social-platform/api/pkg/constants"
	response "elearning-social-platform/api/pkg/http"
	"elearning-social-platform/api/pkg/share"
	"elearning-social-platform/api/pkg/translate"

	"github.com/gofiber/fiber/v3"
)

type NotificationHandler struct {
	Service NotificationService
}

func NewNotificationHandler(svc *NotificationServiceImpl) *NotificationHandler {
	return &NotificationHandler{Service: svc}
}

func notifError(c fiber.Ctx, status int, messageID string, statusCode int, err error) error {
	msg, e := translate.TranslateWithError(c, messageID)
	if e != nil {
		return c.Status(fiber.StatusBadRequest).JSON(
			response.NewResponseError(e.Err.Error(), constants.Translate_Failed, e.Err),
		)
	}
	return c.Status(status).JSON(response.NewResponseError(msg, statusCode, err))
}

func notifSuccess(c fiber.Ctx, messageID string, data interface{}) error {
	msg, e := translate.TranslateWithError(c, messageID)
	if e != nil {
		return c.Status(fiber.StatusOK).JSON(response.NewResponse(messageID, constants.Login_success, data))
	}
	return c.Status(fiber.StatusOK).JSON(response.NewResponse(msg, constants.Login_success, data))
}

// Show — GET /api/v1/web/notifications
func (h *NotificationHandler) Show(c fiber.Ctx) error {
	uCtx, ok := c.Locals("UserContext").(share.UserContext)
	if !ok {
		return c.Status(fiber.StatusUnauthorized).JSON(
			response.NewResponseError("unauthorized", constants.Unauthorized, nil),
		)
	}

	page := 1
	if v := c.Query("page"); v != "" {
		if n, err := strconv.Atoi(v); err == nil && n > 0 {
			page = n
		}
	}
	perPage := 20
	if v := c.Query("per_page"); v != "" {
		if n, err := strconv.Atoi(v); err == nil && n > 0 {
			perPage = n
		}
	}

	data, svcErr := h.Service.Show(int(uCtx.UserID), page, perPage)
	if svcErr != nil {
		return notifError(c, fiber.StatusInternalServerError, "get_notifications_failed", constants.StatusServerError, svcErr)
	}
	return notifSuccess(c, "get_notifications_success", data)
}

// MarkRead — PUT /api/v1/web/notifications/:id/read
func (h *NotificationHandler) MarkRead(c fiber.Ctx) error {
	id, err := strconv.Atoi(c.Params("id"))
	if err != nil {
		return notifError(c, fiber.StatusBadRequest, "invalid_id", constants.StatusServerError, err)
	}

	uCtx, ok := c.Locals("UserContext").(share.UserContext)
	if !ok {
		return c.Status(fiber.StatusUnauthorized).JSON(
			response.NewResponseError("unauthorized", constants.Unauthorized, nil),
		)
	}

	if svcErr := h.Service.MarkRead(id, int(uCtx.UserID)); svcErr != nil {
		return notifError(c, fiber.StatusInternalServerError, "mark_read_failed", constants.StatusServerError, svcErr)
	}
	return notifSuccess(c, "mark_read_success", nil)
}

// MarkAllRead — PUT /api/v1/web/notifications/read-all
func (h *NotificationHandler) MarkAllRead(c fiber.Ctx) error {
	uCtx, ok := c.Locals("UserContext").(share.UserContext)
	if !ok {
		return c.Status(fiber.StatusUnauthorized).JSON(
			response.NewResponseError("unauthorized", constants.Unauthorized, nil),
		)
	}

	if svcErr := h.Service.MarkAllRead(int(uCtx.UserID)); svcErr != nil {
		return notifError(c, fiber.StatusInternalServerError, "mark_all_read_failed", constants.StatusServerError, svcErr)
	}
	return notifSuccess(c, "mark_all_read_success", nil)
}

// Delete 
func (h *NotificationHandler) Delete(c fiber.Ctx) error {
	id, err := strconv.Atoi(c.Params("id"))
	if err != nil {
		return notifError(c, fiber.StatusBadRequest, "invalid_id", constants.StatusServerError, err)
	}

	uCtx, ok := c.Locals("UserContext").(share.UserContext)
	if !ok {
		return c.Status(fiber.StatusUnauthorized).JSON(
			response.NewResponseError("unauthorized", constants.Unauthorized, nil),
		)
	}

	if svcErr := h.Service.Delete(id, int(uCtx.UserID)); svcErr != nil {
		return notifError(c, fiber.StatusInternalServerError, "delete_notification_failed", constants.StatusServerError, svcErr)
	}
	return notifSuccess(c, "delete_notification_success", nil)
}