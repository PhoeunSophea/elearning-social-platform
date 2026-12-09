package post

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

const postImageUploadDir = "uploads/posts"
const postImageURLPrefix = "/uploads/posts"

type PostHandler struct {
	Service PostService
}

func NewPostHandler(svc *PostServiceImpl) *PostHandler {
	return &PostHandler{Service: svc}
}

func postError(c fiber.Ctx, status int, messageID string, statusCode int, err error) error {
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

func postSuccess(c fiber.Ctx, messageID string, data interface{}) error {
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

func postImageExtension(contentType string, filename string) (string, bool) {
	switch strings.ToLower(contentType) {
	case "image/jpeg", "image/jpg":
		return ".jpg", true
	case "image/png":
		return ".png", true
	case "image/webp":
		return ".webp", true
	case "image/gif":
		return ".gif", true
	}

	switch strings.ToLower(filepath.Ext(filename)) {
	case ".jpg", ".jpeg":
		return ".jpg", true
	case ".png":
		return ".png", true
	case ".webp":
		return ".webp", true
	case ".gif":
		return ".gif", true
	default:
		return "", false
	}
}

func (h *PostHandler) saveUploadedImagesFromForm(form *multipart.Form, c fiber.Ctx) ([]string, []string, error) {
	files := form.File["images"]
	files = append(files, form.File["images[]"]...)
	files = append(files, form.File["image"]...)
	if len(files) == 0 {
		return nil, nil, nil
	}

	if err := os.MkdirAll(postImageUploadDir, 0755); err != nil {
		return nil, nil, err
	}

	imageURLs := make([]string, 0, len(files))
	savedPaths := make([]string, 0, len(files))
	for _, file := range files {
		ext, ok := postImageExtension(file.Header.Get("Content-Type"), file.Filename)
		if !ok {
			return nil, savedPaths, fmt.Errorf("invalid image type: %s", file.Filename)
		}

		name := uuid.NewString() + ext
		diskPath := filepath.Join(postImageUploadDir, name)
		if err := c.SaveFile(file, diskPath); err != nil {
			return nil, savedPaths, err
		}

		savedPaths = append(savedPaths, diskPath)
		imageURLs = append(imageURLs, postImageURLPrefix+"/"+name)
	}

	return imageURLs, savedPaths, nil
}

//post viedo
func postVideoExtension(contentType string, filename string) (string, bool) {
	switch strings.ToLower(contentType) {
	case "video/mp4":
		return ".mp4", true
	case "video/webm":
		return ".webm", true
	case "video/quicktime":
		return ".mov", true
	}
	switch strings.ToLower(filepath.Ext(filename)) {
	case ".mp4":
		return ".mp4", true
	case ".webm":
		return ".webm", true
	case ".mov":
		return ".mov", true
	default:
		return "", false
	}
}

func (h *PostHandler) saveUploadedVideoFromForm(form *multipart.Form, c fiber.Ctx) (string, string, error) {
	files := form.File["video"]
	if len(files) == 0 {
		return "", "", nil
	}
	file := files[0] // ➕ យកតែ file ទីមួយ (video ១ក្នុង post ១)

	if err := os.MkdirAll(postImageUploadDir, 0755); err != nil {
		return "", "", err
	}

	ext, ok := postVideoExtension(file.Header.Get("Content-Type"), file.Filename)
	if !ok {
		return "", "", fmt.Errorf("invalid video type: %s", file.Filename)
	}

	name := uuid.NewString() + ext
	diskPath := filepath.Join(postImageUploadDir, name)
	if err := c.SaveFile(file, diskPath); err != nil {
		return "", "", err
	}

	return postImageURLPrefix + "/" + name, diskPath, nil
}


// Show — GET /api/v1/mobile/posts (feed)
func (h *PostHandler) Show(c fiber.Ctx) error {
	req := &PostShowRequest{}
	if err := req.bind(c, utls.NewValidator()); err != nil {
		return postError(c, fiber.StatusBadRequest, "invalid_request", constants.StatusServerError, err)
	}

	uCtx, ok := c.Locals("UserContext").(share.UserContext)
	currentUserID := 0
	if ok {
		currentUserID = int(uCtx.UserID)
	}

	posts, err := h.Service.Show(*req, currentUserID)
	if err != nil {
		fmt.Printf("Service Error: %v\n", err)

		return postError(c, fiber.StatusInternalServerError, "get_posts_failed", constants.StatusServerError, err)
	}
	return postSuccess(c, "get_posts_success", posts)
}

// ShowMyPosts 
func (h *PostHandler) ShowMyPosts(c fiber.Ctx) error {
	req := &PostShowRequest{}
	if err := req.bind(c, utls.NewValidator()); err != nil {
		return postError(c, fiber.StatusBadRequest, "invalid_request", constants.StatusServerError, err)
	}

	uCtx, ok := c.Locals("UserContext").(share.UserContext)
	if !ok {
		return c.Status(fiber.StatusUnauthorized).JSON(
			response.NewResponseError("unauthorized", constants.Unauthorized, nil),
		)
	}

	posts, err := h.Service.ShowByUser(*req, int(uCtx.UserID), int(uCtx.UserID))
	if err != nil {
		return postError(c, fiber.StatusInternalServerError, "get_posts_failed", constants.StatusServerError, err)
	}
	return postSuccess(c, "get_posts_success", posts)
}

// ShowUserPosts 
func (h *PostHandler) ShowUserPosts(c fiber.Ctx) error {
	targetUserID, err := strconv.Atoi(c.Params("userId"))
	if err != nil {
		return postError(c, fiber.StatusBadRequest, "invalid_id", constants.StatusServerError, err)
	}

	req := &PostShowRequest{}
	if err := req.bind(c, utls.NewValidator()); err != nil {
		return postError(c, fiber.StatusBadRequest, "invalid_request", constants.StatusServerError, err)
	}

	uCtx, ok := c.Locals("UserContext").(share.UserContext)
	if !ok {
		return c.Status(fiber.StatusUnauthorized).JSON(
			response.NewResponseError("unauthorized", constants.Unauthorized, nil),
		)
	}

	posts, svcErr := h.Service.ShowByUser(*req, targetUserID, int(uCtx.UserID))
	if svcErr != nil {
		return postError(c, fiber.StatusInternalServerError, "get_posts_failed", constants.StatusServerError, svcErr)
	}
	return postSuccess(c, "get_posts_success", posts)
}

// ShowOne 
func (h *PostHandler) ShowOne(c fiber.Ctx) error {
	id, err := strconv.Atoi(c.Params("id"))
	if err != nil {
		return postError(c, fiber.StatusBadRequest, "invalid_id", constants.StatusServerError, err)
	}

	uCtx, ok := c.Locals("UserContext").(share.UserContext)
	currentUserID := 0
	if ok {
		currentUserID = int(uCtx.UserID)
	}

	p, svcErr := h.Service.ShowOne(id, currentUserID)
	if svcErr != nil {
		return postError(c, fiber.StatusNotFound, "get_post_failed", constants.StatusServerError, svcErr)
	}
	return postSuccess(c, "get_post_success", p)
}

// Create — POST /api/v1/mobile/posts
func (h *PostHandler) Create(c fiber.Ctx) error {
	req := &CreatePostRequest{}
	var savedPaths []string

	if c.IsMultipart() {
		form, err := c.MultipartForm()
		if err != nil {
			fmt.Printf("Multipart parse error: %v\n", err)
			return postError(c, fiber.StatusBadRequest, "invalid_request", constants.StatusServerError, err)
		}

		if vals, ok := form.Value["content"]; ok && len(vals) > 0 {
			req.Content = vals[0]
		}

		if vals, ok := form.Value["sticker_ids"]; ok {
			req.StickerIds = append(req.StickerIds, vals...)
		}
		if vals, ok := form.Value["sticker_ids[]"]; ok {
			req.StickerIds = append(req.StickerIds, vals...)
		}

		videoURL, videoPath, err := h.saveUploadedVideoFromForm(form, c)
		if err != nil {
			return postError(c, fiber.StatusBadRequest, "invalid_request", constants.StatusServerError, err)
		}
		
		req.VideoUrl = videoURL
		if videoPath != "" {
			savedPaths = append(savedPaths, videoPath)
		}

		imageURLs, imgSavedPaths, err := h.saveUploadedImagesFromForm(form, c)
		if err != nil {
			for _, path := range imgSavedPaths {
				_ = os.Remove(path)
			}
			for _, path := range savedPaths {
				_ = os.Remove(path)
			}
			return postError(c, fiber.StatusBadRequest, "invalid_request", constants.StatusServerError, err)
		}
		req.ImageUrls = imageURLs
		savedPaths = append(savedPaths, imgSavedPaths...)
		

		if err := utls.NewValidator().Validate(req); err != nil {
			for _, path := range savedPaths {
				_ = os.Remove(path)
			}
			return postError(c, fiber.StatusBadRequest, "invalid_request", constants.StatusServerError, err)
		}
	} else {
		if err := req.bind(c, utls.NewValidator()); err != nil {
			return postError(c, fiber.StatusBadRequest, "invalid_request", constants.StatusServerError, err)
		}
	}

	uCtx, ok := c.Locals("UserContext").(share.UserContext)
	if !ok {
		for _, path := range savedPaths {
			_ = os.Remove(path)
		}
		return c.Status(fiber.StatusUnauthorized).JSON(
			response.NewResponseError("unauthorized", constants.Unauthorized, nil),
		)
	}

	p, err := h.Service.Create(req, &uCtx)
	if err != nil {
		for _, path := range savedPaths {
			_ = os.Remove(path)
		}
		return postError(c, fiber.StatusInternalServerError, "create_post_failed", constants.StatusServerError, err)
	}
	return postSuccess(c, "create_post_success", p)
}

// React — POST /api/v1/mobile/posts/:id/react
func (h *PostHandler) React(c fiber.Ctx) error {
	id, err := strconv.Atoi(c.Params("id"))
	if err != nil {
		return postError(c, fiber.StatusBadRequest, "invalid_id", constants.StatusServerError, err)
	}

	req := &ReactRequest{}
	if err := req.bind(c, utls.NewValidator()); err != nil {
		return postError(c, fiber.StatusBadRequest, "invalid_request", constants.StatusServerError, err)
	}

	uCtx, ok := c.Locals("UserContext").(share.UserContext)
	if !ok {
		return c.Status(fiber.StatusUnauthorized).JSON(
			response.NewResponseError("unauthorized", constants.Unauthorized, nil),
		)
	}

	if svcErr := h.Service.React(id, int(uCtx.UserID), req.ReactionType); svcErr != nil {
		return postError(c, fiber.StatusInternalServerError, "react_failed", constants.StatusServerError, svcErr)
	}
	return postSuccess(c, "react_success", nil)
}

// Unreact — DELETE /api/v1/mobile/posts/:id/react
func (h *PostHandler) Unreact(c fiber.Ctx) error {
	id, err := strconv.Atoi(c.Params("id"))
	if err != nil {
		return postError(c, fiber.StatusBadRequest, "invalid_id", constants.StatusServerError, err)
	}

	uCtx, ok := c.Locals("UserContext").(share.UserContext)
	if !ok {
		return c.Status(fiber.StatusUnauthorized).JSON(
			response.NewResponseError("unauthorized", constants.Unauthorized, nil),
		)
	}

	if svcErr := h.Service.Unreact(id, int(uCtx.UserID)); svcErr != nil {
		return postError(c, fiber.StatusInternalServerError, "unreact_failed", constants.StatusServerError, svcErr)
	}
	return postSuccess(c, "unreact_success", nil)
}


//function comment

func (h *PostHandler) CreateComment(c fiber.Ctx) error {
	postID, err := strconv.Atoi(c.Params("id"))
	if err != nil {
		return postError(c, fiber.StatusBadRequest, "invalid_id", constants.StatusServerError, err)
	}

	req := &CreateCommentRequest{}
	if err := req.bind(c, utls.NewValidator()); err != nil {
		return postError(c, fiber.StatusBadRequest, "invalid_request", constants.StatusServerError, err)
	}

	uCtx, ok := c.Locals("UserContext").(share.UserContext)
	if !ok {
		return c.Status(fiber.StatusUnauthorized).JSON(
			response.NewResponseError("unauthorized", constants.Unauthorized, nil),
		)
	}

	comment, svcErr := h.Service.CreateComment(postID, int(uCtx.UserID), *req)
	if svcErr != nil {
		return postError(c, fiber.StatusInternalServerError, "create_comment_failed", constants.StatusServerError, svcErr)
	}
	return postSuccess(c, "create_comment_success", comment)
}

// ShowComments — GET /api/v1/mobile/posts/:id/comments
func (h *PostHandler) ShowComments(c fiber.Ctx) error {
	postID, err := strconv.Atoi(c.Params("id"))
	if err != nil {
		return postError(c, fiber.StatusBadRequest, "invalid_id", constants.StatusServerError, err)
	}

	comments, svcErr := h.Service.ShowComments(postID)
	if svcErr != nil {
		return postError(c, fiber.StatusInternalServerError, "get_comments_failed", constants.StatusServerError, svcErr)
	}
	return postSuccess(c, "get_comments_success", comments)
}

// DeleteComment — DELETE /api/v1/mobile/posts/comments/:commentId
func (h *PostHandler) DeleteComment(c fiber.Ctx) error {
	commentID, err := strconv.Atoi(c.Params("commentId"))
	if err != nil {
		return postError(c, fiber.StatusBadRequest, "invalid_id", constants.StatusServerError, err)
	}

	uCtx, ok := c.Locals("UserContext").(share.UserContext)
	if !ok {
		return c.Status(fiber.StatusUnauthorized).JSON(
			response.NewResponseError("unauthorized", constants.Unauthorized, nil),
		)
	}

	if svcErr := h.Service.DeleteComment(commentID, int(uCtx.UserID)); svcErr != nil {
		return postError(c, fiber.StatusInternalServerError, "delete_comment_failed", constants.StatusServerError, svcErr)
	}
	return postSuccess(c, "delete_comment_success", nil)
}

// IncrementView — POST /api/v1/web/posts/:id/view
func (h *PostHandler) IncrementView(c fiber.Ctx) error {
	id, err := strconv.Atoi(c.Params("id"))
	if err != nil {
		return postError(c, fiber.StatusBadRequest, "invalid_id", constants.StatusServerError, err)
	}

	if svcErr := h.Service.IncrementView(id); svcErr != nil {
		return postError(c, fiber.StatusInternalServerError, "increment_view_failed", constants.StatusServerError, svcErr)
	}
	return postSuccess(c, "increment_view_success", nil)
}

// SharePost 
func (h *PostHandler) SharePost(c fiber.Ctx) error {
	id, err := strconv.Atoi(c.Params("id"))
	if err != nil {
		return postError(c, fiber.StatusBadRequest, "invalid_id", constants.StatusServerError, err)
	}

	req := &SharePostRequest{}
	_ = c.Bind().Body(req)

	uCtx, ok := c.Locals("UserContext").(share.UserContext)
	if !ok {
		return c.Status(fiber.StatusUnauthorized).JSON(
			response.NewResponseError("unauthorized", constants.Unauthorized, nil),
		)
	}

	newPost, svcErr := h.Service.SharePost(id, int(uCtx.UserID), req.Content)
	if svcErr != nil {
		return postError(c, fiber.StatusInternalServerError, "share_post_failed", constants.StatusServerError, svcErr)
	}
	return postSuccess(c, "share_post_success", newPost)
}

// ShareQuote 
func (h *PostHandler) ShareQuote(c fiber.Ctx) error {
	quoteID, err := strconv.Atoi(c.Params("quoteId"))
	if err != nil {
		return postError(c, fiber.StatusBadRequest, "invalid_id", constants.StatusServerError, err)
	}

	uCtx, ok := c.Locals("UserContext").(share.UserContext)
	if !ok {
		return c.Status(fiber.StatusUnauthorized).JSON(
			response.NewResponseError("unauthorized", constants.Unauthorized, nil),
		)
	}

	newPost, svcErr := h.Service.ShareQuote(quoteID, int(uCtx.UserID))
	if svcErr != nil {
		return postError(c, fiber.StatusInternalServerError, "share_quote_failed", constants.StatusServerError, svcErr)
	}
	return postSuccess(c, "share_quote_success", newPost)
}

// ShareArticle 
func (h *PostHandler) ShareArticle(c fiber.Ctx) error {
	articleID, err := strconv.Atoi(c.Params("articleId"))
	if err != nil {
		return postError(c, fiber.StatusBadRequest, "invalid_id", constants.StatusServerError, err)
	}

	uCtx, ok := c.Locals("UserContext").(share.UserContext)
	if !ok {
		return c.Status(fiber.StatusUnauthorized).JSON(
			response.NewResponseError("unauthorized", constants.Unauthorized, nil),
		)
	}

	newPost, svcErr := h.Service.ShareArticle(articleID, int(uCtx.UserID))
	if svcErr != nil {
		return postError(c, fiber.StatusInternalServerError, "share_article_failed", constants.StatusServerError, svcErr)
	}
	return postSuccess(c, "share_article_success", newPost)
}

//deletepsot
func (h *PostHandler) DeletePost(c fiber.Ctx) error {
	id, err := strconv.Atoi(c.Params("id"))
	if err != nil {
		return postError(c, fiber.StatusBadRequest, "invalid_id", constants.StatusServerError, err)
	}

	uCtx, ok := c.Locals("UserContext").(share.UserContext)
	if !ok {
		return c.Status(fiber.StatusUnauthorized).JSON(
			response.NewResponseError("unauthorized", constants.Unauthorized, nil),
		)
	}

	if svcErr := h.Service.DeletePost(id, int(uCtx.UserID)); svcErr != nil {
		return postError(c, fiber.StatusInternalServerError, "delete_post_failed", constants.StatusServerError, svcErr)
	}
	return postSuccess(c, "delete_post_success", nil)
}

// UpdatePost — PUT /api/v1/web/posts/:id
func (h *PostHandler) UpdatePost(c fiber.Ctx) error {
	id, err := strconv.Atoi(c.Params("id"))
	if err != nil {
		return postError(c, fiber.StatusBadRequest, "invalid_id", constants.StatusServerError, err)
	}

	uCtx, ok := c.Locals("UserContext").(share.UserContext)
	if !ok {
		return c.Status(fiber.StatusUnauthorized).JSON(
			response.NewResponseError("unauthorized", constants.Unauthorized, nil),
		)
	}

	req := &UpdatePostRequest{}
	var savedPaths []string

	if c.IsMultipart() {
		form, err := c.MultipartForm()
		if err != nil {
			return postError(c, fiber.StatusBadRequest, "invalid_request", constants.StatusServerError, err)
		}

		if vals, ok := form.Value["content"]; ok && len(vals) > 0 {
			req.Content = vals[0]
		}
		if vals, ok := form.Value["keep_images"]; ok {
			req.KeepImages = append(req.KeepImages, vals...)
		}
		if vals, ok := form.Value["keep_images[]"]; ok {
			req.KeepImages = append(req.KeepImages, vals...)
		}
		if vals, ok := form.Value["remove_video"]; ok && len(vals) > 0 {
			req.RemoveVideo = vals[0] == "true" || vals[0] == "1"
		}

		videoURL, videoPath, err := h.saveUploadedVideoFromForm(form, c)
		if err != nil {
			return postError(c, fiber.StatusBadRequest, "invalid_request", constants.StatusServerError, err)
		}
		req.VideoUrl = videoURL
		if videoPath != "" {
			savedPaths = append(savedPaths, videoPath)
		}

		imageURLs, imgSavedPaths, err := h.saveUploadedImagesFromForm(form, c)
		if err != nil {
			for _, path := range imgSavedPaths {
				_ = os.Remove(path)
			}
			for _, path := range savedPaths {
				_ = os.Remove(path)
			}
			return postError(c, fiber.StatusBadRequest, "invalid_request", constants.StatusServerError, err)
		}
		req.ImageUrls = imageURLs
		savedPaths = append(savedPaths, imgSavedPaths...)
	} else {
		if err := c.Bind().Body(req); err != nil {
			return postError(c, fiber.StatusBadRequest, "invalid_request", constants.StatusServerError, err)
		}
	}

	p, svcErr := h.Service.UpdatePost(id, int(uCtx.UserID), req)
	if svcErr != nil {
		for _, path := range savedPaths {
			_ = os.Remove(path)
		}
		return postError(c, fiber.StatusInternalServerError, "update_post_failed", constants.StatusServerError, svcErr)
	}
	return postSuccess(c, "update_post_success", p)
}

// DeletePostsByUser 
func (h *PostHandler) DeletePostsByUser(c fiber.Ctx) error {
	targetUserID, err := strconv.Atoi(c.Params("userId"))
	if err != nil {
		return postError(c, fiber.StatusBadRequest, "invalid_id", constants.StatusServerError, err)
	}

	_, ok := c.Locals("UserContext").(share.UserContext)
	if !ok {
		return c.Status(fiber.StatusUnauthorized).JSON(
			response.NewResponseError("unauthorized", constants.Unauthorized, nil),
		)
	}

	count, svcErr := h.Service.DeletePostsByUser(targetUserID)
	if svcErr != nil {
		return postError(c, fiber.StatusInternalServerError, "delete_posts_failed", constants.StatusServerError, svcErr)
	}
	return postSuccess(c, "delete_posts_success", fiber.Map{"deleted_count": count})
}

// SavePost — POST /api/v1/web/posts/:id/save
func (h *PostHandler) SavePost(c fiber.Ctx) error {
	id, err := strconv.Atoi(c.Params("id"))
	if err != nil {
		return postError(c, fiber.StatusBadRequest, "invalid_id", constants.StatusServerError, err)
	}

	uCtx, ok := c.Locals("UserContext").(share.UserContext)
	if !ok {
		return c.Status(fiber.StatusUnauthorized).JSON(
			response.NewResponseError("unauthorized", constants.Unauthorized, nil),
		)
	}

	if svcErr := h.Service.SavePost(id, int(uCtx.UserID)); svcErr != nil {
		return postError(c, fiber.StatusInternalServerError, "save_post_failed", constants.StatusServerError, svcErr)
	}
	return postSuccess(c, "save_post_success", nil)
}

// UnsavePost — DELETE /api/v1/web/posts/:id/save
func (h *PostHandler) UnsavePost(c fiber.Ctx) error {
	id, err := strconv.Atoi(c.Params("id"))
	if err != nil {
		return postError(c, fiber.StatusBadRequest, "invalid_id", constants.StatusServerError, err)
	}

	uCtx, ok := c.Locals("UserContext").(share.UserContext)
	if !ok {
		return c.Status(fiber.StatusUnauthorized).JSON(
			response.NewResponseError("unauthorized", constants.Unauthorized, nil),
		)
	}

	if svcErr := h.Service.UnsavePost(id, int(uCtx.UserID)); svcErr != nil {
		return postError(c, fiber.StatusInternalServerError, "unsave_post_failed", constants.StatusServerError, svcErr)
	}
	return postSuccess(c, "unsave_post_success", nil)
}

// ShowSavedPosts — GET /api/v1/web/posts/saved
func (h *PostHandler) ShowSavedPosts(c fiber.Ctx) error {
	req := &PostShowRequest{}
	if err := req.bind(c, utls.NewValidator()); err != nil {
		return postError(c, fiber.StatusBadRequest, "invalid_request", constants.StatusServerError, err)
	}

	uCtx, ok := c.Locals("UserContext").(share.UserContext)
	if !ok {
		return c.Status(fiber.StatusUnauthorized).JSON(
			response.NewResponseError("unauthorized", constants.Unauthorized, nil),
		)
	}

	posts, svcErr := h.Service.ShowSavedPosts(*req, int(uCtx.UserID))
	if svcErr != nil {
		return postError(c, fiber.StatusInternalServerError, "get_saved_posts_failed", constants.StatusServerError, svcErr)
	}
	return postSuccess(c, "get_saved_posts_success", posts)
}

// ShowPopular — GET /api/v1/web/posts/popular
func (h *PostHandler) ShowPopular(c fiber.Ctx) error {
	req := &PostShowRequest{}
	if err := req.bind(c, utls.NewValidator()); err != nil {
		return postError(c, fiber.StatusBadRequest, "invalid_request", constants.StatusServerError, err)
	}

	uCtx, ok := c.Locals("UserContext").(share.UserContext)
	currentUserID := 0
	if ok {
		currentUserID = int(uCtx.UserID)
	}

	posts, svcErr := h.Service.ShowPopular(*req, currentUserID)
	if svcErr != nil {
		return postError(c, fiber.StatusInternalServerError, "get_popular_posts_failed", constants.StatusServerError, svcErr)
	}
	return postSuccess(c, "get_popular_posts_success", posts)
}

// ShowByHashtag 
func (h *PostHandler) ShowByHashtag(c fiber.Ctx) error {
	tag := c.Params("tag")
	if tag == "" {
		return postError(c, fiber.StatusBadRequest, "invalid_hashtag", constants.StatusServerError, nil)
	}

	req := &PostShowRequest{}
	if err := req.bind(c, utls.NewValidator()); err != nil {
		return postError(c, fiber.StatusBadRequest, "invalid_request", constants.StatusServerError, err)
	}

	uCtx, ok := c.Locals("UserContext").(share.UserContext)
	currentUserID := 0
	if ok {
		currentUserID = int(uCtx.UserID)
	}

	posts, svcErr := h.Service.ShowByHashtag(*req, tag, currentUserID)
	if svcErr != nil {
		return postError(c, fiber.StatusInternalServerError, "get_hashtag_posts_failed", constants.StatusServerError, svcErr)
	}
	return postSuccess(c, "get_hashtag_posts_success", posts)
}