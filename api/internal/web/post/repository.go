package post

import (
	"fmt"

	error_responses "elearning-social-platform/api/pkg/responses"
	"elearning-social-platform/api/pkg/share"

	"github.com/jmoiron/sqlx"
)

type PostRepo interface {
	Show(req PostShowRequest, currentUserID int) (*PostFeedResponse, *error_responses.ErrorResponse)
	ShowByUser(req PostShowRequest, targetUserID int, currentUserID int) (*PostFeedResponse, *error_responses.ErrorResponse)
	ShowOne(id int, currentUserID int) (*PostFeedItem, *error_responses.ErrorResponse)
	Create(req *CreatePostRequest, uCtx *share.UserContext) (*PostFeedItem, *error_responses.ErrorResponse)
	React(postID, userID int, reactionType string) *error_responses.ErrorResponse
	Unreact(postID, userID int) *error_responses.ErrorResponse
	CreateComment(postID, userID int, req CreateCommentRequest) (*Comment, *error_responses.ErrorResponse)
	ShowComments(postID int) ([]Comment, *error_responses.ErrorResponse)
	DeleteComment(commentID, userID int) *error_responses.ErrorResponse
	IncrementView(postID int) *error_responses.ErrorResponse
	SharePost(postID, userID int, content string) (*PostFeedItem, *error_responses.ErrorResponse)
	ShareQuote(quoteID, userID int) (*PostFeedItem, *error_responses.ErrorResponse) 
	ShareArticle(articleID, userID int) (*PostFeedItem, *error_responses.ErrorResponse)   
	DeletePost(postID, userID int) *error_responses.ErrorResponse
	UpdatePost(postID, userID int, req *UpdatePostRequest) (*PostFeedItem, *error_responses.ErrorResponse)
	DeletePostsByUser(targetUserID int) (int64, *error_responses.ErrorResponse)
	SavePost(postID, userID int) *error_responses.ErrorResponse
	UnsavePost(postID, userID int) *error_responses.ErrorResponse
	ShowSavedPosts(req PostShowRequest, userID int) (*PostFeedResponse, *error_responses.ErrorResponse)
	ShowPopular(req PostShowRequest, currentUserID int) (*PostFeedResponse, *error_responses.ErrorResponse)
	ShowByHashtag(req PostShowRequest, tag string, currentUserID int) (*PostFeedResponse, *error_responses.ErrorResponse)
	GetPostOwner(postID int) (int, error) 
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

// attachStickers fetches stickers for a set of post ids and groups them by post_id.
func (r *PostRepoImpl) attachStickers(posts []PostFeedItem) error {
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
		`SELECT post_id, sticker_id FROM tbl_post_stickers WHERE post_id IN (?) ORDER BY position ASC`,
		ids,
	)
	if err != nil {
		return err
	}
	query = r.db.Rebind(query)

	var stickers []PostSticker
	if err := r.db.Select(&stickers, query, args...); err != nil {
		return err
	}

	for _, s := range stickers {
		i := idIndex[s.PostId]
		posts[i].Stickers = append(posts[i].Stickers, s.StickerId)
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
            p.content, p.video_url, p.view_count, p.created_at, p.share_count, p.shared_post_id, p.shared_quote_id, p.shared_article_id,
            (SELECT COUNT(*) FROM tbl_posts_reactions r WHERE r.post_id = p.id) AS reaction_count,
            (SELECT reaction_type FROM tbl_posts_reactions r WHERE r.post_id = p.id AND r.user_id = $3) AS my_reaction,
            (SELECT COUNT(*) FROM tbl_posts_comments cm WHERE cm.post_id = p.id AND cm.deleted_at IS NULL) AS comment_count,
            EXISTS(SELECT 1 FROM tbl_follows f WHERE f.follower_id = $3 AND f.following_id = p.user_id) AS is_following,
            EXISTS(SELECT 1 FROM tbl_follows f2 WHERE f2.follower_id = p.user_id AND f2.following_id = $3) AS is_followed_by,
            EXISTS(SELECT 1 FROM tbl_post_saves s WHERE s.post_id = p.id AND s.user_id = $3) AS is_saved,
            (SELECT COUNT(*) FROM tbl_post_saves ps WHERE ps.post_id = p.id) AS save_count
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

    if err := r.attachStickers(posts); err != nil {
        return nil, msg.NewErrorResponse("database_error", err)
    }

        if err := r.attachSharedPosts(posts, currentUserID); err != nil {
        return nil, msg.NewErrorResponse("database_error", err)
    }
    if err := r.attachSharedQuotes(posts); err != nil {
        return nil, msg.NewErrorResponse("database_error", err)
    }
    if err := r.attachSharedArticles(posts); err != nil {
        return nil, msg.NewErrorResponse("database_error", err)
    }

    return &PostFeedResponse{Posts: posts, Total: total}, nil

}

func (r *PostRepoImpl) ShowByUser(req PostShowRequest, targetUserID int, currentUserID int) (*PostFeedResponse, *error_responses.ErrorResponse) {
    msg := error_responses.ErrorResponse{}

    page := req.PageOption.Page
    perPage := req.PageOption.Perpage
    offset := (page - 1) * perPage

    var total int
    if err := r.db.Get(&total, `SELECT COUNT(*) FROM tbl_posts WHERE user_id = $1 AND deleted_at IS NULL`, targetUserID); err != nil {
        return nil, msg.NewErrorResponse("database_error", err)
    }

    var posts []PostFeedItem
    query := `
        SELECT
            p.id, p.user_id, u.user_name, u.first_name, u.last_name, u.avatar_url,
            p.content, p.video_url, p.view_count, p.created_at, p.share_count, p.shared_post_id,
            (SELECT COUNT(*) FROM tbl_posts_reactions r WHERE r.post_id = p.id) AS reaction_count,
            (SELECT reaction_type FROM tbl_posts_reactions r WHERE r.post_id = p.id AND r.user_id = $4) AS my_reaction,
           (SELECT COUNT(*) FROM tbl_posts_comments cm WHERE cm.post_id = p.id AND cm.deleted_at IS NULL) AS comment_count,
           EXISTS(SELECT 1 FROM tbl_follows f WHERE f.follower_id = $4 AND f.following_id = p.user_id) AS is_following,
            EXISTS(SELECT 1 FROM tbl_follows f2 WHERE f2.follower_id = p.user_id AND f2.following_id = $4) AS is_followed_by,
            EXISTS(SELECT 1 FROM tbl_post_saves s WHERE s.post_id = p.id AND s.user_id = $4) AS is_saved,
            (SELECT COUNT(*) FROM tbl_post_saves ps WHERE ps.post_id = p.id) AS save_count
        FROM tbl_posts p
        JOIN tbl_users u ON u.id = p.user_id
        WHERE p.user_id = $3 AND p.deleted_at IS NULL
        ORDER BY p.created_at DESC
        LIMIT $1 OFFSET $2
    `
    if err := r.db.Select(&posts, query, perPage, offset, targetUserID, currentUserID); err != nil {
        return nil, msg.NewErrorResponse("database_error", err)
    }

    if err := r.attachImages(posts); err != nil {
        return nil, msg.NewErrorResponse("database_error", err)
    }
    if err := r.attachStickers(posts); err != nil {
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
            p.content, p.video_url, p.view_count, p.created_at, p.share_count, p.shared_post_id,
            (SELECT COUNT(*) FROM tbl_posts_reactions r WHERE r.post_id = p.id) AS reaction_count,
            (SELECT reaction_type FROM tbl_posts_reactions r WHERE r.post_id = p.id AND r.user_id = $2) AS my_reaction,
			(SELECT COUNT(*) FROM tbl_posts_comments cm WHERE cm.post_id = p.id AND cm.deleted_at IS NULL) AS comment_count,
			EXISTS(SELECT 1 FROM tbl_follows f WHERE f.follower_id = $2 AND f.following_id = p.user_id) AS is_following,
            EXISTS(SELECT 1 FROM tbl_follows f2 WHERE f2.follower_id = p.user_id AND f2.following_id = $2) AS is_followed_by,
            EXISTS(SELECT 1 FROM tbl_post_saves s WHERE s.post_id = p.id AND s.user_id = $2) AS is_saved,
            (SELECT COUNT(*) FROM tbl_post_saves ps WHERE ps.post_id = p.id) AS save_count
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
    if err := r.attachStickers(posts); err != nil {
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

    if len(req.StickerIds) > 0 {
        for i, sid := range req.StickerIds {
            _, err = tx.Exec(
                `INSERT INTO tbl_post_stickers (post_id, sticker_id, position) VALUES ($1, $2, $3)`,
                newID, sid, i,
            )
            if err != nil {
                return nil, msg.NewErrorResponse("create_post_failed", fmt.Errorf("failed to save sticker: %w", err))
            }
        }
    }

    // ប្រើ err ដែលមានស្រាប់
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

func (r *PostRepoImpl) ShowComments(postID int) ([]Comment, *error_responses.ErrorResponse) {
	msg := error_responses.ErrorResponse{}

	var comments []Comment
	query := `
		SELECT c.id, c.post_id, c.user_id, u.user_name, u.first_name, u.last_name, u.avatar_url,
		       c.parent_id, c.content, c.created_at
		FROM tbl_posts_comments c
		JOIN tbl_users u ON u.id = c.user_id
		WHERE c.post_id = $1 AND c.deleted_at IS NULL
		ORDER BY c.created_at ASC
	`
	if err := r.db.Select(&comments, query, postID); err != nil {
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

// and attaches it as a nested SharedPost field.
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
		if err := r.attachStickers(originalSlice); err != nil {
			return err
		}
		posts[i].SharedPost = &originalSlice[0]
	}
	return nil
}

// attachSharedQuotes 
func (r *PostRepoImpl) attachSharedQuotes(posts []PostFeedItem) error {
	for i := range posts {
		if posts[i].SharedQuoteId == nil {
			continue
		}

		var quote QuoteMini
		query := `
			SELECT
				q.id, q.title, q.content, q.category,
				COALESCE(NULLIF(TRIM(CONCAT(u.first_name, ' ', u.last_name)), ''), u.user_name) AS author_name,
				u.avatar_url AS author_avatar
			FROM tbl_quotes q
			JOIN tbl_users u ON u.id = q.user_id
			WHERE q.id = $1 AND q.deleted_at IS NULL
			LIMIT 1
		`
		if err := r.db.Get(&quote, query, *posts[i].SharedQuoteId); err != nil {
			continue
		}
		posts[i].SharedQuote = &quote
	}
	return nil
}

// attachSharedArticles 
func (r *PostRepoImpl) attachSharedArticles(posts []PostFeedItem) error {
	for i := range posts {
		if posts[i].SharedArticleId == nil {
			continue
		}

		var article ArticleMini
		query := `
			SELECT
				a.id, a.title, a.description, a.cover_image,
				CONCAT_WS(' ', u.first_name, u.last_name) AS author_name,
				u.avatar_url AS author_avatar
			FROM tbl_articles a
			JOIN tbl_users u ON u.id = a.author_id
			WHERE a.id = $1 AND a.deleted_at IS NULL
			LIMIT 1
		`
		if err := r.db.Get(&article, query, *posts[i].SharedArticleId); err != nil {
			continue
		}
		posts[i].SharedArticle = &article
	}
	return nil
}

func (r *PostRepoImpl) IncrementView(postID int) *error_responses.ErrorResponse {
	msg := error_responses.ErrorResponse{}
	_, err := r.db.Exec(`UPDATE tbl_posts SET view_count = view_count + 1 WHERE id = $1`, postID)
	if err != nil {
		return msg.NewErrorResponse("increment_view_failed", fmt.Errorf("failed to increment view: %w", err))
	}
	return nil
}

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

func (r *PostRepoImpl) ShareQuote(quoteID, userID int) (*PostFeedItem, *error_responses.ErrorResponse) {
	msg := error_responses.ErrorResponse{}

	var newID int
	err := r.db.QueryRowx(
		`INSERT INTO tbl_posts (user_id, content, shared_quote_id, created_by, created_at)
		 VALUES ($1, '', $2, $1, NOW()) RETURNING id`,
		userID, quoteID,
	).Scan(&newID)
	if err != nil {
		return nil, msg.NewErrorResponse("share_quote_failed", fmt.Errorf("failed to share quote: %w", err))
	}

	_, err = r.db.Exec(`UPDATE tbl_quotes SET share_count = share_count + 1 WHERE id = $1`, quoteID)
	if err != nil {
		return nil, msg.NewErrorResponse("share_quote_failed", fmt.Errorf("failed to increment quote share count: %w", err))
	}

	return r.ShowOne(newID, userID)
}

func (r *PostRepoImpl) ShareArticle(articleID, userID int) (*PostFeedItem, *error_responses.ErrorResponse) {
	msg := error_responses.ErrorResponse{}

	var newID int
	err := r.db.QueryRowx(
		`INSERT INTO tbl_posts (user_id, content, shared_article_id, created_by, created_at)
		 VALUES ($1, '', $2, $1, NOW()) RETURNING id`,
		userID, articleID,
	).Scan(&newID)
	if err != nil {
		return nil, msg.NewErrorResponse("share_article_failed", fmt.Errorf("failed to share article: %w", err))
	}

	return r.ShowOne(newID, userID)
}

//delete post
func (r *PostRepoImpl) DeletePost(postID, userID int) *error_responses.ErrorResponse {
	msg := error_responses.ErrorResponse{}

	var ownerID int
	if err := r.db.Get(&ownerID, `SELECT user_id FROM tbl_posts WHERE id = $1 AND deleted_at IS NULL`, postID); err != nil {
		return msg.NewErrorResponse("post_not_found", err)
	}
	if ownerID != userID {
		return msg.NewErrorResponse("unauthorized", fmt.Errorf("not the post owner"))
	}

	_, err := r.db.Exec(
		`UPDATE tbl_posts SET deleted_at = NOW(), deleted_by = $1 WHERE id = $2`,
		userID, postID,
	)
	if err != nil {
		return msg.NewErrorResponse("delete_post_failed", fmt.Errorf("failed to delete post: %w", err))
	}
	return nil
}

// UpdatePost — updates content, video, and image set for a post the user owns.
func (r *PostRepoImpl) UpdatePost(postID, userID int, req *UpdatePostRequest) (*PostFeedItem, *error_responses.ErrorResponse) {
	msg := error_responses.ErrorResponse{}

	var ownerID int
	if err := r.db.Get(&ownerID, `SELECT user_id FROM tbl_posts WHERE id = $1 AND deleted_at IS NULL`, postID); err != nil {
		return nil, msg.NewErrorResponse("post_not_found", err)
	}
	if ownerID != userID {
		return nil, msg.NewErrorResponse("unauthorized", fmt.Errorf("not the post owner"))
	}

	tx, err := r.db.Beginx()
	if err != nil {
		return nil, msg.NewErrorResponse("database_error", err)
	}
	defer tx.Rollback()

	_, err = tx.Exec(
		`UPDATE tbl_posts SET content = $1, updated_by = $2, updated_at = NOW() WHERE id = $3`,
		req.Content, userID, postID,
	)
	if err != nil {
		return nil, msg.NewErrorResponse("update_post_failed", fmt.Errorf("failed to update content: %w", err))
	}

	if req.RemoveVideo {
		if _, err = tx.Exec(`UPDATE tbl_posts SET video_url = NULL WHERE id = $1`, postID); err != nil {
			return nil, msg.NewErrorResponse("update_post_failed", fmt.Errorf("failed to remove video: %w", err))
		}
	} else if req.VideoUrl != "" {
		if _, err = tx.Exec(`UPDATE tbl_posts SET video_url = $1 WHERE id = $2`, req.VideoUrl, postID); err != nil {
			return nil, msg.NewErrorResponse("update_post_failed", fmt.Errorf("failed to update video: %w", err))
		}
	}

	if len(req.KeepImages) > 0 {
		query, args, inErr := sqlx.In(`DELETE FROM tbl_post_images WHERE post_id = ? AND image_url NOT IN (?)`, postID, req.KeepImages)
		if inErr != nil {
			return nil, msg.NewErrorResponse("database_error", inErr)
		}
		query = tx.Rebind(query)
		if _, err = tx.Exec(query, args...); err != nil {
			return nil, msg.NewErrorResponse("update_post_failed", fmt.Errorf("failed to remove images: %w", err))
		}
	} else {
		if _, err = tx.Exec(`DELETE FROM tbl_post_images WHERE post_id = $1`, postID); err != nil {
			return nil, msg.NewErrorResponse("update_post_failed", fmt.Errorf("failed to remove images: %w", err))
		}
	}

	var maxPos int
	_ = tx.Get(&maxPos, `SELECT COALESCE(MAX(position), -1) FROM tbl_post_images WHERE post_id = $1`, postID)

	for i, url := range req.ImageUrls {
		if _, err = tx.Exec(
			`INSERT INTO tbl_post_images (post_id, image_url, position) VALUES ($1, $2, $3)`,
			postID, url, maxPos+1+i,
		); err != nil {
			return nil, msg.NewErrorResponse("update_post_failed", fmt.Errorf("failed to add image: %w", err))
		}
	}

	if err = tx.Commit(); err != nil {
		return nil, msg.NewErrorResponse("update_post_failed", err)
	}

	return r.ShowOne(postID, userID)
}

//delete psot byuser
func (r *PostRepoImpl) DeletePostsByUser(targetUserID int) (int64, *error_responses.ErrorResponse) {
	msg := error_responses.ErrorResponse{}

	result, err := r.db.Exec(
		`UPDATE tbl_posts
		 SET deleted_at = NOW(), deleted_by = $1
		 WHERE user_id = $1 AND deleted_at IS NULL`,
		targetUserID,
	)
	if err != nil {
		return 0, msg.NewErrorResponse("delete_posts_failed", fmt.Errorf("failed to delete posts: %w", err))
	}

	affected, err := result.RowsAffected()
	if err != nil {
		return 0, msg.NewErrorResponse("delete_posts_failed", fmt.Errorf("failed to count deleted posts: %w", err))
	}

	return affected, nil
}

// SavePost — insert into tbl_post_saves, ignore if already saved
func (r *PostRepoImpl) SavePost(postID, userID int) *error_responses.ErrorResponse {
	msg := error_responses.ErrorResponse{}
	_, err := r.db.Exec(
		`INSERT INTO tbl_post_saves (post_id, user_id)
		 VALUES ($1, $2)
		 ON CONFLICT (user_id, post_id) DO NOTHING`,
		postID, userID,
	)
	if err != nil {
		return msg.NewErrorResponse("save_post_failed", fmt.Errorf("failed to save post: %w", err))
	}
	return nil
}

// UnsavePost — remove from tbl_post_saves
func (r *PostRepoImpl) UnsavePost(postID, userID int) *error_responses.ErrorResponse {
	msg := error_responses.ErrorResponse{}
	_, err := r.db.Exec(
		`DELETE FROM tbl_post_saves WHERE post_id = $1 AND user_id = $2`,
		postID, userID,
	)
	if err != nil {
		return msg.NewErrorResponse("unsave_post_failed", fmt.Errorf("failed to unsave post: %w", err))
	}
	return nil
}

// ShowSavedPosts — feed of posts the user has saved, newest saved first
func (r *PostRepoImpl) ShowSavedPosts(req PostShowRequest, userID int) (*PostFeedResponse, *error_responses.ErrorResponse) {
	msg := error_responses.ErrorResponse{}

	page := req.PageOption.Page
	perPage := req.PageOption.Perpage
	offset := (page - 1) * perPage

	var total int
	if err := r.db.Get(&total, `SELECT COUNT(*) FROM tbl_post_saves WHERE user_id = $1`, userID); err != nil {
		return nil, msg.NewErrorResponse("database_error", err)
	}

	var posts []PostFeedItem
	query := `
		SELECT
			p.id, p.user_id, u.user_name, u.first_name, u.last_name, u.avatar_url,
			p.content, p.video_url, p.view_count, p.created_at, p.share_count, p.shared_post_id,
			(SELECT COUNT(*) FROM tbl_posts_reactions r WHERE r.post_id = p.id) AS reaction_count,
			(SELECT reaction_type FROM tbl_posts_reactions r WHERE r.post_id = p.id AND r.user_id = $3) AS my_reaction,
			(SELECT COUNT(*) FROM tbl_posts_comments cm WHERE cm.post_id = p.id AND cm.deleted_at IS NULL) AS comment_count,
			EXISTS(SELECT 1 FROM tbl_follows f WHERE f.follower_id = $3 AND f.following_id = p.user_id) AS is_following,
			EXISTS(SELECT 1 FROM tbl_follows f2 WHERE f2.follower_id = p.user_id AND f2.following_id = $3) AS is_followed_by,
			TRUE AS is_saved,
			(SELECT COUNT(*) FROM tbl_post_saves ps WHERE ps.post_id = p.id) AS save_count
		FROM tbl_post_saves s
		JOIN tbl_posts p ON p.id = s.post_id
		JOIN tbl_users u ON u.id = p.user_id
		WHERE s.user_id = $3 AND p.deleted_at IS NULL
		ORDER BY s.created_at DESC
		LIMIT $1 OFFSET $2
	`
	if err := r.db.Select(&posts, query, perPage, offset, userID); err != nil {
		return nil, msg.NewErrorResponse("database_error", err)
	}

	if err := r.attachImages(posts); err != nil {
		return nil, msg.NewErrorResponse("database_error", err)
	}
	if err := r.attachStickers(posts); err != nil {
		return nil, msg.NewErrorResponse("database_error", err)
	}
	if err := r.attachSharedPosts(posts, userID); err != nil {
		return nil, msg.NewErrorResponse("database_error", err)
	}

	return &PostFeedResponse{Posts: posts, Total: total}, nil
}

// ShowPopular — posts from the last 7 days, ranked by weighted engagement score
func (r *PostRepoImpl) ShowPopular(req PostShowRequest, currentUserID int) (*PostFeedResponse, *error_responses.ErrorResponse) {
	msg := error_responses.ErrorResponse{}

	page := req.PageOption.Page
	perPage := req.PageOption.Perpage
	offset := (page - 1) * perPage

	var total int
	if err := r.db.Get(&total,
		`SELECT COUNT(*) FROM tbl_posts WHERE deleted_at IS NULL AND created_at > NOW() - INTERVAL '30 days'`,
	); err != nil {
		return nil, msg.NewErrorResponse("database_error", err)
	}

	var posts []PostFeedItem
	query := `
		SELECT
			p.id, p.user_id, u.user_name, u.first_name, u.last_name, u.avatar_url,
			p.content, p.video_url, p.view_count, p.created_at, p.share_count, p.shared_post_id,
			(SELECT COUNT(*) FROM tbl_posts_reactions r WHERE r.post_id = p.id) AS reaction_count,
			(SELECT reaction_type FROM tbl_posts_reactions r WHERE r.post_id = p.id AND r.user_id = $3) AS my_reaction,
			(SELECT COUNT(*) FROM tbl_posts_comments cm WHERE cm.post_id = p.id AND cm.deleted_at IS NULL) AS comment_count,
			EXISTS(SELECT 1 FROM tbl_follows f WHERE f.follower_id = $3 AND f.following_id = p.user_id) AS is_following,
			EXISTS(SELECT 1 FROM tbl_follows f2 WHERE f2.follower_id = p.user_id AND f2.following_id = $3) AS is_followed_by,
			EXISTS(SELECT 1 FROM tbl_post_saves s WHERE s.post_id = p.id AND s.user_id = $3) AS is_saved,
			(SELECT COUNT(*) FROM tbl_post_saves ps WHERE ps.post_id = p.id) AS save_count
		FROM tbl_posts p
		JOIN tbl_users u ON u.id = p.user_id
		WHERE p.deleted_at IS NULL
		  AND p.created_at > NOW() - INTERVAL '30 days'
		ORDER BY (
			(SELECT COUNT(*) FROM tbl_posts_reactions r WHERE r.post_id = p.id) * 1 +
			(SELECT COUNT(*) FROM tbl_posts_comments cm WHERE cm.post_id = p.id AND cm.deleted_at IS NULL) * 2 +
			p.share_count * 3
		) DESC, p.created_at DESC
		LIMIT $1 OFFSET $2
	`
	if err := r.db.Select(&posts, query, perPage, offset, currentUserID); err != nil {
		return nil, msg.NewErrorResponse("database_error", err)
	}

	if err := r.attachImages(posts); err != nil {
		return nil, msg.NewErrorResponse("database_error", err)
	}
	if err := r.attachStickers(posts); err != nil {
		return nil, msg.NewErrorResponse("database_error", err)
	}
	if err := r.attachSharedPosts(posts, currentUserID); err != nil {
		return nil, msg.NewErrorResponse("database_error", err)
	}

	return &PostFeedResponse{Posts: posts, Total: total}, nil
}

// ShowByHashtag — posts whose content contains the given hashtag (case-insensitive)
func (r *PostRepoImpl) ShowByHashtag(req PostShowRequest, tag string, currentUserID int) (*PostFeedResponse, *error_responses.ErrorResponse) {
	msg := error_responses.ErrorResponse{}

	page := req.PageOption.Page
	perPage := req.PageOption.Perpage
	offset := (page - 1) * perPage
	pattern := "%#" + tag + "%"

	var total int
	if err := r.db.Get(&total,
		`SELECT COUNT(*) FROM tbl_posts WHERE deleted_at IS NULL AND content ILIKE $1`,
		pattern,
	); err != nil {
		return nil, msg.NewErrorResponse("database_error", err)
	}

	var posts []PostFeedItem
	query := `
		SELECT
			p.id, p.user_id, u.user_name, u.first_name, u.last_name, u.avatar_url,
			p.content, p.video_url, p.view_count, p.created_at, p.share_count, p.shared_post_id,
			(SELECT COUNT(*) FROM tbl_posts_reactions r WHERE r.post_id = p.id) AS reaction_count,
			(SELECT reaction_type FROM tbl_posts_reactions r WHERE r.post_id = p.id AND r.user_id = $4) AS my_reaction,
			(SELECT COUNT(*) FROM tbl_posts_comments cm WHERE cm.post_id = p.id AND cm.deleted_at IS NULL) AS comment_count,
			EXISTS(SELECT 1 FROM tbl_follows f WHERE f.follower_id = $4 AND f.following_id = p.user_id) AS is_following,
			EXISTS(SELECT 1 FROM tbl_follows f2 WHERE f2.follower_id = p.user_id AND f2.following_id = $4) AS is_followed_by,
			EXISTS(SELECT 1 FROM tbl_post_saves s WHERE s.post_id = p.id AND s.user_id = $4) AS is_saved,
			(SELECT COUNT(*) FROM tbl_post_saves ps WHERE ps.post_id = p.id) AS save_count
		FROM tbl_posts p
		JOIN tbl_users u ON u.id = p.user_id
		WHERE p.deleted_at IS NULL AND p.content ILIKE $3
		ORDER BY p.created_at DESC
		LIMIT $1 OFFSET $2
	`
	if err := r.db.Select(&posts, query, perPage, offset, pattern, currentUserID); err != nil {
		return nil, msg.NewErrorResponse("database_error", err)
	}

	if err := r.attachImages(posts); err != nil {
		return nil, msg.NewErrorResponse("database_error", err)
	}
	if err := r.attachStickers(posts); err != nil {
		return nil, msg.NewErrorResponse("database_error", err)
	}
	if err := r.attachSharedPosts(posts, currentUserID); err != nil {
		return nil, msg.NewErrorResponse("database_error", err)
	}

	return &PostFeedResponse{Posts: posts, Total: total}, nil
}

// GetPostOwner 
func (r *PostRepoImpl) GetPostOwner(postID int) (int, error) {
	var ownerID int
	err := r.db.Get(&ownerID, `SELECT user_id FROM tbl_posts WHERE id = $1 AND deleted_at IS NULL`, postID)
	return ownerID, err
}