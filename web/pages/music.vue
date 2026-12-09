<script setup>
import { ref, onMounted } from 'vue'
import MusicSidebar from '~/components/music/MusicSidebar.vue'
import BottomPlayer from '~/components/music/BottomPlayer.vue'
import { useSongs } from '~/composables/useSongs'

const config = useRuntimeConfig()
function fullUrl(path) {
  if (!path) return ''
  return path.startsWith('http') ? path : `${config.public.apiBase}${path}`
}

const activeTab = ref('discover')
const searchQuery = ref('')
const isPlaying = ref(false)

const { fetchSongs, fetchTopSongs, fetchContinueListening, incrementPlayCount, likeSong, unlikeSong } = useSongs()

/* ---- Static / hardcoded data (kept as fallback, replaced by real data if API succeeds) ---- */

const currentSong = ref({
  title: '',
  artist: '',
  cover: '/images/default-cover.png',
  audioUrl: '',
  liked: false,
})
const hasSelectedSong = ref(false)

const continueListening = ref([
  { id: 1, title: 'ស្មគ្រមួយជិវិត', artist: ' Sinn Sisamouth, Pen Ran,  Ros Sereysothea.', progress: 60, cover: '/images/atw1.png' },
  { id: 2, title: 'អ្នកណាគួរខ្ញុំ', artist: 'Sinn Sisamouth and Ros Sereysothea', progress: 30, cover: '/images/awt5.png' },
  { id: 3, title: 'កម្លោះស្រុកខ្មែរ', artist: 'Vanda & Vanthan', progress: 0, cover: '/images/atw3.png' },
  { id: 4, title: 'អូនបោកចិត្តបង', artist: 'Preap Sovath', progress: 80, cover: '/images/awt4.png' },
])

const topSongs = ref([
  { id: 1, title: 'ជនទី៣', artist: 'Pich Solikah', cover: '/images/ply1.png' },
  { id: 2, title: 'ក្រែងចិត្តសង្សាចាស់', artist: 'Meas Soksophea', cover: '/images/tp1.png' },
  { id: 3, title: 'លួចលាក់ធ្វើអ្វី', artist: 'Ny Ratana', cover: '/images/tp2.png' },
  { id: 4, title: 'ឯកាយូរដែរល្មមរកសង្សារ', artist: 'Tep Piseth', cover: '/images/tp3.png' },
])

const topPlaylists = ref([
  { id: 1, name: 'បទពីដើម', count: 50, listens: '120K', cover: '/images/pl2.png' },
  { id: 2, name: 'បទស្រទន់', count: 35, listens: '98K', cover: '/images/pl6.png' },
  { id: 3, name: 'បទសេរីចាស់', count: 40, listens: '87K', cover: '/images/pl3.png' },
  { id: 3, name: 'បទវណ្ណដា', count: 40, listens: '87K', cover: '/images/pl5.png' },
])

const trendingSongs = ref([
  { id: 1, title: 'អ្នកណាគួរខ្ញុំ', artist: 'Sinn Sisamouth and Ros Sereysothea', duration: '3:20', liked: true, cover: '/images/awt5.png' },
  { id: 2, title: 'អូនបោកចិត្តបង', artist: 'Preap Sovath', duration: '3:32', liked: false, cover: '/images/awt4.png' },
  { id: 3, title: 'ជនទី៣', artist: 'Pich Solikah', duration: '2:33', liked: true, cover: '/images/ply1.png' },
  { id: 4, title: 'ឯកាយូរដែរល្មមរកសង្សារ', artist: 'Tep Piseth', duration: '2:47', liked: false, cover: '/images/tp3.png' },
])

const topArtists = ref([
  { id: 1, name: 'Preap Sovath', listeners: '12.5M', avatar: '/images/art2.png' },
  { id: 2, name: 'Tep Piseth', listeners: '10.2M', avatar: '/images/art1.png' },
  { id: 3, name: 'Sinn Sisamouth', listeners: '8.7M', avatar: '/images/art3.png' },
  { id: 4, name: ' Aok sokunkanha', listeners: '7.1M', avatar: '/images/art4.png' },
  { id: 5, name: 'Mann Vanda', listeners: '6.3M', avatar: '/images/art5.png' },
  { id: 6, name: 'Ny Rathana', listeners: '5.9M', avatar: '/images/art6.png' },
  { id: 7, name: 'Meas Soaphea', listeners: '6.3M', avatar: '/images/art7.png' },
  { id: 8, name: 'G-Deveth', listeners: '5.9M', avatar: '/images/art8.png' },
])

const genres = ['ចម្រៀងចាស់', 'បទស្នេហ៍', 'ចម្រៀងបុរាណ', 'Pop', 'Hip Hop', 'ភ្លេងកម្សាន្ត', 'បទកំសត់', 'ចម្រៀងសម័យ']
const moods = [
  { name: 'Happy', icon: '😊' },
  { name: 'Chill', icon: '☁️' },
  { name: 'Energetic', icon: '⚡' },
  { name: 'Romantic', icon: '❤️' },
  { name: 'Sad', icon: '☔' },
  { name: 'Focus', icon: '🎯' },
]

/* ---- Real API data (overrides static above if fetch succeeds) ---- */

function formatDuration(seconds) {
  if (!seconds && seconds !== 0) return '0:00'
  const m = Math.floor(seconds / 60)
  const s = Math.floor(seconds % 60)
  return `${m}:${s.toString().padStart(2, '0')}`
}


function mapItem(item) {
  return {
    id: item.id,
    title: item.title,
    artist: item.artist,
    cover: fullUrl(item.cover_url) || '/images/default-cover.png',
    audioUrl: fullUrl(item.audio_url),
    liked: item.liked,
    duration: formatDuration(item.duration_seconds),
    progress: item.progress_seconds && item.duration_seconds
      ? Math.round((item.progress_seconds / item.duration_seconds) * 100)
      : 0,
  }
}

async function loadSongs() {
  const results = await Promise.allSettled([
    fetchSongs({ perpage: 20 }),
    fetchTopSongs(4),
    fetchContinueListening(10),
    fetchSongs({ category: 'Trending', perpage: 8 }),
  ])

  const [allResult, topResult, clResult, trendingResult] = results

  const allSongs = allResult.status === 'fulfilled'
    ? (allResult.value.data?.songs || []).map(mapItem)
    : []

  const realTop = topResult.status === 'fulfilled'
    ? (topResult.value.data || []).map(mapItem)
    : []

  const realCL = clResult.status === 'fulfilled'
    ? (clResult.value.data || []).map(mapItem)
    : []

  const realTrending = trendingResult.status === 'fulfilled'
    ? (trendingResult.value.data?.songs || []).map(mapItem)
    : []

  if (clResult.status === 'rejected') {

    console.warn('continue-listening failed (this is OK for now):', clResult.reason)
  }

  //  static data real data
  if (realCL.length > 0) continueListening.value = realCL.slice(0, 4)
  else if (allSongs.length > 0) continueListening.value = allSongs.slice(0, 4)

  if (realTop.length > 0) topSongs.value = realTop
  else if (allSongs.length > 0) topSongs.value = allSongs.slice(0, 5)
  
if (realTrending.length > 0) trendingSongs.value = realTrending
else if (allSongs.length > 0) trendingSongs.value = allSongs.slice(0, 8)

}

function playSong(song) {
  console.log('Clicked song:', song)
  hasSelectedSong.value = true
  currentSong.value = {
    id: song.id,
    title: song.title || 'Unknown title',
    artist: song.artist || 'Unknown artist',
    cover: song.cover || '/images/default-cover.png',
    audioUrl: song.audioUrl || '',
    liked: song.liked || false,
  }
  isPlaying.value = !!song.audioUrl
  if (song.audioUrl) {
    incrementPlayCount(song.id).catch(() => {})
  }
}

function togglePlay() {
  isPlaying.value = !isPlaying.value
}

async function toggleLike(song) {
  const wasLiked = song.liked
  song.liked = !wasLiked  
  try {
    if (wasLiked) {
      await unlikeSong(song.id)
    } else {
      await likeSong(song.id)
    }
  } catch (e) {
    song.liked = wasLiked   
    console.warn('toggle like failed:', e)
  }
}

function closePlayer() {
  isPlaying.value = false
  hasSelectedSong.value = false
}

onMounted(loadSongs)
</script>

<template>
  <div class="music-page">
    <div class="music-shell">

      <MusicSidebar :active-tab="activeTab" @select-tab="tab => (activeTab = tab)" />

      <div class="music-main">

        <!-- Search + user -->
        <div class="topbar">
          <div class="topbar-search">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="16" height="16">
              <circle cx="11" cy="11" r="8" /><line x1="21" y1="21" x2="16.65" y2="16.65" />
            </svg>
            <input v-model="searchQuery" type="text" placeholder="Search for songs, artists, albums..." />
          </div>
          <div class="topbar-actions">
            <button class="notif-btn">
              <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="18" height="18">
                <path d="M18 8a6 6 0 0 0-12 0c0 7-3 9-3 9h18s-3-2-3-9" /><path d="M13.73 21a2 2 0 0 1-3.46 0" />
              </svg>
                <span class="notif-dot"></span>
            </button>
          </div>
        </div>

        <!-- Hero -->
        <div class="hero-banner">
          <img class="hero-bg" src="https://images.unsplash.com/photo-1493225457124-a3eb161ffa5f?w=1200" alt="featured" />
          <div class="hero-overlay"></div>
          <div class="hero-content">
            <span class="hero-badge">Featured Playlist</span>
            <h1>Discover Weekly</h1>
            <p>The best new music, picked for you every week.</p>
            <div class="hero-actions">
              <button class="hero-play-btn">
                <svg viewBox="0 0 24 24" fill="currentColor" width="14" height="14"><path d="M8 5v14l11-7z" /></svg>
                Play Now
              </button>
              <button class="hero-save-btn">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="14" height="14">
                  <path d="M20.84 4.61a5.5 5.5 0 0 0-7.78 0L12 5.67l-1.06-1.06a5.5 5.5 0 0 0-7.78 7.78l1.06 1.06L12 21.23l7.78-7.78 1.06-1.06a5.5 5.5 0 0 0 0-7.78z" />
                </svg>
                Save
              </button>
            </div>
          </div>
          <button class="hero-arrow hero-arrow-left">‹</button>
          <button class="hero-arrow hero-arrow-right">›</button>
        </div>
        <div class="carousel-dots">
          <span class="dot active"></span><span class="dot"></span><span class="dot"></span><span class="dot"></span>
        </div>

        <!-- Single column: all sections stacked full width -->
        <div class="content-grid">

          <!-- Continue Listening -->
          <div class="section">
            <div class="section-header">
              <h2>Continue Listening</h2>
              <a href="#" class="view-all">View all</a>
            </div>
            <div class="cl-grid">

              <div v-for="item in continueListening" :key="item.id" class="cl-card">
                <div class="cl-cover-wrap">
                  <img :src="item.cover" :alt="item.title" class="cl-cover" />
                  <button class="cl-play-btn" @click="playSong(item)">
                    <svg viewBox="0 0 24 24" fill="currentColor" width="14" height="14"><path d="M8 5v14l11-7z" /></svg>
                  </button>
                </div>
                <div class="cl-title">{{ item.title }}</div>
                <div class="cl-artist">{{ item.artist }}</div>
                <div v-if="item.progress > 0" class="cl-progress">
                  <div class="cl-progress-fill" :style="{ width: item.progress + '%' }"></div>
                </div>
              </div>
              
            </div>
          </div>

          <!-- Top Song -->
          <div class="section">
            <div class="section-header">
              <h2>Top Song</h2>
              <a href="#" class="view-all">View all</a>
            </div>
            <div class="cl-grid">

             <div v-for="item in topSongs" :key="item.id" class="cl-card">
              <div class="cl-cover-wrap">
                <img :src="item.cover" :alt="item.title" class="cl-cover" />
                <button class="cl-like-btn" @click.stop="toggleLike(item)">
                  <svg viewBox="0 0 24 24" :fill="item.liked ? '#ef4444' : 'rgba(255,255,255,0.9)'" :stroke="item.liked ? '#ef4444' : '#0f172a'" stroke-width="2" width="14" height="14">
                    <path d="M20.84 4.61a5.5 5.5 0 0 0-7.78 0L12 5.67l-1.06-1.06a5.5 5.5 0 0 0-7.78 7.78l1.06 1.06L12 21.23l7.78-7.78 1.06-1.06a5.5 5.5 0 0 0 0-7.78z" />
                  </svg>
                </button>
                <button class="cl-play-btn" @click="playSong(item)">
                  <svg viewBox="0 0 24 24" fill="currentColor" width="14" height="14"><path d="M8 5v14l11-7z" /></svg>
                </button>
              </div>
              <div class="cl-title">{{ item.title }}</div>
              <div class="cl-artist">{{ item.artist }}</div>
            </div>
              
            </div>
          </div>


          <!-- Top Playlists -->
          <div class="section">
            <div class="section-header">
              <h2>Top Playlists</h2>
              <a href="#" class="view-all">View all</a>
            </div>
            <div class="cl-grid">
              <div v-for="pl in topPlaylists" :key="pl.id" class="cl-card">
                <div class="cl-cover-wrap">
                  <img :src="pl.cover" :alt="pl.name" class="cl-cover" />
                  <button class="cl-play-btn">
                    <svg viewBox="0 0 24 24" fill="currentColor" width="14" height="14"><path d="M8 5v14l11-7z" /></svg>
                  </button>
                </div>
                <div class="cl-title">{{ pl.name }}</div>
                <div class="cl-artist">
                  {{ pl.count }} Songs
                  <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="11" height="11" class="listen-icon">
                    <path d="M20.84 4.61a5.5 5.5 0 0 0-7.78 0L12 5.67l-1.06-1.06a5.5 5.5 0 0 0-7.78 7.78l1.06 1.06L12 21.23l7.78-7.78 1.06-1.06a5.5 5.5 0 0 0 0-7.78z" />
                  </svg>
                  {{ pl.listens }}
                </div>
              </div>
            </div>
          </div>

          <!-- Genres -->
          <div class="section">
            <div class="section-header"><h2>Genres</h2></div>
            <div class="pill-row">
              <span v-for="g in genres" :key="g" class="genre-pill">{{ g }}</span>
            </div>
          </div>

          <!-- Trending Songs -->
          <div class="section">
            <div class="section-header">
              <h2>Trending Songs</h2>
              <a href="#" class="view-all">View all</a>
            </div>
            <div class="trending-list">
              <div
                v-for="(song, i) in trendingSongs"
                :key="song.id"
                class="trending-row"
                style="cursor: pointer"
                @click="playSong(song)"
              >
                <span class="trending-rank">{{ i + 1 }}</span>
                <img :src="song.cover" :alt="song.title" class="trending-cover" />
                <div class="trending-info">
                  <div class="trending-title">{{ song.title }}</div>
                  <div class="trending-artist">{{ song.artist }}</div>
                </div>

                <span class="trending-duration">{{ song.duration }}</span>
                <svg
                  viewBox="0 0 24 24"
                  :fill="song.liked ? '#ef4444' : 'none'"
                  :stroke="song.liked ? '#ef4444' : 'currentColor'"
                  stroke-width="2"
                  width="15"
                  height="15"
                  class="trending-like"
                  style="cursor: pointer"
                  @click.stop="toggleLike(song)"
                >
                  <path d="M20.84 4.61a5.5 5.5 0 0 0-7.78 0L12 5.67l-1.06-1.06a5.5 5.5 0 0 0-7.78 7.78l1.06 1.06L12 21.23l7.78-7.78 1.06-1.06a5.5 5.5 0 0 0 0-7.78z" />
                </svg>

                <button class="trending-more">
                  <svg viewBox="0 0 24 24" fill="currentColor" width="14" height="14">
                    <circle cx="12" cy="5" r="1.5" /><circle cx="12" cy="12" r="1.5" /><circle cx="12" cy="19" r="1.5" />
                  </svg>
                </button>
              </div>
            </div>
          </div>

          <!-- Top Artists -->
          <div class="section">
            <div class="section-header">
              <h2>Top Artists</h2>
              <a href="#" class="view-all">View all</a>
            </div>
            <div class="artist-panel">
              <div class="artist-grid">
              <div v-for="artist in topArtists" :key="artist.id" class="artist-card">
                <div class="artist-avatar-wrap">
                  <img :src="artist.avatar" :alt="artist.name" class="artist-avatar" />
                  <button class="artist-play-btn">
                    <svg viewBox="0 0 24 24" fill="currentColor" width="10" height="10"><path d="M8 5v14l11-7z" /></svg>
                  </button>
                </div>
                <div class="artist-name">{{ artist.name }}</div>
                <div class="artist-listeners">{{ artist.listeners }} listeners</div>
              </div>
            </div>
          </div>        
          </div>
        </div>
      </div>
    </div>

   <BottomPlayer
      v-if="hasSelectedSong"
      :song="currentSong"
      :is-playing="isPlaying"
      @toggle-play="togglePlay"
      @like="currentSong.liked = !currentSong.liked"
      @close="closePlayer"
    />
  </div>
</template>

<style scoped>

.music-page {
  width: 100%;
  box-sizing: border-box;
  display: flex;
  flex-direction: column;
  min-height: 100%;
}

.music-shell {
  display: grid;
  grid-template-columns: 260px 1fr;
  gap: 24px;
  align-items: start;
  flex: 1;
}

.music-main {
  display: flex;
  flex-direction: column;
  gap: 20px;
  min-width: 0;
}

/* ---- Top search bar ---- */
.topbar {
  display: flex;
  align-items: center;
  gap: 20px;
  background: #ffffff;
  border: 1px solid #f1f5f9;
  border-radius: 16px;
  padding: 12px 18px;
}

.topbar-search {
  flex: 1;
  display: flex;
  align-items: center;
  gap: 10px;
  background: #f8fafc;
  border-radius: 12px;
  padding: 10px 16px;
}

.topbar-search svg {
  color: #94a3b8;
  flex-shrink: 0;
}

.topbar-search input {
  border: none;
  background: transparent;
  outline: none;
  font-size: 14px;
  width: 100%;
  color: #0f172a;
}

.topbar-search input::placeholder {
  color: #94a3b8;
}

.topbar-actions {
  display: flex;
  align-items: center;
  gap: 14px;
  flex-shrink: 0;
}

.notif-btn {
  position: relative;
  background: none;
  border: none;
  color: #475569;
  cursor: pointer;
  display: flex;
}

.notif-dot {
  position: absolute;
  top: -1px;
  right: -1px;
  width: 7px;
  height: 7px;
  border-radius: 50%;
  background: #ef4444;
  border: 1.5px solid #ffffff;
}

.user-avatar {
  width: 34px;
  height: 34px;
  border-radius: 50%;
  object-fit: cover;
}

.user-name {
  font-size: 13.5px;
  font-weight: 700;
  color: #0f172a;
}

/* ---- Hero ---- */
.hero-banner {
  position: relative;
  border-radius: 22px;
  overflow: hidden;
  height: 220px;
}

.hero-bg {
  width: 100%;
  height: 100%;
  object-fit: cover;
}

.hero-overlay {
  position: absolute;
  inset: 0;
  background: linear-gradient(90deg, rgba(30, 58, 138, 0.85) 0%, rgba(37, 99, 235, 0.4) 55% transparent 100%);
}

.hero-content {
  position: absolute;
  top: 0;
  left: 0;
  bottom: 0;
  display: flex;
  flex-direction: column;
  justify-content: center;
  padding: 0 40px;
  max-width: 440px;
}

.hero-badge {
  display: inline-block;
  background: rgba(255, 255, 255, 0.18);
  color: #ffffff;
  font-size: 11px;
  font-weight: 700;
  letter-spacing: 0.05em;
  text-transform: uppercase;
  padding: 5px 12px;
  border-radius: 999px;
  margin-bottom: 12px;
  width: fit-content;
}

.hero-content h1 {
  font-size: 30px;
  font-weight: 800;
  color: #ffffff;
  margin: 0 0 8px 0;
}

.hero-content p {
  font-size: 13.5px;
  color: #dbeafe;
  margin: 0 0 18px 0;
}

.hero-actions {
  display: flex;
  gap: 10px;
}

.hero-play-btn {
  display: inline-flex;
  align-items: center;
  gap: 8px;
  background: #ffffff;
  color: #1e3a8a;
  border: none;
  border-radius: 10px;
  padding: 10px 20px;
  font-size: 13.5px;
  font-weight: 700;
  cursor: pointer;
}

.hero-save-btn {
  display: inline-flex;
  align-items: center;
  gap: 8px;
  background: rgba(255, 255, 255, 0.15);
  color: #ffffff;
  border: none;
  border-radius: 10px;
  padding: 10px 20px;
  font-size: 13.5px;
  font-weight: 700;
  cursor: pointer;
}

.hero-arrow {
  position: absolute;
  top: 50%;
  transform: translateY(-50%);
  width: 34px;
  height: 34px;
  border-radius: 50%;
  background: rgba(255, 255, 255, 0.25);
  color: #ffffff;
  border: none;
  font-size: 18px;
  cursor: pointer;
  display: flex;
  align-items: center;
  justify-content: center;
}

.hero-arrow-left { left: 16px; }
.hero-arrow-right { right: 16px; }

.carousel-dots {
  display: flex;
  justify-content: center;
  gap: 6px;
  margin-top: -6px;
}

.dot {
  width: 6px;
  height: 6px;
  border-radius: 50%;
  background: #e2e8f0;
}

.dot.active {
  background: #2563eb;
}

/* ---- Content grid (now single column, full width) ---- */
.content-grid {
  display: flex;
  flex-direction: column;
  gap: 24px;
}

.section-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  margin-bottom: 14px;
}

.section-header h2 {
  font-size: 16px;
  font-weight: 800;
  color: #0f172a;
  margin: 0;
}

.view-all {
  font-size: 12.5px;
  font-weight: 700;
  color: #2563eb;
  text-decoration: none;
}

/* ---- Continue listening / Top playlists cards ---- */
.cl-grid {
  display: grid;
  grid-template-columns: repeat(4, 1fr);
  gap: 16px;
}

.cl-cover-wrap {
  position: relative;
  aspect-ratio: 1 / 1;
  border-radius: 14px;
  overflow: hidden;
  margin-bottom: 8px;
}

.cl-cover {
  width: 100%;
  height: 100%;
  object-fit: cover;
  display: block;
}

.cl-play-btn {
  position: absolute;
  bottom: 8px;
  right: 8px;
  width: 26px;
  height: 26px;
  border-radius: 50%;
  background: rgba(255, 255, 255, 0.9);
  border: none;
  color: #0f172a;
  display: flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
}

.cl-like-btn {
  position: absolute;
  bottom: 8px;
  left: 8px;
  width: 26px;
  height: 26px;
  border-radius: 50%;
  background: rgba(255, 255, 255, 0.9);
  border: none;
  display: flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
}

.cl-title {
  font-size: 13px;
  font-weight: 700;
  color: #0f172a;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}

.cl-artist {
  font-size: 11.5px;
  color: #94a3b8;
  margin-top: 2px;
  display: flex;
  align-items: center;
  gap: 4px;
}

.listen-icon {
  color: #cbd5e1;
  margin-left: 4px;
}

.cl-progress {
  height: 3px;
  background: #f1f5f9;
  border-radius: 3px;
  margin-top: 8px;
  overflow: hidden;
}

.cl-progress-fill {
  height: 100%;
  background: #2563eb;
  border-radius: 3px;
}

/* ---- Pills ---- */
.pill-row {
  display: flex;
  flex-wrap: wrap;
  gap: 10px;
}

.genre-pill {
  background: #2563eb;
  color: #ffffff;
  font-size: 12.5px;
  font-weight: 700;
  padding: 5px 18px;
  border-radius: 999px;
}

.genre-pill:nth-child(2n) { background: #ef4444; }
.genre-pill:nth-child(3n) { background: #f97316; }
.genre-pill:nth-child(4n) { background: #a855f7; }
.genre-pill:nth-child(5n) { background: #2563eb; }
.genre-pill:nth-child(6n) { background: #16a34a; }
.genre-pill:nth-child(7n) { background: #ca8a04; }
.genre-pill:nth-child(8n) { background: #6366f1; }
.genre-pill:nth-child(9n) { background: #0d9488; }

.mood-pill {
  background: #f8fafc;
  color: #334155;
  font-size: 12.5px;
  font-weight: 700;
  padding: 8px 18px;
  border-radius: 999px;
  border: 1px solid #f1f5f9;
}

/* ---- Trending songs ---- */
.trending-list {
  background: #ffffff;
  border: 1px solid #f1f5f9;
  border-radius: 18px;
  padding: 4px 16px;
}

.trending-row {
  display: flex;
  align-items: center;
  gap: 12px;
  padding: 12px 0;
  border-bottom: 1px solid #f8fafc;
}

.trending-row:last-child {
  border-bottom: none;
}

.trending-rank {
  font-size: 13px;
  font-weight: 700;
  color: #60a5fa;
  width: 14px;
}

.trending-cover {
  width: 38px;
  height: 38px;
  border-radius: 10px;
  object-fit: cover;
}

.trending-info {
  flex: 1;
  min-width: 0;
}

.trending-title {
  font-size: 13px;
  font-weight: 700;
  color: #0f172a;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}

.trending-artist {
  font-size: 11.5px;
  color: #94a3b8;
}

.trending-duration {
  font-size: 12px;
  color: #94a3b8;
  flex-shrink: 0;
}

.trending-like {
  flex-shrink: 0;
  color: #94a3b8;
}

.trending-more {
  background: none;
  border: none;
  color: #cbd5e1;
  cursor: pointer;
  display: flex;
  flex-shrink: 0;
}

/* ---- Top artists ---- */
.artist-grid {
  display: flex;
  flex-wrap: wrap;
  gap: 35px;
}

.artist-panel {
  background: #ffffff;
  border: 1px solid #f1f5f9;
  border-radius: 18px;
  padding: 20px;
}
.artist-card {
  text-align: center;
  width: 80px;
}
.artist-avatar-wrap {
  position: relative;
  width: 72px;
  height: 72px;
  margin: 0 auto 8px auto;
}

.artist-avatar {
  width: 100%;
  height: 100%;
  border-radius: 50%;
  object-fit: cover;
}

.artist-play-btn {
  position: absolute;
  bottom: 0;
  right: 0;
  width: 22px;
  height: 22px;
  border-radius: 50%;
 	background: #2563eb;
  color: #ffffff;
  border: 2px solid #ffffff;
  display: flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
}

.artist-name {
  font-size: 12.5px;
  font-weight: 700;
  color: #0f172a;
}

.artist-listeners {
  font-size: 11px;
  color: #94a3b8;
  margin-top: 2px;
}

/* ---- Responsive ---- */
@media (max-width: 1024px) {
  .music-shell {
    grid-template-columns: 1fr;
  }
  .cl-grid {
    grid-template-columns: repeat(2, 1fr);
  }
  .artist-grid {
    grid-template-columns: repeat(3, 1fr);
  }
}
</style>