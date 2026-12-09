package song

import (
	"fmt"

	error_responses "elearning-social-platform/api/pkg/responses"
	"elearning-social-platform/api/pkg/share"

	"github.com/jmoiron/sqlx"
)

type SongRepo interface {
	Show(req SongShowRequest, currentUserID int) (*SongFeedResponse, *error_responses.ErrorResponse)
	ShowOne(id int, currentUserID int) (*SongFeedItem, *error_responses.ErrorResponse)
	Create(req *CreateSongRequest, uCtx *share.UserContext) (*SongFeedItem, *error_responses.ErrorResponse)
	Like(songID, userID int) *error_responses.ErrorResponse
	Unlike(songID, userID int) *error_responses.ErrorResponse
	IncrementPlayCount(songID int) *error_responses.ErrorResponse
	TopSongs(limit int, currentUserID int) ([]SongFeedItem, *error_responses.ErrorResponse)
	LikedSongs(userID int, limit int) ([]SongFeedItem, *error_responses.ErrorResponse)
	ContinueListening(userID int, limit int) ([]SongFeedItem, *error_responses.ErrorResponse)
	RecordPlayHistory(userID int, songID int) *error_responses.ErrorResponse
}

type SongRepoImpl struct {
	db *sqlx.DB
}

func NewSongRepoImpl(db *sqlx.DB) *SongRepoImpl {
	return &SongRepoImpl{db: db}
}

func (r *SongRepoImpl) Show(req SongShowRequest, currentUserID int) (*SongFeedResponse, *error_responses.ErrorResponse) {
	msg := error_responses.ErrorResponse{}

	page := req.Page
	perPage := req.Perpage
	offset := (page - 1) * perPage

	// Count total
	countQuery := `SELECT COUNT(*) FROM tbl_songs WHERE deleted_at IS NULL`
	countArgs := []interface{}{}
	if req.Category != "" {
		countQuery += ` AND category = $1`
		countArgs = append(countArgs, req.Category)
	}

	var total int
	if err := r.db.Get(&total, countQuery, countArgs...); err != nil {
		return nil, msg.NewErrorResponse("database_error", err)
	}

	// Sort
	orderBy := "s.play_count DESC, s.created_at DESC"
	if req.Sort == "latest" {
		orderBy = "s.created_at DESC"
	}

	whereCategory := ""
	args := []interface{}{perPage, offset, currentUserID}
	if req.Category != "" {
		whereCategory = " AND s.category = $4"
		args = append(args, req.Category)
	}

	query := fmt.Sprintf(`
		SELECT
			s.id, s.title, s.artist, s.audio_url, s.cover_url,
			s.duration_seconds, s.category, s.play_count, s.created_at,
			(SELECT COUNT(*) FROM tbl_song_likes l WHERE l.song_id = s.id) AS like_count,
			(SELECT EXISTS(SELECT 1 FROM tbl_song_likes l WHERE l.song_id = s.id AND l.user_id = $3)) AS liked
		FROM tbl_songs s
		WHERE s.deleted_at IS NULL%s
		ORDER BY %s
		LIMIT $1 OFFSET $2
	`, whereCategory, orderBy)

	var songs []SongFeedItem
	if err := r.db.Select(&songs, query, args...); err != nil {
		return nil, msg.NewErrorResponse("database_error", err)
	}

	return &SongFeedResponse{Songs: songs, Total: total}, nil
}

func (r *SongRepoImpl) ShowOne(id int, currentUserID int) (*SongFeedItem, *error_responses.ErrorResponse) {
	msg := error_responses.ErrorResponse{}

	var s SongFeedItem
	query := `
		SELECT
			s.id, s.title, s.artist, s.audio_url, s.cover_url,
			s.duration_seconds, s.category, s.play_count, s.created_at,
			(SELECT COUNT(*) FROM tbl_song_likes l WHERE l.song_id = s.id) AS like_count,
			(SELECT EXISTS(SELECT 1 FROM tbl_song_likes l WHERE l.song_id = s.id AND l.user_id = $2)) AS liked
		FROM tbl_songs s
		WHERE s.id = $1 AND s.deleted_at IS NULL
		LIMIT 1
	`
	if err := r.db.Get(&s, query, id, currentUserID); err != nil {
		return nil, msg.NewErrorResponse("song_not_found", err)
	}
	return &s, nil
}

func (r *SongRepoImpl) Create(req *CreateSongRequest, uCtx *share.UserContext) (*SongFeedItem, *error_responses.ErrorResponse) {
	msg := error_responses.ErrorResponse{}

	var newID int
	err := r.db.QueryRowx(
		`INSERT INTO tbl_songs (title, artist, audio_url, cover_url, duration_seconds, category, created_by, created_at)
		 VALUES ($1, $2, $3, $4, $5, $6, $7, NOW()) RETURNING id`,
		req.Title, req.Artist, req.AudioUrl, req.CoverUrl, req.DurationSeconds, req.Category, uCtx.UserID,
	).Scan(&newID)
	if err != nil {
		return nil, msg.NewErrorResponse("create_song_failed", fmt.Errorf("failed to create song: %w", err))
	}

	return r.ShowOne(newID, int(uCtx.UserID))
}

func (r *SongRepoImpl) Like(songID, userID int) *error_responses.ErrorResponse {
	msg := error_responses.ErrorResponse{}
	_, err := r.db.Exec(
		`INSERT INTO tbl_song_likes (song_id, user_id, created_at)
		 VALUES ($1, $2, NOW())
		 ON CONFLICT (song_id, user_id) DO NOTHING`,
		songID, userID,
	)
	if err != nil {
		return msg.NewErrorResponse("like_failed", fmt.Errorf("failed to like song: %w", err))
	}
	return nil
}

func (r *SongRepoImpl) Unlike(songID, userID int) *error_responses.ErrorResponse {
	msg := error_responses.ErrorResponse{}
	_, err := r.db.Exec(
		`DELETE FROM tbl_song_likes WHERE song_id = $1 AND user_id = $2`,
		songID, userID,
	)
	if err != nil {
		return msg.NewErrorResponse("unlike_failed", fmt.Errorf("failed to unlike song: %w", err))
	}
	return nil
}

func (r *SongRepoImpl) IncrementPlayCount(songID int) *error_responses.ErrorResponse {
	msg := error_responses.ErrorResponse{}
	_, err := r.db.Exec(`UPDATE tbl_songs SET play_count = play_count + 1 WHERE id = $1`, songID)
	if err != nil {
		return msg.NewErrorResponse("increment_play_count_failed", fmt.Errorf("failed to increment play count: %w", err))
	}
	return nil
}

func (r *SongRepoImpl) TopSongs(limit int, currentUserID int) ([]SongFeedItem, *error_responses.ErrorResponse) {
	msg := error_responses.ErrorResponse{}

	query := `
		SELECT
			s.id, s.title, s.artist, s.audio_url, s.cover_url,
			s.duration_seconds, s.category, s.play_count, s.created_at,
			(SELECT COUNT(*) FROM tbl_song_likes l WHERE l.song_id = s.id) AS like_count,
			(SELECT EXISTS(SELECT 1 FROM tbl_song_likes l WHERE l.song_id = s.id AND l.user_id = $2)) AS liked
		FROM tbl_songs s
		WHERE s.deleted_at IS NULL
		ORDER BY s.play_count DESC
		LIMIT $1
	`
	var songs []SongFeedItem
	if err := r.db.Select(&songs, query, limit, currentUserID); err != nil {
		return nil, msg.NewErrorResponse("database_error", err)
	}
	return songs, nil
}

func (r *SongRepoImpl) LikedSongs(userID int, limit int) ([]SongFeedItem, *error_responses.ErrorResponse) {
	msg := error_responses.ErrorResponse{}

	query := `
		SELECT
			s.id, s.title, s.artist, s.audio_url, s.cover_url,
			s.duration_seconds, s.category, s.play_count, s.created_at,
			(SELECT COUNT(*) FROM tbl_song_likes l2 WHERE l2.song_id = s.id) AS like_count,
			true AS liked
		FROM tbl_song_likes l
		JOIN tbl_songs s ON s.id = l.song_id
		WHERE l.user_id = $1 AND s.deleted_at IS NULL
		ORDER BY l.created_at DESC
		LIMIT $2
	`
	var songs []SongFeedItem
	if err := r.db.Select(&songs, query, userID, limit); err != nil {
		return nil, msg.NewErrorResponse("database_error", err)
	}
	return songs, nil
}

func (r *SongRepoImpl) ContinueListening(userID int, limit int) ([]SongFeedItem, *error_responses.ErrorResponse) {
	msg := error_responses.ErrorResponse{}

	query := `
		SELECT
			s.id, s.title, s.artist, s.audio_url, s.cover_url,
			s.duration_seconds, s.category, s.play_count, s.created_at,
			(SELECT COUNT(*) FROM tbl_song_likes l WHERE l.song_id = s.id) AS like_count,
			(SELECT EXISTS(SELECT 1 FROM tbl_song_likes l WHERE l.song_id = s.id AND l.user_id = $1)) AS liked
		FROM tbl_song_play_history h
		JOIN tbl_songs s ON s.id = h.song_id
		WHERE h.user_id = $1 AND s.deleted_at IS NULL
		ORDER BY h.played_at DESC
		LIMIT $2
	`
	var songs []SongFeedItem
	if err := r.db.Select(&songs, query, userID, limit); err != nil {
		return nil, msg.NewErrorResponse("database_error", err)
	}
	return songs, nil
}

func (r *SongRepoImpl) RecordPlayHistory(userID int, songID int) *error_responses.ErrorResponse {
	msg := error_responses.ErrorResponse{}
	_, err := r.db.Exec(
		`INSERT INTO tbl_song_play_history (user_id, song_id, played_at)
		 VALUES ($1, $2, NOW())
		 ON CONFLICT (user_id, song_id) DO UPDATE SET played_at = NOW()`,
		userID, songID,
	)
	if err != nil {
		return msg.NewErrorResponse("record_play_history_failed", fmt.Errorf("failed to record play history: %w", err))
	}
	return nil
}