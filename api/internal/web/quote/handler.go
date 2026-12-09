package quote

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

type QuoteHandler struct {
	Service QuoteService
}

func NewQuoteHandler(svc *QuoteServiceImpl) *QuoteHandler {
	return &QuoteHandler{Service: svc}
}

func quoteError(c fiber.Ctx, status int, messageID string, statusCode int, err error) error {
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
func quoteSuccess(c fiber.Ctx, messageID string, data interface{}) error {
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
func (h *QuoteHandler) Show(c fiber.Ctx) error {
	req := &QuoteShowRequest{}
	if err := req.bind(c, utls.NewValidator()); err != nil {
		return quoteError(c, fiber.StatusBadRequest, "invalid_request", constants.StatusServerError, err)
	}

	uCtx, ok := c.Locals("UserContext").(share.UserContext)
	currentUserID := 0
	if ok {
		currentUserID = int(uCtx.UserID)
	}

	quotes, svcErr := h.Service.Show(*req, currentUserID)
	if svcErr != nil {
		return quoteError(c, fiber.StatusInternalServerError, "get_quotes_failed", constants.StatusServerError, svcErr.Err)
	}
	return quoteSuccess(c, "get_quotes_success", quotes)
}

// ShowOne 
func (h *QuoteHandler) ShowOne(c fiber.Ctx) error {
	id, err := strconv.Atoi(c.Params("id"))
	if err != nil {
		return quoteError(c, fiber.StatusBadRequest, "invalid_id", constants.StatusServerError, err)
	}

	uCtx, ok := c.Locals("UserContext").(share.UserContext)
	currentUserID := 0
	if ok {
		currentUserID = int(uCtx.UserID)
	}

	q, svcErr := h.Service.ShowOne(id, currentUserID)
	if svcErr != nil {
		return quoteError(c, fiber.StatusNotFound, "get_quote_failed", constants.StatusServerError, svcErr.Err)
	}
	return quoteSuccess(c, "get_quote_success", q)
}

// Create 
func (h *QuoteHandler) Create(c fiber.Ctx) error {
	req := &CreateQuoteRequest{}
	if err := req.bind(c, utls.NewValidator()); err != nil {
		return quoteError(c, fiber.StatusBadRequest, "invalid_request", constants.StatusServerError, err)
	}

	uCtx, ok := c.Locals("UserContext").(share.UserContext)
	if !ok {
		return c.Status(fiber.StatusUnauthorized).JSON(
			response.NewResponseError("unauthorized", constants.Unauthorized, nil),
		)
	}

	q, svcErr := h.Service.Create(req, &uCtx)
	if svcErr != nil {
		return quoteError(c, fiber.StatusInternalServerError, "create_quote_failed", constants.StatusServerError, svcErr.Err)
	}
	return quoteSuccess(c, "create_quote_success", q)
}

// React 
func (h *QuoteHandler) React(c fiber.Ctx) error {
	id, err := strconv.Atoi(c.Params("id"))
	if err != nil {
		return quoteError(c, fiber.StatusBadRequest, "invalid_id", constants.StatusServerError, err)
	}

	req := &ReactQuoteRequest{}
	if err := req.bind(c, utls.NewValidator()); err != nil {
		return quoteError(c, fiber.StatusBadRequest, "invalid_request", constants.StatusServerError, err)
	}

	uCtx, ok := c.Locals("UserContext").(share.UserContext)
	if !ok {
		return c.Status(fiber.StatusUnauthorized).JSON(
			response.NewResponseError("unauthorized", constants.Unauthorized, nil),
		)
	}

	if svcErr := h.Service.React(id, int(uCtx.UserID), req.ReactionType); svcErr != nil {
		return quoteError(c, fiber.StatusInternalServerError, "react_failed", constants.StatusServerError, svcErr.Err)
	}
	return quoteSuccess(c, "react_success", nil)
}

// Unreact 
func (h *QuoteHandler) Unreact(c fiber.Ctx) error {
	id, err := strconv.Atoi(c.Params("id"))
	if err != nil {
		return quoteError(c, fiber.StatusBadRequest, "invalid_id", constants.StatusServerError, err)
	}

	uCtx, ok := c.Locals("UserContext").(share.UserContext)
	if !ok {
		return c.Status(fiber.StatusUnauthorized).JSON(
			response.NewResponseError("unauthorized", constants.Unauthorized, nil),
		)
	}

	if svcErr := h.Service.Unreact(id, int(uCtx.UserID)); svcErr != nil {
		return quoteError(c, fiber.StatusInternalServerError, "unreact_failed", constants.StatusServerError, svcErr.Err)
	}
	return quoteSuccess(c, "unreact_success", nil)
}

// IncrementView 
func (h *QuoteHandler) IncrementView(c fiber.Ctx) error {
	id, err := strconv.Atoi(c.Params("id"))
	if err != nil {
		return quoteError(c, fiber.StatusBadRequest, "invalid_id", constants.StatusServerError, err)
	}

	if svcErr := h.Service.IncrementView(id); svcErr != nil {
		return quoteError(c, fiber.StatusInternalServerError, "increment_view_failed", constants.StatusServerError, svcErr.Err)
	}
	return quoteSuccess(c, "increment_view_success", nil)
}

// DeleteQuote 
func (h *QuoteHandler) DeleteQuote(c fiber.Ctx) error {
	id, err := strconv.Atoi(c.Params("id"))
	if err != nil {
		return quoteError(c, fiber.StatusBadRequest, "invalid_id", constants.StatusServerError, err)
	}

	uCtx, ok := c.Locals("UserContext").(share.UserContext)
	if !ok {
		return c.Status(fiber.StatusUnauthorized).JSON(
			response.NewResponseError("unauthorized", constants.Unauthorized, nil),
		)
	}

	if svcErr := h.Service.DeleteQuote(id, int(uCtx.UserID)); svcErr != nil {
		return quoteError(c, fiber.StatusInternalServerError, "delete_quote_failed", constants.StatusServerError, svcErr.Err)
	}
	return quoteSuccess(c, "delete_quote_success", nil)
}

// TopQuotes
func (h *QuoteHandler) TopQuotes(c fiber.Ctx) error {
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

	quotes, svcErr := h.Service.TopQuotes(limit, currentUserID)
	if svcErr != nil {
		return quoteError(c, fiber.StatusInternalServerError, "get_top_quotes_failed", constants.StatusServerError, svcErr.Err)
	}
	return quoteSuccess(c, "get_top_quotes_success", quotes)
}