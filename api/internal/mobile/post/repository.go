package post

import (
	"fmt"

	error_responses "elearning-social-platform/api/pkg/responses"
	"elearning-social-platform/api/pkg/share"

	"github.com/jmoiron/sqlx"
)

type PostRepo interface {
    Show(req PostShowRequest, currentUserID int) (*PostFeedResponse, *error_responses.ErrorResponse)
	ShowByUser(userID int, page, perPage, currentUserID int) (*PostFeedResponse, *error_responses.ErrorResponse)
	ShowOne(id int, currentUserID int) (*PostFeedItem, *error_responses.ErrorResponse)
	Create(req *CreatePostRequest, uCtx *share.UserContext) (*PostFeedItem, *error_responses.ErrorResponse)
	React(postID, userID int, reactionType string) *error_responses.ErrorResponse
	Unreact(postID, userID int) *error_responses.ErrorResponse
	CreateComment(postID, userID int, req CreateCommentRequest) (*Comment, *error_responses.ErrorResponse)
	ShowComments(postID int, currentUserID int) ([]Comment, *error_responses.ErrorResponse)
	DeleteComment(commentID, userID int) *error_responses.ErrorResponse
	IncrementView(postID int) *error_responses.ErrorResponse
	SharePost(postID, userID int, content string) (*PostFeedItem, *error_responses.ErrorResponse)
	ReactComment(commentID, userID int) *error_responses.ErrorResponse
    UnreactComment(commentID, userID int) *error_responses.ErrorResponse
}

type PostRepoImpl struct {
	db *sqlx.DB
}

func NewPostRepoImpl(db *sqlx.DB) *PostRepoImpl {
	return &PostRepoImpl{db: db}
}

// attachImages fetches images for a set of post ids and groups them by post_id.
func (r *PostRepoImpl) attachImages(posts []PostFeedItem) error {
	if len(posts) == 0 {
		return nil
	}

	ids := make([]int, len(posts))
	idIndex := make(map[int]int, len(posts))
	for i, p := range posts {
		ids[i] = p.Id
		idIndex[p.Id] = i
	}

	query, args, err := sqlx.In(
		`SELECT post_id, image_url FROM tbl_post_images WHERE post_id IN (?) ORDER BY position ASC`,
		ids,
	)
	if err != nil {
		return err
	}
	query = r.db.Rebind(query)

	var images []PostImage
	if err := r.db.Select(&images, query, args...); err != nil {
		return err
	}

	for _, img := range images {
		i := idIndex[img.PostId]
		posts[i].Images = append(posts[i].Images, img.ImageUrl)
	}
	return nil
}

func (r *PostRepoImpl) Show(req PostShowRequest, currentUserID int) (*PostFeedResponse, *error_responses.ErrorResponse) {
    msg := error_responses.ErrorResponse{}

    page := req.PageOption.Page
    perPage := req.PageOption.Perpage
    offset := (page - 1) * perPage

    var total int
    if err := r.db.Get(&total, `SELECT COUNT(*) FROM tbl_posts WHERE deleted_at IS NULL`); err != nil {
        return nil, msg.NewErrorResponse("database_error", err)
    }

    var posts []PostFeedItem
    query := `
        SELECT
            p.id, p.user_id, u.user_name, u.first_name, u.last_name, u.avatar_url,
            p.content, p.video_url, p.view_count, p.created_at, p.share_count, p.shared_post_id,
            (SELECT COUNT(*) FROM tbl_posts_reactions r WHERE r.post_id = p.id) AS reaction_count,
            (SELECT reaction_type FROM tbl_posts_reactions r WHERE r.post_id = p.id AND r.user_id = $3) AS my_reaction,
            (SELECT COUNT(*) FROM tbl_posts_comments cm WHERE cm.post_id = p.id AND cm.deleted_at IS NULL) AS comment_count
        FROM tbl_posts p
        JOIN tbl_users u ON u.id = p.user_id
        WHERE p.deleted_at IS NULL
        ORDER BY p.created_at DESC
        LIMIT $1 OFFSET $2
    `
    if err := r.db.Select(&posts, query, perPage, offset, currentUserID); err != nil {
        return nil, msg.NewErrorResponse("database_error", err)
    }

    if err := r.attachImages(posts); err != nil {
        return nil, msg.NewErrorResponse("database_error", err)
    }

    if err := r.attachSharedPosts(posts, currentUserID); err != nil {
        return nil, msg.NewErrorResponse("database_error", err)
    }

    return &PostFeedResponse{Posts: posts, Total: total}, nil
}

func (r *PostRepoImpl) ShowOne(id int, currentUserID int) (*PostFeedItem, *error_responses.ErrorResponse) {
    msg := error_responses.ErrorResponse{}

    var p PostFeedItem
    query := `
        SELECT
            p.id, p.user_id, u.user_name, u.first_name, u.last_name, u.avatar_url,
            p.content, p.video_url, p.view_count, p.created_at,
            (SELECT COUNT(*) FROM tbl_posts_reactions r WHERE r.post_id = p.id) AS reaction_count,
            (SELECT reaction_type FROM tbl_posts_reactions r WHERE r.post_id = p.id AND r.user_id = $2) AS my_reaction,
            0 AS comment_count
        FROM tbl_posts p
        JOIN tbl_users u ON u.id = p.user_id
        WHERE p.id = $1 AND p.deleted_at IS NULL
        LIMIT 1
    `
    if err := r.db.Get(&p, query, id, currentUserID); err != nil {
        return nil, msg.NewErrorResponse("post_not_found", err)
    }

    posts := []PostFeedItem{p}
    if err := r.attachImages(posts); err != nil {
        return nil, msg.NewErrorResponse("database_error", err)
    }
    if err := r.attachSharedPosts(posts, currentUserID); err != nil {
        return nil, msg.NewErrorResponse("database_error", err)
    }

    return &posts[0], nil
}

func (r *PostRepoImpl) Create(req *CreatePostRequest, uCtx *share.UserContext) (*PostFeedItem, *error_responses.ErrorResponse) {
    msg := error_responses.ErrorResponse{}

    tx, err := r.db.Beginx()
    if err != nil {
        return nil, msg.NewErrorResponse("database_error", err)
    }
    defer tx.Rollback()

    var newID int

    var videoURL interface{}
    if req.VideoUrl != "" {
        videoURL = req.VideoUrl
    }

    err = tx.QueryRowx(
        `INSERT INTO tbl_posts (user_id, content, video_url, created_by, created_at)
         VALUES ($1, $2, $3, $4, NOW()) RETURNING id`,
        uCtx.UserID, req.Content, videoURL, uCtx.UserID,
    ).Scan(&newID)
    if err != nil {
        return nil, msg.NewErrorResponse("create_post_failed", fmt.Errorf("failed to create post: %w", err))
    }

    if len(req.ImageUrls) > 0 {
        for i, url := range req.ImageUrls {
            _, err = tx.Exec(
                `INSERT INTO tbl_post_images (post_id, image_url, position) VALUES ($1, $2, $3)`,
                newID, url, i,
            )
            if err != nil {
                return nil, msg.NewErrorResponse("create_post_failed", fmt.Errorf("failed to save image: %w", err))
            }
        }
    }

    err = tx.Commit()
    if err != nil {
        return nil, msg.NewErrorResponse("create_post_failed", err)
    }

    return r.ShowOne(newID, int(uCtx.UserID))
}

func (r *PostRepoImpl) React(postID, userID int, reactionType string) *error_responses.ErrorResponse {
	msg := error_responses.ErrorResponse{}
	_, err := r.db.Exec(
		`INSERT INTO tbl_posts_reactions (post_id, user_id, reaction_type)
		 VALUES ($1, $2, $3)
		 ON CONFLICT (post_id, user_id)
		 DO UPDATE SET reaction_type = EXCLUDED.reaction_type, created_at = NOW()`,
		postID, userID, reactionType,
	)
	if err != nil {
		return msg.NewErrorResponse("react_failed", fmt.Errorf("failed to react: %w", err))
	}
	return nil
}

func (r *PostRepoImpl) Unreact(postID, userID int) *error_responses.ErrorResponse {
	msg := error_responses.ErrorResponse{}
	_, err := r.db.Exec(
		`DELETE FROM tbl_posts_reactions WHERE post_id = $1 AND user_id = $2`,
		postID, userID,
	)
	if err != nil {
		return msg.NewErrorResponse("unreact_failed", fmt.Errorf("failed to remove reaction: %w", err))
	}
	return nil
}

//function comment 

func (r *PostRepoImpl) CreateComment(postID, userID int, req CreateCommentRequest) (*Comment, *error_responses.ErrorResponse) {
	msg := error_responses.ErrorResponse{}

	var newID int
	err := r.db.QueryRowx(
		`INSERT INTO tbl_posts_comments (post_id, user_id, parent_id, content, created_by, created_at)
		 VALUES ($1, $2, $3, $4, $5, NOW()) RETURNING id`,
		postID, userID, req.ParentId, req.Content, userID,
	).Scan(&newID)
	if err != nil {
		return nil, msg.NewErrorResponse("create_comment_failed", fmt.Errorf("failed to create comment: %w", err))
	}

	var comment Comment
	query := `
		SELECT c.id, c.post_id, c.user_id, u.user_name, u.first_name, u.last_name, u.avatar_url,
		       c.parent_id, c.content, c.created_at
		FROM tbl_posts_comments c
		JOIN tbl_users u ON u.id = c.user_id
		WHERE c.id = $1
	`
	if err := r.db.Get(&comment, query, newID); err != nil {
		return nil, msg.NewErrorResponse("database_error", err)
	}

	return &comment, nil
}

func (r *PostRepoImpl) ShowComments(postID int, currentUserID int) ([]Comment, *error_responses.ErrorResponse) {
	msg := error_responses.ErrorResponse{}

	var comments []Comment
	query := `
		SELECT c.id, c.post_id, c.user_id, u.user_name, u.first_name, u.last_name, u.avatar_url,
		       c.parent_id, c.content, c.created_at,
		       (SELECT COUNT(*) FROM tbl_comments_reactions cr WHERE cr.comment_id = c.id) AS reaction_count,
		       EXISTS(SELECT 1 FROM tbl_comments_reactions cr WHERE cr.comment_id = c.id AND cr.user_id = $2) AS my_reaction
		FROM tbl_posts_comments c
		JOIN tbl_users u ON u.id = c.user_id
		WHERE c.post_id = $1 AND c.deleted_at IS NULL
		ORDER BY c.created_at ASC
	`
	if err := r.db.Select(&comments, query, postID, currentUserID); err != nil {
		return nil, msg.NewErrorResponse("database_error", err)
	}

	return groupReplies(comments), nil
}

// groupReplies nests replies (parent_id != nil) under their top-level parent comment.
func groupReplies(flat []Comment) []Comment {
	byID := make(map[int]*Comment, len(flat))
	for i := range flat {
		flat[i].Replies = []Comment{}
		byID[flat[i].Id] = &flat[i]
	}

	var roots []Comment
	for i := range flat {
		c := flat[i]
		if c.ParentId == nil {
			roots = append(roots, c)
		}
	}
	for i := range roots {
		if parent, ok := byID[roots[i].Id]; ok {
			for _, c := range flat {
				if c.ParentId != nil && *c.ParentId == roots[i].Id {
					parent.Replies = append(parent.Replies, c)
				}
			}
			roots[i] = *parent
		}
	}
	return roots
}

func (r *PostRepoImpl) DeleteComment(commentID, userID int) *error_responses.ErrorResponse {
	msg := error_responses.ErrorResponse{}

	var ownerID int
	if err := r.db.Get(&ownerID, `SELECT user_id FROM tbl_posts_comments WHERE id = $1`, commentID); err != nil {
		return msg.NewErrorResponse("comment_not_found", err)
	}
	if ownerID != userID {
		return msg.NewErrorResponse("unauthorized", fmt.Errorf("not the comment owner"))
	}

	_, err := r.db.Exec(`UPDATE tbl_posts_comments SET deleted_at = NOW(), deleted_by = $1 WHERE id = $2`, userID, commentID)
	if err != nil {
		return msg.NewErrorResponse("delete_comment_failed", fmt.Errorf("failed to delete comment: %w", err))
	}
	return nil
}

//for count view
func (r *PostRepoImpl) IncrementView(postID int) *error_responses.ErrorResponse {
	msg := error_responses.ErrorResponse{}
	_, err := r.db.Exec(`UPDATE tbl_posts SET view_count = view_count + 1 WHERE id = $1`, postID)
	if err != nil {
		return msg.NewErrorResponse("increment_view_failed", fmt.Errorf("failed to increment view: %w", err))
	}
	return nil
}

//share post
func (r *PostRepoImpl) attachSharedPosts(posts []PostFeedItem, currentUserID int) error {
	for i := range posts {
		if posts[i].SharedPostId == nil {
			continue
		}

		var original PostFeedItem
		query := `
			SELECT
				p.id, p.user_id, u.user_name, u.first_name, u.last_name, u.avatar_url,
				p.content, p.video_url, p.view_count, p.created_at, p.share_count, p.shared_post_id,
				(SELECT COUNT(*) FROM tbl_posts_reactions r WHERE r.post_id = p.id) AS reaction_count,
				(SELECT reaction_type FROM tbl_posts_reactions r WHERE r.post_id = p.id AND r.user_id = $2) AS my_reaction,
				(SELECT COUNT(*) FROM tbl_posts_comments cm WHERE cm.post_id = p.id AND cm.deleted_at IS NULL) AS comment_count
			FROM tbl_posts p
			JOIN tbl_users u ON u.id = p.user_id
			WHERE p.id = $1 AND p.deleted_at IS NULL
			LIMIT 1
		`
		if err := r.db.Get(&original, query, *posts[i].SharedPostId, currentUserID); err != nil {
			continue
		}

		originalSlice := []PostFeedItem{original}
		if err := r.attachImages(originalSlice); err != nil {
			return err
		}
		posts[i].SharedPost = &originalSlice[0]
	}
	return nil
}

//share post
func (r *PostRepoImpl) SharePost(postID, userID int, content string) (*PostFeedItem, *error_responses.ErrorResponse) {
	msg := error_responses.ErrorResponse{}

	tx, err := r.db.Beginx()
	if err != nil {
		return nil, msg.NewErrorResponse("database_error", err)
	}
	defer tx.Rollback()

	var newID int
	err = tx.QueryRowx(
		`INSERT INTO tbl_posts (user_id, content, shared_post_id, created_by, created_at)
		 VALUES ($1, $2, $3, $4, NOW()) RETURNING id`,
		userID, content, postID, userID,
	).Scan(&newID)
	if err != nil {
		return nil, msg.NewErrorResponse("share_post_failed", fmt.Errorf("failed to create shared post: %w", err))
	}

	_, err = tx.Exec(`UPDATE tbl_posts SET share_count = share_count + 1 WHERE id = $1`, postID)
	if err != nil {
		return nil, msg.NewErrorResponse("share_post_failed", fmt.Errorf("failed to increment share count: %w", err))
	}

	if err := tx.Commit(); err != nil {
		return nil, msg.NewErrorResponse("share_post_failed", err)
	}

	return r.ShowOne(newID, userID)
}

func (r *PostRepoImpl) ReactComment(commentID, userID int) *error_responses.ErrorResponse {
	msg := error_responses.ErrorResponse{}
	_, err := r.db.Exec(
		`INSERT INTO tbl_comments_reactions (comment_id, user_id)
		 VALUES ($1, $2)
		 ON CONFLICT (comment_id, user_id) DO NOTHING`,
		commentID, userID,
	)
	if err != nil {
		return msg.NewErrorResponse("react_comment_failed", fmt.Errorf("failed to react comment: %w", err))
	}
	return nil
}

func (r *PostRepoImpl) UnreactComment(commentID, userID int) *error_responses.ErrorResponse {
	msg := error_responses.ErrorResponse{}
	_, err := r.db.Exec(
		`DELETE FROM tbl_comments_reactions WHERE comment_id = $1 AND user_id = $2`,
		commentID, userID,
	)
	if err != nil {
		return msg.NewErrorResponse("unreact_comment_failed", fmt.Errorf("failed to remove comment reaction: %w", err))
	}
	return nil
}

func (r *PostRepoImpl) ShowByUser(userID int, page, perPage, currentUserID int) (*PostFeedResponse, *error_responses.ErrorResponse) {
	msg := error_responses.ErrorResponse{}
	if page < 1 {
		page = 1
	}
	if perPage < 1 {
		perPage = 20
	}
	offset := (page - 1) * perPage

	var total int
	if err := r.db.Get(&total, `SELECT COUNT(*) FROM tbl_posts WHERE user_id = $1 AND deleted_at IS NULL`, userID); err != nil {
		return nil, msg.NewErrorResponse("database_error", err)
	}

	var posts []PostFeedItem
	query := `
		SELECT
			p.id, p.user_id, u.user_name, u.first_name, u.last_name, u.avatar_url,
			p.content, p.video_url, p.view_count, p.created_at, p.share_count, p.shared_post_id,
			(SELECT COUNT(*) FROM tbl_posts_reactions r WHERE r.post_id = p.id) AS reaction_count,
			(SELECT reaction_type FROM tbl_posts_reactions r WHERE r.post_id = p.id AND r.user_id = $4) AS my_reaction,
			(SELECT COUNT(*) FROM tbl_posts_comments cm WHERE cm.post_id = p.id AND cm.deleted_at IS NULL) AS comment_count
		FROM tbl_posts p
		JOIN tbl_users u ON u.id = p.user_id
		WHERE p.user_id = $1 AND p.deleted_at IS NULL
		ORDER BY p.created_at DESC
		LIMIT $2 OFFSET $3
	`
	if err := r.db.Select(&posts, query, userID, perPage, offset, currentUserID); err != nil {
		return nil, msg.NewErrorResponse("database_error", err)
	}

	if err := r.attachImages(posts); err != nil {
		return nil, msg.NewErrorResponse("database_error", err)
	}
	if err := r.attachSharedPosts(posts, currentUserID); err != nil {
		return nil, msg.NewErrorResponse("database_error", err)
	}

	return &PostFeedResponse{Posts: posts, Total: total}, nil
}