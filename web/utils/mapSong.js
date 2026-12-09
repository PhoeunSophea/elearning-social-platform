// utils/mapSong.js
const config = useRuntimeConfig() 

function toFullUrl(path) {
  if (!path) return ''
  if (path.startsWith('http')) return path
  const base = useRuntimeConfig().public.apiBase // e.g. http://127.0.0.1:5000
  return `${base}${path}`
}

export function mapSongHistoryItem(item) {
  const progressPct = item.duration_seconds > 0
    ? Math.round((item.progress_seconds / item.duration_seconds) * 100)
    : 0
  return {
    id: item.id,
    title: item.title,
    artist: item.artist,
    cover: toFullUrl(item.cover_url) || '/images/default-cover.png',
    audioUrl: toFullUrl(item.audio_url),
    progress: progressPct,
    durationSeconds: item.duration_seconds,
    progressSeconds: item.progress_seconds,
    liked: item.liked,
  }
}

export function mapSongFeedItem(item) {
  return {
    id: item.id,
    title: item.title,
    artist: item.artist,
    cover: toFullUrl(item.cover_url) || '/images/default-cover.png',
    audioUrl: toFullUrl(item.audio_url),
    durationSeconds: item.duration_seconds,
    liked: item.liked,
    likeCount: item.like_count,
    playCount: item.play_count,
  }
}