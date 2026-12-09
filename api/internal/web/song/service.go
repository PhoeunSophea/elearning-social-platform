package song

import (
	error_responses "elearning-social-platform/api/pkg/responses"
	"elearning-social-platform/api/pkg/share"
)

type SongService interface {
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

type SongServiceImpl struct {
	Repo SongRepo
}

func NewSongServiceImpl(repo SongRepo) *SongServiceImpl {
	return &SongServiceImpl{Repo: repo}
}

func (s *SongServiceImpl) Show(req SongShowRequest, currentUserID int) (*SongFeedResponse, *error_responses.ErrorResponse) {
	return s.Repo.Show(req, currentUserID)
}

func (s *SongServiceImpl) ShowOne(id int, currentUserID int) (*SongFeedItem, *error_responses.ErrorResponse) {
	return s.Repo.ShowOne(id, currentUserID)
}

func (s *SongServiceImpl) Create(req *CreateSongRequest, uCtx *share.UserContext) (*SongFeedItem, *error_responses.ErrorResponse) {
	return s.Repo.Create(req, uCtx)
}

func (s *SongServiceImpl) Like(songID, userID int) *error_responses.ErrorResponse {
	return s.Repo.Like(songID, userID)
}

func (s *SongServiceImpl) Unlike(songID, userID int) *error_responses.ErrorResponse {
	return s.Repo.Unlike(songID, userID)
}

func (s *SongServiceImpl) IncrementPlayCount(songID int) *error_responses.ErrorResponse {
	return s.Repo.IncrementPlayCount(songID)
}

func (s *SongServiceImpl) TopSongs(limit int, currentUserID int) ([]SongFeedItem, *error_responses.ErrorResponse) {
	return s.Repo.TopSongs(limit, currentUserID)
}

func (s *SongServiceImpl) LikedSongs(userID int, limit int) ([]SongFeedItem, *error_responses.ErrorResponse) {
	return s.Repo.LikedSongs(userID, limit)
}

func (s *SongServiceImpl) ContinueListening(userID int, limit int) ([]SongFeedItem, *error_responses.ErrorResponse) {
	return s.Repo.ContinueListening(userID, limit)
}

func (s *SongServiceImpl) RecordPlayHistory(userID int, songID int) *error_responses.ErrorResponse {
	return s.Repo.RecordPlayHistory(userID, songID)
}