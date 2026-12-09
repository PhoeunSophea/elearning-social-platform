package article

import (
	"database/sql"
	"database/sql/driver"
	"encoding/json"
	"fmt"
	"strings"
	"time"    

	error_responses "elearning-social-platform/api/pkg/responses"

	"github.com/jmoiron/sqlx"
)

type StringArray []string

func (a *StringArray) Scan(value interface{}) error {
	if value == nil {
		*a = StringArray{}
		return nil
	}
	bytes, ok := value.([]byte)
	if !ok {
		return fmt.Errorf("failed to scan StringArray: unexpected type %T", value)
	}
	return json.Unmarshal(bytes, a)
}

func (a StringArray) Value() (driver.Value, error) {
	if a == nil {
		return "[]", nil
	}
	return json.Marshal(a)
}

// articleRow 
type articleRow struct {
	Id           int         `db:"id"`
	Title        string      `db:"title"`
	Description  *string     `db:"description"`
	Content      string      `db:"content"`
	CoverImage   *string     `db:"cover_image"`
	CategoryId   *int        `db:"category_id"`
	CategoryName *string     `db:"category_name"`
	Tags         StringArray `db:"tags"`
	AuthorId     int         `db:"author_id"`
	AuthorName   *string     `db:"author_name"`
	AuthorAvatar *string     `db:"author_avatar"`
	ViewCount    int         `db:"view_count"`
	LikeCount    int         `db:"like_count"`
	CreatedAt    interface{} `db:"created_at"`
	UpdatedAt    interface{} `db:"updated_at"`
}

func (r *articleRow) toArticle() Article {
	article := Article{
		Id:           r.Id,
		Title:        r.Title,
		Description:  r.Description,
		Content:      r.Content,
		CoverImage:   r.CoverImage,
		CategoryId:   r.CategoryId,
		CategoryName: r.CategoryName,
		Tags:         []string(r.Tags),
		AuthorId:     r.AuthorId,
		AuthorName:   r.AuthorName,
		AuthorAvatar: r.AuthorAvatar,
		ViewCount:    r.ViewCount,
		LikeCount:    r.LikeCount,
	}

	if t, ok := r.CreatedAt.(time.Time); ok {
		article.CreatedAt = t
	}
	if r.UpdatedAt != nil {
		if t, ok := r.UpdatedAt.(time.Time); ok {
			article.UpdatedAt = &t
		}
	}

	return article
}

type ArticleRepo interface {
	List(req ArticleListRequest, currentUserId int) (*ArticleListResponse, *error_responses.ErrorResponse)
	GetOne(id int) (*Article, *error_responses.ErrorResponse)
	Create(req CreateArticleRequest, authorId int, tags []string) (int, *error_responses.ErrorResponse)
	Update(id int, req UpdateArticleRequest, tags []string) *error_responses.ErrorResponse
	Delete(id int) *error_responses.ErrorResponse
	IncrementView(id int) *error_responses.ErrorResponse
	ToggleSave(userId, articleId int) (bool, *error_responses.ErrorResponse)
	GetCategories() ([]ArticleCategory, *error_responses.ErrorResponse)
	GetAuthorId(articleId int) (int, *error_responses.ErrorResponse)
}

type ArticleRepoImpl struct {
	db *sqlx.DB
}

func NewArticleRepoImpl(db *sqlx.DB) *ArticleRepoImpl {
	return &ArticleRepoImpl{db: db}
}

const baseSelectColumns = `
	a.id, a.title, a.description, a.content, a.cover_image, a.category_id,
	c.name AS category_name, a.tags, a.author_id,
	CONCAT_WS(' ', u.first_name, u.last_name) AS author_name,
	u.avatar_url AS author_avatar,
	a.view_count, a.like_count, a.created_at, a.updated_at
`

//list
func (r *ArticleRepoImpl) List(req ArticleListRequest, currentUserId int) (*ArticleListResponse, *error_responses.ErrorResponse) {
	msg := error_responses.ErrorResponse{}

	var whereClauses []string
	var args []interface{}
	argPos := 1

	whereClauses = append(whereClauses, "a.deleted_at IS NULL")

	if req.CategoryId > 0 {
		whereClauses = append(whereClauses, fmt.Sprintf("a.category_id = $%d", argPos))
		args = append(args, req.CategoryId)
		argPos++
	}

	if req.Search != "" {
		whereClauses = append(whereClauses, fmt.Sprintf("(a.title ILIKE $%d OR a.description ILIKE $%d)", argPos, argPos))
		args = append(args, "%"+req.Search+"%")
		argPos++
	}

	if req.Filter == "following" && currentUserId > 0 {
		whereClauses = append(whereClauses,
			fmt.Sprintf("a.author_id IN (SELECT following_id FROM tbl_follows WHERE follower_id = $%d)", argPos))
		args = append(args, currentUserId)
		argPos++
	}

	whereSQL := strings.Join(whereClauses, " AND ")

	orderSQL := "a.created_at DESC" // latest / following default
	if req.Filter == "popular" {
		orderSQL = "a.view_count DESC, a.created_at DESC"
	}

	var total int
	countQuery := fmt.Sprintf(`SELECT COUNT(*) FROM tbl_articles a WHERE %s`, whereSQL)
	if err := r.db.Get(&total, countQuery, args...); err != nil {
		return nil, msg.NewErrorResponse("database_error", err)
	}

	offset := (req.Page - 1) * req.PerPage
	query := fmt.Sprintf(`
		SELECT %s
		FROM tbl_articles a
		LEFT JOIN tbl_article_categories c ON c.id = a.category_id
		LEFT JOIN tbl_users u ON u.id = a.author_id
		WHERE %s
		ORDER BY %s
		LIMIT $%d OFFSET $%d
	`, baseSelectColumns, whereSQL, orderSQL, argPos, argPos+1)
	args = append(args, req.PerPage, offset)

	var rows []articleRow
	if err := r.db.Select(&rows, query, args...); err != nil {
		return nil, msg.NewErrorResponse("database_error", err)
	}

	articles := make([]Article, len(rows))
	for i, row := range rows {
		articles[i] = row.toArticle()
	}

	return &ArticleListResponse{Articles: articles, Total: total}, nil
}

//getone
func (r *ArticleRepoImpl) GetOne(id int) (*Article, *error_responses.ErrorResponse) {
	msg := error_responses.ErrorResponse{}

	query := fmt.Sprintf(`
		SELECT %s
		FROM tbl_articles a
		LEFT JOIN tbl_article_categories c ON c.id = a.category_id
		LEFT JOIN tbl_users u ON u.id = a.author_id
		WHERE a.id = $1 AND a.deleted_at IS NULL
		LIMIT 1
	`, baseSelectColumns)

	var row articleRow
	if err := r.db.Get(&row, query, id); err != nil {
		return nil, msg.NewErrorResponse("article_not_found", err)
	}
	article := row.toArticle()
	return &article, nil
}

//create
func (r *ArticleRepoImpl) Create(req CreateArticleRequest, authorId int, tags []string) (int, *error_responses.ErrorResponse) {
	msg := error_responses.ErrorResponse{}

	tagsJSON, err := json.Marshal(tags)
	if err != nil {
		return 0, msg.NewErrorResponse("create_failed", fmt.Errorf("failed to encode tags: %w", err))
	}

	var newID int
	err = r.db.QueryRowx(
		`INSERT INTO tbl_articles (title, description, content, cover_image, category_id, tags, author_id, created_at)
		 VALUES ($1, $2, $3, $4, $5, $6, $7, NOW()) RETURNING id`,
		req.Title, req.Description, req.Content, req.CoverImage, req.CategoryId, tagsJSON, authorId,
	).Scan(&newID)
	if err != nil {
		return 0, msg.NewErrorResponse("create_failed", fmt.Errorf("failed to create article: %w", err))
	}
	return newID, nil
}

//update
func (r *ArticleRepoImpl) Update(id int, req UpdateArticleRequest, tags []string) *error_responses.ErrorResponse {
	msg := error_responses.ErrorResponse{}

	setClauses := []string{"title = $1", "description = $2", "content = $3", "category_id = $4", "updated_at = NOW()"}
	args := []interface{}{req.Title, req.Description, req.Content, req.CategoryId}
	argPos := 5

	if tags != nil {
		tagsJSON, err := json.Marshal(tags)
		if err != nil {
			return msg.NewErrorResponse("update_failed", fmt.Errorf("failed to encode tags: %w", err))
		}
		setClauses = append(setClauses, fmt.Sprintf("tags = $%d", argPos))
		args = append(args, tagsJSON)
		argPos++
	}

	if req.CoverImage != "" {
		setClauses = append(setClauses, fmt.Sprintf("cover_image = $%d", argPos))
		args = append(args, req.CoverImage)
		argPos++
	}

	args = append(args, id)
	query := fmt.Sprintf("UPDATE tbl_articles SET %s WHERE id = $%d", strings.Join(setClauses, ", "), argPos)

	if _, err := r.db.Exec(query, args...); err != nil {
		return msg.NewErrorResponse("update_failed", fmt.Errorf("failed to update article: %w", err))
	}
	return nil
}

//delete
func (r *ArticleRepoImpl) Delete(id int) *error_responses.ErrorResponse {
	msg := error_responses.ErrorResponse{}

	_, err := r.db.Exec(`UPDATE tbl_articles SET deleted_at = NOW() WHERE id = $1`, id)
	if err != nil {
		return msg.NewErrorResponse("delete_failed", fmt.Errorf("failed to delete article: %w", err))
	}
	return nil
}

//increment view
func (r *ArticleRepoImpl) IncrementView(id int) *error_responses.ErrorResponse {
	msg := error_responses.ErrorResponse{}

	_, err := r.db.Exec(`UPDATE tbl_articles SET view_count = view_count + 1 WHERE id = $1`, id)
	if err != nil {
		return msg.NewErrorResponse("increment_view_failed", fmt.Errorf("failed to increment view: %w", err))
	}
	return nil
}

//togglesave: returns the new saved state (true = now saved, false = now unsaved)
func (r *ArticleRepoImpl) ToggleSave(userId, articleId int) (bool, *error_responses.ErrorResponse) {
	msg := error_responses.ErrorResponse{}

	var existingID int
	err := r.db.Get(&existingID,
		`SELECT id FROM tbl_article_saves WHERE user_id = $1 AND article_id = $2`,
		userId, articleId,
	)
	if err == nil {
		// already saved -> remove
		_, err = r.db.Exec(`DELETE FROM tbl_article_saves WHERE id = $1`, existingID)
		if err != nil {
			return false, msg.NewErrorResponse("unsave_failed", fmt.Errorf("failed to unsave article: %w", err))
		}
		return false, nil
	}
	if err != sql.ErrNoRows {
		return false, msg.NewErrorResponse("save_check_failed", fmt.Errorf("failed to check save state: %w", err))
	}

	// not saved -> insert
	_, err = r.db.Exec(
		`INSERT INTO tbl_article_saves (user_id, article_id) VALUES ($1, $2)`,
		userId, articleId,
	)
	if err != nil {
		return false, msg.NewErrorResponse("save_failed", fmt.Errorf("failed to save article: %w", err))
	}
	return true, nil
}

//getcategories
func (r *ArticleRepoImpl) GetCategories() ([]ArticleCategory, *error_responses.ErrorResponse) {
	msg := error_responses.ErrorResponse{}

	var categories []ArticleCategory
	err := r.db.Select(&categories, `SELECT id, name FROM tbl_article_categories ORDER BY id ASC`)
	if err != nil {
		return nil, msg.NewErrorResponse("database_error", err)
	}
	return categories, nil
}

//getauthorid (used by handler to check ownership before update/delete)
func (r *ArticleRepoImpl) GetAuthorId(articleId int) (int, *error_responses.ErrorResponse) {
	msg := error_responses.ErrorResponse{}

	var authorId int
	err := r.db.Get(&authorId, `SELECT author_id FROM tbl_articles WHERE id = $1 AND deleted_at IS NULL`, articleId)
	if err != nil {
		return 0, msg.NewErrorResponse("article_not_found", err)
	}
	return authorId, nil
}