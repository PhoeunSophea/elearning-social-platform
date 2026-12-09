package article

import (
	"fmt"
	"mime/multipart"
	"os"
	"path/filepath"
	"strconv"
	"strings"

	"elearning-social-platform/api/pkg/constants"
	response "elearning-social-platform/api/pkg/http"
	"elearning-social-platform/api/pkg/share"
	"elearning-social-platform/api/pkg/translate"
	"elearning-social-platform/api/pkg/utls"

	"github.com/gofiber/fiber/v3"
	"github.com/google/uuid"
)

type ArticleHandler struct {
	Service ArticleService
}

func NewArticleHandler(svc *ArticleServiceImpl) *ArticleHandler {
	return &ArticleHandler{Service: svc}
}

func articleError(c fiber.Ctx, status int, messageID string, statusCode int, err error) error {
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

func articleSuccess(c fiber.Ctx, messageID string, data interface{}) error {
	msg, e_msg := translate.TranslateWithError(c, messageID)
	if e_msg != nil {
		return c.Status(fiber.StatusBadRequest).JSON(
			response.NewResponseError(e_msg.Err.Error(), constants.Translate_Failed, e_msg.Err),
		)
	}
	return c.Status(fiber.StatusOK).JSON(
		response.NewResponse(msg, constants.Login_success, data),
	)
}

func parseTags(raw string) []string {
	if strings.TrimSpace(raw) == "" {
		return []string{}
	}
	parts := strings.Split(raw, ",")
	tags := make([]string, 0, len(parts))
	for _, p := range parts {
		t := strings.TrimSpace(p)
		if t != "" {
			tags = append(tags, t)
		}
	}
	return tags
}

//list
func (h *ArticleHandler) List(c fiber.Ctx) error {
	req := ArticleListRequest{}
	if err := req.bind(c); err != nil {
		return articleError(c, fiber.StatusBadRequest, "invalid_request", constants.StatusServerError, err)
	}

	currentUserId := 0
	if uCtx, ok := c.Locals("UserContext").(share.UserContext); ok {
		currentUserId = int(uCtx.UserID)
	}

	result, svcErr := h.Service.List(req, currentUserId)
	if svcErr != nil {
		return articleError(c, fiber.StatusInternalServerError, "get_articles_failed", constants.StatusServerError, svcErr.Err)
	}
	return articleSuccess(c, "get_articles_success", result)
}

//getone
func (h *ArticleHandler) GetOne(c fiber.Ctx) error {
	id, err := strconv.Atoi(c.Params("id"))
	if err != nil {
		return articleError(c, fiber.StatusBadRequest, "invalid_id", constants.StatusServerError, err)
	}

	article, svcErr := h.Service.GetOne(id)
	if svcErr != nil {
		return articleError(c, fiber.StatusNotFound, "get_article_failed", constants.StatusServerError, svcErr.Err)
	}
	return articleSuccess(c, "get_article_success", article)
}

const articleCoverUploadDir = "uploads/articles"
const articleCoverURLPrefix = "/uploads/articles"

func articleImageExtension(contentType string, filename string) (string, bool) {
	switch strings.ToLower(contentType) {
	case "image/jpeg", "image/jpg":
		return ".jpg", true
	case "image/png":
		return ".png", true
	case "image/webp":
		return ".webp", true
	}
	switch strings.ToLower(filepath.Ext(filename)) {
	case ".jpg", ".jpeg":
		return ".jpg", true
	case ".png":
		return ".png", true
	case ".webp":
		return ".webp", true
	default:
		return "", false
	}
}

func (h *ArticleHandler) saveCoverFromForm(form *multipart.Form, c fiber.Ctx) (string, string, error) {
	files := form.File["cover_image"]
	if len(files) == 0 {
		return "", "", nil
	}
	file := files[0]

	ext, ok := articleImageExtension(file.Header.Get("Content-Type"), file.Filename)
	if !ok {
		return "", "", fmt.Errorf("invalid image type: %s", file.Filename)
	}

	if err := os.MkdirAll(articleCoverUploadDir, 0755); err != nil {
		return "", "", err
	}

	name := uuid.NewString() + ext
	diskPath := filepath.Join(articleCoverUploadDir, name)
	if err := c.SaveFile(file, diskPath); err != nil {
		return "", "", err
	}

	return articleCoverURLPrefix + "/" + name, diskPath, nil
}

//create
func (h *ArticleHandler) Create(c fiber.Ctx) error {
	uCtx, ok := c.Locals("UserContext").(share.UserContext)
	if !ok {
		return c.Status(fiber.StatusUnauthorized).JSON(
			response.NewResponseError("unauthorized", constants.Unauthorized, nil),
		)
	}

	req := CreateArticleRequest{}
	var savedPath string

	if c.IsMultipart() {
		form, err := c.MultipartForm()
		if err != nil {
			return articleError(c, fiber.StatusBadRequest, "invalid_request", constants.StatusServerError, err)
		}
		if vals, ok := form.Value["title"]; ok && len(vals) > 0 {
			req.Title = vals[0]
		}
		if vals, ok := form.Value["description"]; ok && len(vals) > 0 {
			req.Description = vals[0]
		}
		if vals, ok := form.Value["content"]; ok && len(vals) > 0 {
			req.Content = vals[0]
		}
		if vals, ok := form.Value["category_id"]; ok && len(vals) > 0 {
			catID, err := strconv.Atoi(vals[0])
			if err == nil {
				req.CategoryId = catID
			}
		}
		if vals, ok := form.Value["tags"]; ok && len(vals) > 0 {
			req.Tags = vals[0]
		}

		coverURL, diskPath, err := h.saveCoverFromForm(form, c)
		if err != nil {
			return articleError(c, fiber.StatusBadRequest, "invalid_request", constants.StatusServerError, err)
		}
		req.CoverImage = coverURL
		savedPath = diskPath
	} else {
		v := utls.NewValidator()
		if err := req.bind(c, v); err != nil {
			return articleError(c, fiber.StatusBadRequest, "invalid_request", constants.StatusServerError, err)
		}
	}

	if req.Title == "" || req.Content == "" {
		return articleError(c, fiber.StatusBadRequest, "invalid_request", constants.StatusServerError, fmt.Errorf("title and content are required"))
	}

	tags := parseTags(req.Tags)

	newID, svcErr := h.Service.Create(req, int(uCtx.UserID), tags)
	if svcErr != nil {
		if savedPath != "" {
			_ = os.Remove(savedPath)
		}
		return articleError(c, fiber.StatusInternalServerError, "create_article_failed", constants.StatusServerError, svcErr.Err)
	}

	article, svcErr := h.Service.GetOne(newID)
	if svcErr != nil {
		return articleError(c, fiber.StatusNotFound, "get_article_failed", constants.StatusServerError, svcErr.Err)
	}
	return articleSuccess(c, "create_article_success", article)
}

//update
func (h *ArticleHandler) Update(c fiber.Ctx) error {
	id, err := strconv.Atoi(c.Params("id"))
	if err != nil {
		return articleError(c, fiber.StatusBadRequest, "invalid_id", constants.StatusServerError, err)
	}

	uCtx, ok := c.Locals("UserContext").(share.UserContext)
	if !ok {
		return c.Status(fiber.StatusUnauthorized).JSON(
			response.NewResponseError("unauthorized", constants.Unauthorized, nil),
		)
	}

	authorId, svcErr := h.Service.GetAuthorId(id)
	if svcErr != nil {
		return articleError(c, fiber.StatusNotFound, "article_not_found", constants.StatusServerError, svcErr.Err)
	}
	if authorId != int(uCtx.UserID) {
		return c.Status(fiber.StatusForbidden).JSON(
			response.NewResponseError("forbidden", constants.Unauthorized, nil),
		)
	}

	req := UpdateArticleRequest{}
	var savedPath string

	if c.IsMultipart() {
		form, err := c.MultipartForm()
		if err != nil {
			return articleError(c, fiber.StatusBadRequest, "invalid_request", constants.StatusServerError, err)
		}
		if vals, ok := form.Value["title"]; ok && len(vals) > 0 {
			req.Title = vals[0]
		}
		if vals, ok := form.Value["description"]; ok && len(vals) > 0 {
			req.Description = vals[0]
		}
		if vals, ok := form.Value["content"]; ok && len(vals) > 0 {
			req.Content = vals[0]
		}
		if vals, ok := form.Value["category_id"]; ok && len(vals) > 0 {
			catID, err := strconv.Atoi(vals[0])
			if err == nil {
				req.CategoryId = catID
			}
		}
		if vals, ok := form.Value["tags"]; ok && len(vals) > 0 {
			req.Tags = vals[0]
		}

		coverURL, diskPath, err := h.saveCoverFromForm(form, c)
		if err != nil {
			return articleError(c, fiber.StatusBadRequest, "invalid_request", constants.StatusServerError, err)
		}
		if coverURL != "" {
			req.CoverImage = coverURL
			savedPath = diskPath
		}
	} else {
		v := utls.NewValidator()
		if err := req.bind(c, v); err != nil {
			return articleError(c, fiber.StatusBadRequest, "invalid_request", constants.StatusServerError, err)
		}
	}

	var tags []string
	if req.Tags != "" {
		tags = parseTags(req.Tags)
	}

	if svcErr := h.Service.Update(id, req, tags); svcErr != nil {
		if savedPath != "" {
			_ = os.Remove(savedPath)
		}
		return articleError(c, fiber.StatusInternalServerError, "update_article_failed", constants.StatusServerError, svcErr.Err)
	}

	article, svcErr := h.Service.GetOne(id)
	if svcErr != nil {
		return articleError(c, fiber.StatusNotFound, "get_article_failed", constants.StatusServerError, svcErr.Err)
	}
	return articleSuccess(c, "update_article_success", article)
}

//delete
func (h *ArticleHandler) Delete(c fiber.Ctx) error {
	id, err := strconv.Atoi(c.Params("id"))
	if err != nil {
		return articleError(c, fiber.StatusBadRequest, "invalid_id", constants.StatusServerError, err)
	}

	uCtx, ok := c.Locals("UserContext").(share.UserContext)
	if !ok {
		return c.Status(fiber.StatusUnauthorized).JSON(
			response.NewResponseError("unauthorized", constants.Unauthorized, nil),
		)
	}

	authorId, svcErr := h.Service.GetAuthorId(id)
	if svcErr != nil {
		return articleError(c, fiber.StatusNotFound, "article_not_found", constants.StatusServerError, svcErr.Err)
	}
	if authorId != int(uCtx.UserID) {
		return c.Status(fiber.StatusForbidden).JSON(
			response.NewResponseError("forbidden", constants.Unauthorized, nil),
		)
	}

	if svcErr := h.Service.Delete(id); svcErr != nil {
		return articleError(c, fiber.StatusInternalServerError, "delete_article_failed", constants.StatusServerError, svcErr.Err)
	}
	return articleSuccess(c, "delete_article_success", nil)
}

//increment view
func (h *ArticleHandler) IncrementView(c fiber.Ctx) error {
	id, err := strconv.Atoi(c.Params("id"))
	if err != nil {
		return articleError(c, fiber.StatusBadRequest, "invalid_id", constants.StatusServerError, err)
	}

	if svcErr := h.Service.IncrementView(id); svcErr != nil {
		return articleError(c, fiber.StatusInternalServerError, "increment_view_failed", constants.StatusServerError, svcErr.Err)
	}
	return articleSuccess(c, "increment_view_success", nil)
}

//togglesave
func (h *ArticleHandler) ToggleSave(c fiber.Ctx) error {
	id, err := strconv.Atoi(c.Params("id"))
	if err != nil {
		return articleError(c, fiber.StatusBadRequest, "invalid_id", constants.StatusServerError, err)
	}

	uCtx, ok := c.Locals("UserContext").(share.UserContext)
	if !ok {
		return c.Status(fiber.StatusUnauthorized).JSON(
			response.NewResponseError("unauthorized", constants.Unauthorized, nil),
		)
	}

	saved, svcErr := h.Service.ToggleSave(int(uCtx.UserID), id)
	if svcErr != nil {
		return articleError(c, fiber.StatusInternalServerError, "toggle_save_failed", constants.StatusServerError, svcErr.Err)
	}
	return articleSuccess(c, "toggle_save_success", fiber.Map{"is_saved": saved})
}

//getcategories
func (h *ArticleHandler) GetCategories(c fiber.Ctx) error {
	categories, svcErr := h.Service.GetCategories()
	if svcErr != nil {
		return articleError(c, fiber.StatusInternalServerError, "get_categories_failed", constants.StatusServerError, svcErr.Err)
	}
	return articleSuccess(c, "get_categories_success", categories)
}