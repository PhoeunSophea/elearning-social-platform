export const useSongs = () => {
  const { apiFetch } = useApi('web')

  const fetchSongs = (params = {}) => apiFetch('/songs', { params })
  const fetchTopSongs = (limit = 5) => apiFetch('/songs/top', { params: { limit } })
  const fetchContinueListening = (limit = 10) => apiFetch('/songs/continue-listening', { params: { limit } })
  const fetchLikedSongs = (limit = 50) => apiFetch('/songs/liked', { params: { limit } })
  const incrementPlayCount = (id) => apiFetch(`/songs/${id}/play`, { method: 'POST' })
  const likeSong = (id) => apiFetch(`/songs/${id}/like`, { method: 'POST' })
  const unlikeSong = (id) => apiFetch(`/songs/${id}/like`, { method: 'DELETE' })

  return { fetchSongs, fetchTopSongs, fetchContinueListening, fetchLikedSongs, incrementPlayCount, likeSong, unlikeSong }
}