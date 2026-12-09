package user

import (
	"fmt"
	"strconv"

	"elearning-social-platform/api/pkg/constants"
	response "elearning-social-platform/api/pkg/http"
	"elearning-social-platform/api/pkg/share"
	"elearning-social-platform/api/pkg/translate"
	"elearning-social-platform/api/pkg/utls"

	"github.com/gofiber/fiber/v3"

	"mime/multipart"
	"os"
	"path/filepath"
	"strings"

	"github.com/google/uuid"
)

type UserHandler struct {
	Service UserService
}

func NewUserHandler(svc *UserServiceImpl) *UserHandler {
	return &UserHandler{Service: svc}
}

func userError(c fiber.Ctx, status int, messageID string, statusCode int, err error) error {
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

func userSuccess(c fiber.Ctx, messageID string, data interface{}) error {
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

func (h *UserHandler) Show(c fiber.Ctx) error {
	req := &UserShowRequest{}
	if err := req.bind(c, utls.NewValidator()); err != nil {
		return userError(c, fiber.StatusBadRequest, "invalid_request", constants.StatusServerError, err)
	}

	users, err := h.Service.Show(*req)
	if err != nil {
		return userError(c, fiber.StatusInternalServerError, "get_users_failed", constants.StatusServerError, err)
	}
	return userSuccess(c, "get_users_success", users)
}

func (h *UserHandler) ShowOne(c fiber.Ctx) error {
	id, err := strconv.Atoi(c.Params("id"))
	if err != nil {
		return userError(c, fiber.StatusBadRequest, "invalid_id", constants.StatusServerError, err)
	}
	user, svcErr := h.Service.ShowOne(id)
	if svcErr != nil {
		return userError(c, fiber.StatusNotFound, "get_user_failed", constants.StatusServerError, svcErr)
	}
	return userSuccess(c, "get_user_success", user)
}

func (h *UserHandler) UserCreate(c fiber.Ctx) error {
	req := &UserCreateRequest{}
	// v := utls.NewValidator() jam kea kenleng ng

	if err := c.Bind().Body(req); err != nil {
		return userError(c, fiber.StatusBadRequest, "invalid_request", constants.StatusServerError, err)
	}
	uCtx, ok := c.Locals("UserContext").(share.UserContext)
	if !ok {
		return c.Status(fiber.StatusUnauthorized).JSON(
			response.NewResponseError("unauthorized", constants.Unauthorized, nil),
		)
	}
	err := h.Service.Create(req, &uCtx)
	if err != nil {
		return userError(c, fiber.StatusInternalServerError, "create_user_failed", constants.StatusServerError, err)
	}
	return userSuccess(c, "create_user_success", nil)
}

func (h *UserHandler) UpdatedUser(c fiber.Ctx) error {
	id, err := strconv.Atoi(c.Params("id"))
	if err != nil {
		return userError(c, fiber.StatusBadRequest, "invalid_id", constants.StatusServerError, err)
	}
	req := &UpdateUserRequest{}
	if err := c.Bind().Body(req); err != nil {
		return userError(c, fiber.StatusBadRequest, "invalid_request", constants.StatusServerError, err)
	}
	err = h.Service.Update(id, *req)
	if err != nil {
		return userError(c, fiber.StatusInternalServerError, "update_user_failed", constants.StatusServerError, err)
	}
	return userSuccess(c, "update_user_success", nil)
}

func (h *UserHandler) DeleteUser(c fiber.Ctx) error {
	id, err := strconv.Atoi(c.Params("id"))
	if err != nil {
		return userError(c, fiber.StatusBadRequest, "invalid_id", constants.StatusServerError, err)
	}
	err = h.Service.Delete(id)
	if err != nil {
		return userError(c, fiber.StatusInternalServerError, "delete_user_failed", constants.StatusServerError, err)
	}
	return userSuccess(c, "delete_user_success", nil)
}

func (h *UserHandler) GetUserFormCreate(c fiber.Ctx) error {
	return userSuccess(c, "form_data_success", nil)
}

func (h *UserHandler) GetUserFormUpdate(c fiber.Ctx) error {
	id, err := strconv.Atoi(c.Params("id"))
	if err != nil {
		return userError(c, fiber.StatusBadRequest, "invalid_id", constants.StatusServerError, err)
	}
	user, svcErr := h.Service.ShowOne(id)
	if svcErr != nil {
		return userError(c, fiber.StatusNotFound, "get_user_failed", constants.StatusServerError, svcErr)
	}
	return userSuccess(c, "form_data_success", user)
}

// Me — GET /api/v1/mobile/users/me
// Returns the profile of the currently logged-in user (from JWT).
func (h *UserHandler) Me(c fiber.Ctx) error {
	uCtx, ok := c.Locals("UserContext").(share.UserContext)
	if !ok {
		return c.Status(fiber.StatusUnauthorized).JSON(
			response.NewResponseError("unauthorized", constants.Unauthorized, nil),
		)
	}

	user, svcErr := h.Service.GetProfile(int(uCtx.UserID))
	if svcErr != nil {
		return userError(c, fiber.StatusNotFound, "get_user_failed", constants.StatusServerError, svcErr)
	}
	return userSuccess(c, "get_profile_success", user)
}

const avatarUploadDir = "uploads/avatars"
const avatarURLPrefix = "/uploads/avatars"

//upload coverimage
const coverUploadDir = "uploads/covers"
const coverURLPrefix = "/uploads/covers"

func avatarExtension(contentType string, filename string) (string, bool) {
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

func (h *UserHandler) saveImageFromForm(form *multipart.Form, c fiber.Ctx, fieldName, uploadDir, urlPrefix string) (string, string, error) {
	files := form.File[fieldName]
	if len(files) == 0 {
		return "", "", nil
	}
	file := files[0]

	ext, ok := avatarExtension(file.Header.Get("Content-Type"), file.Filename)
	if !ok {
		return "", "", fmt.Errorf("invalid image type: %s", file.Filename)
	}

	if err := os.MkdirAll(uploadDir, 0755); err != nil {
		return "", "", err
	}

	name := uuid.NewString() + ext
	diskPath := filepath.Join(uploadDir, name)
	if err := c.SaveFile(file, diskPath); err != nil {
		return "", "", err
	}

	return urlPrefix + "/" + name, diskPath, nil
}
// UpdateMe 
func (h *UserHandler) UpdateMe(c fiber.Ctx) error {
	uCtx, ok := c.Locals("UserContext").(share.UserContext)
	if !ok {
		return c.Status(fiber.StatusUnauthorized).JSON(
			response.NewResponseError("unauthorized", constants.Unauthorized, nil),
		)
	}

	req := UpdateProfileRequest{}
	var savedPaths []string

	if c.IsMultipart() {
		form, err := c.MultipartForm()
		if err != nil {
			return userError(c, fiber.StatusBadRequest, "invalid_request", constants.StatusServerError, err)
		}
		if vals, ok := form.Value["first_name"]; ok && len(vals) > 0 {
			req.FirstName = vals[0]
		}
		if vals, ok := form.Value["last_name"]; ok && len(vals) > 0 {
			req.LastName = vals[0]
		}
		if vals, ok := form.Value["user_name"]; ok && len(vals) > 0 {
			req.UserName = strings.TrimSpace(vals[0])
		}

		avatarURL, avatarPath, err := h.saveImageFromForm(form, c, "avatar", avatarUploadDir, avatarURLPrefix)
		if err != nil {
			return userError(c, fiber.StatusBadRequest, "invalid_request", constants.StatusServerError, err)
		}
		if avatarPath != "" {
			req.AvatarUrl = avatarURL
			savedPaths = append(savedPaths, avatarPath)
		}

		coverURL, coverPath, err := h.saveImageFromForm(form, c, "cover", coverUploadDir, coverURLPrefix)
		if err != nil {
			return userError(c, fiber.StatusBadRequest, "invalid_request", constants.StatusServerError, err)
		}
		if coverPath != "" {
			req.CoverUrl = coverURL
			savedPaths = append(savedPaths, coverPath)
		}
	} else {
		if err := c.Bind().Body(&req); err != nil {
			return userError(c, fiber.StatusBadRequest, "invalid_request", constants.StatusServerError, err)
		}
	}

	if err := h.Service.UpdateProfile(int(uCtx.UserID), req); err != nil {
		for _, p := range savedPaths {
			_ = os.Remove(p)
		}
		return userError(c, fiber.StatusBadRequest, "update_user_failed", constants.StatusServerError, err)
	}

	user, svcErr := h.Service.GetProfile(int(uCtx.UserID))
	if svcErr != nil {
		return userError(c, fiber.StatusNotFound, "get_user_failed", constants.StatusServerError, svcErr)
	}
	return userSuccess(c, "update_user_success", user)
}

// Register 
func (h *UserHandler) Register(c fiber.Ctx) error {
	req := RegisterRequest{}
	if err := req.bind(c, utls.NewValidator()); err != nil {
		return userError(c, fiber.StatusBadRequest, "invalid_request", constants.StatusServerError, err)
	}

	rs, e := h.Service.Register(req)
	if e != nil {
		msg, e_msg := translate.TranslateWithError(c, e.MessageID)
		if e_msg != nil {
			return c.Status(fiber.StatusBadRequest).JSON(
				response.NewResponseError(
					e_msg.Err.Error(),
					constants.Translate_Failed,
					e_msg.Err,
				),
			)
		}
		return c.Status(fiber.StatusBadRequest).JSON(
			response.NewResponseError(
				msg,
				constants.Register_failed,
				e.Err,
			),
		)
	}

	msg, e_msg := translate.TranslateWithError(c, "register_success")
	if e_msg != nil {
		return c.Status(fiber.StatusBadRequest).JSON(
			response.NewResponseError(
				e_msg.Err.Error(),
				constants.Translate_Failed,
				e_msg.Err,
			),
		)
	}
	return c.Status(fiber.StatusOK).JSON(
		response.NewResponse(msg, constants.Register_success, rs),
	)
}


//follow
func (h *UserHandler) Follow(c fiber.Ctx) error {
	targetID, err := strconv.Atoi(c.Params("id"))
	if err != nil {
		return userError(c, fiber.StatusBadRequest, "invalid_id", constants.StatusServerError, err)
	}

	uCtx, ok := c.Locals("UserContext").(share.UserContext)
	if !ok {
		return c.Status(fiber.StatusUnauthorized).JSON(
			response.NewResponseError("unauthorized", constants.Unauthorized, nil),
		)
	}

	if svcErr := h.Service.Follow(int(uCtx.UserID), targetID); svcErr != nil {
		return userError(c, fiber.StatusInternalServerError, "follow_failed", constants.StatusServerError, svcErr)
	}
	return userSuccess(c, "follow_success", nil)
}

// Unfollow — DELETE /api/v1/mobile/users/:id/follow
func (h *UserHandler) Unfollow(c fiber.Ctx) error {
	targetID, err := strconv.Atoi(c.Params("id"))
	if err != nil {
		return userError(c, fiber.StatusBadRequest, "invalid_id", constants.StatusServerError, err)
	}

	uCtx, ok := c.Locals("UserContext").(share.UserContext)
	if !ok {
		return c.Status(fiber.StatusUnauthorized).JSON(
			response.NewResponseError("unauthorized", constants.Unauthorized, nil),
		)
	}

	if svcErr := h.Service.Unfollow(int(uCtx.UserID), targetID); svcErr != nil {
		return userError(c, fiber.StatusInternalServerError, "unfollow_failed", constants.StatusServerError, svcErr)
	}
	return userSuccess(c, "unfollow_success", nil)
}

func (h *UserHandler) MeStats(c fiber.Ctx) error {
	uCtx, ok := c.Locals("UserContext").(share.UserContext)
	if !ok {
		return c.Status(fiber.StatusUnauthorized).JSON(
			response.NewResponseError("unauthorized", constants.Unauthorized, nil),
		)
	}
	posts, following, followers, err := h.Service.GetUserStats(int(uCtx.UserID))
	if err != nil {
		return userError(c, fiber.StatusInternalServerError, "get_stats_failed", constants.StatusServerError, err)
	}
	return userSuccess(c, "get_stats_success", fiber.Map{
		"posts": posts, "following": following, "followers": followers,
	})
}

// ShowProfile 
func (h *UserHandler) ShowProfile(c fiber.Ctx) error {
	targetID, err := strconv.Atoi(c.Params("id"))
	if err != nil {
		return userError(c, fiber.StatusBadRequest, "invalid_id", constants.StatusServerError, err)
	}

	uCtx, ok := c.Locals("UserContext").(share.UserContext)
	if !ok {
		return c.Status(fiber.StatusUnauthorized).JSON(
			response.NewResponseError("unauthorized", constants.Unauthorized, nil),
		)
	}

	profileUser, svcErr := h.Service.GetProfile(targetID)
	if svcErr != nil {
		return userError(c, fiber.StatusNotFound, "get_user_failed", constants.StatusServerError, svcErr)
	}

	posts, following, followers, err := h.Service.GetUserStats(targetID)
	if err != nil {
		return userError(c, fiber.StatusInternalServerError, "get_stats_failed", constants.StatusServerError, err)
	}

	currentUserID := int(uCtx.UserID)
	isMe := currentUserID == targetID
	isFollowing := false
	isFollowedBy := false
	if !isMe {
		isFollowing, err = h.Service.IsFollowing(currentUserID, targetID)
		if err != nil {
			return userError(c, fiber.StatusInternalServerError, "get_user_failed", constants.StatusServerError, err)
		}
		isFollowedBy, err = h.Service.IsFollowedBy(currentUserID, targetID)
		if err != nil {
			return userError(c, fiber.StatusInternalServerError, "get_user_failed", constants.StatusServerError, err)
		}
	}

	return userSuccess(c, "get_profile_success", &ProfileResponse{
		User:         profileUser,
		Posts:        posts,
		Following:    following,
		Followers:    followers,
		IsFollowing:  isFollowing,
		IsFollowedBy: isFollowedBy,
		IsMe:         isMe,
	})
}

// ShowFollowingUsers 
func (h *UserHandler) ShowFollowingUsers(c fiber.Ctx) error {
	uCtx, ok := c.Locals("UserContext").(share.UserContext)
	if !ok {
		return c.Status(fiber.StatusUnauthorized).JSON(
			response.NewResponseError("unauthorized", constants.Unauthorized, nil),
		)
	}

	search := c.Query("q")
	limit := 5
	if v := c.Query("limit"); v != "" {
		if n, err := strconv.Atoi(v); err == nil && n > 0 {
			limit = n
		}
	}

	users, svcErr := h.Service.ShowFollowing(int(uCtx.UserID), search, limit)
	if svcErr != nil {
		return userError(c, fiber.StatusInternalServerError, "get_following_failed", constants.StatusServerError, svcErr)
	}
	return userSuccess(c, "get_following_success", users)
}