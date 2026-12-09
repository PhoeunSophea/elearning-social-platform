<script setup>
import { ref, onMounted, computed } from 'vue'
import { useRoute } from 'vue-router'
import MusicSidebar from '~/components/music/MusicSidebar.vue'
import BottomPlayer from '~/components/music/BottomPlayer.vue'
import { useSongs } from '~/composables/useSongs'

const config = useRuntimeConfig()
function fullUrl(path) {
  if (!path) return ''
  return path.startsWith('http') ? path : `${config.public.apiBase}${path}`
}

const route = useRoute()
const artistName = computed(() => decodeURIComponent(route.params.name))
const artistAvatar = computed(() => route.query.avatar || '')

const activeTab = ref('artists')
const isPlaying = ref(false)
const hasSelectedSong = ref(false)
const currentSong = ref({
  title: '',
  artist: '',
  cover: '/images/default-cover.png',
  audioUrl: '',
  liked: false,
})

const { fetchSongs, incrementPlayCount } = useSongs()
const artistSongs = ref([])
const isLoading = ref(true)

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
  }
}

async function loadArtistSongs() {
  isLoading.value = true
  try {
    const res = await fetchSongs({ perpage: 100 })
    const allSongs = (res.data?.songs || []).map(mapItem)
    artistSongs.value = allSongs.filter(
      (s) => s.artist?.trim().toLowerCase() === artistName.value.trim().toLowerCase()
    )
  } catch (e) {
    console.warn('load artist songs failed:', e)
    artistSongs.value = []
  } finally {
    isLoading.value = false
  }
}

function playSong(song) {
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

function closePlayer() {
  isPlaying.value = false
  hasSelectedSong.value = false
}

onMounted(loadArtistSongs)

</script>

<template>
  <div class="artist-detail-page">
    <div class="artist-detail-shell">
      <MusicSidebar :active-tab="activeTab" @select-tab="tab => (activeTab = tab)" />

      <div class="artist-detail-main">
        <button class="back-btn" @click="navigateTo('/artists')">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="16" height="16">
            <line x1="19" y1="12" x2="5" y2="12" /><polyline points="12 19 5 12 12 5" />
          </svg>
          <span>Back to Artists</span>
        </button>

        <div class="artist-profile">
          <img v-if="artistAvatar" :src="artistAvatar" :alt="artistName" class="profile-avatar-img" />
          <div v-else class="profile-avatar">{{ artistName.charAt(0) }}</div>
          <div class="profile-info">
            <h1>{{ artistName }}</h1>
            <p>{{ artistSongs.length }} songs</p>
          </div>
        </div>

        <div v-if="isLoading" class="empty-state">Loading...</div>
        <div v-else-if="artistSongs.length === 0" class="empty-state">
          No songs found for this artist
        </div>

        <div v-else class="song-list">
          <div
            v-for="(song, i) in artistSongs"
            :key="song.id"
            class="song-row"
            @click="playSong(song)"
          >
            <span class="song-rank">{{ i + 1 }}</span>
            <img :src="song.cover" :alt="song.title" class="song-cover" />
            <div class="song-info">
              <div class="song-title">{{ song.title }}</div>
              <div class="song-artist">{{ song.artist }}</div>
            </div>
            <span class="song-duration">{{ song.duration }}</span>
          </div>
        </div>
      </div>
    </div>

    <button
      v-if="hasSelectedSong"
      class="close-player-btn"
      @click="closePlayer"
    >
      <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="14" height="14">
        <line x1="18" y1="6" x2="6" y2="18" /><line x1="6" y1="6" x2="18" y2="18" />
      </svg>
    </button>

    <BottomPlayer
      v-if="hasSelectedSong"
      :song="currentSong"
      :is-playing="isPlaying"
      @toggle-play="togglePlay"
      @like="currentSong.liked = !currentSong.liked"
    />
  </div>
</template>

<style scoped>

.close-player-btn {
  position: fixed;
  bottom: 92px;
  right: 105px;
  width: 24px;
  height: 24px;
  border-radius: 50%;
  background: #0f172a;
  color: #ffffff;
  border: 2px solid #ffffff;
  display: flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
  z-index: 1000;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.25);
}

.artist-detail-page {
  width: 100%;
  box-sizing: border-box;
  display: flex;
  flex-direction: column;
  min-height: 100%;
}

.artist-detail-shell {
  display: grid;
  grid-template-columns: 260px 1fr;
  gap: 24px;
  align-items: start;
  flex: 1;
}

.artist-detail-main {
  display: flex;
  flex-direction: column;
  gap: 20px;
  min-width: 0;
}

.artist-profile {
  display: flex;
  align-items: center;
  gap: 20px;
  padding: 20px 0;
}

.profile-avatar {
  width: 100px;
  height: 100px;
  border-radius: 50%;
  background: #2563eb;
  color: #ffffff;
  font-size: 40px;
  font-weight: 800;
  display: flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
}

.profile-avatar-img {
  width: 100px;
  height: 100px;
  border-radius: 50%;
  object-fit: cover;
  flex-shrink: 0;
}

.profile-info h1 {
  font-size: 28px;
  font-weight: 800;
  color: #0f172a;
  margin: 0 0 4px 0;
}

.profile-info p {
  font-size: 13.5px;
  color: #94a3b8;
  margin: 0;
}

.empty-state {
  text-align: center;
  padding: 60px 0;
  color: #94a3b8;
  font-size: 14px;
}

.song-list {
  background: #ffffff;
  border: 1px solid #f1f5f9;
  border-radius: 18px;
  padding: 4px 16px;
}

.song-row {
  display: flex;
  align-items: center;
  gap: 12px;
  padding: 12px 0;
  border-bottom: 1px solid #f8fafc;
  cursor: pointer;
}

.song-row:last-child {
  border-bottom: none;
}

.song-rank {
  font-size: 13px;
  font-weight: 700;
  color: #60a5fa;
  width: 20px;
}

.song-cover {
  width: 44px;
  height: 44px;
  border-radius: 10px;
  object-fit: cover;
}

.song-info {
  flex: 1;
  min-width: 0;
}

.song-title {
  font-size: 13.5px;
  font-weight: 700;
  color: #0f172a;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}

.song-artist {
  font-size: 12px;
  color: #94a3b8;
}

.song-duration {
  font-size: 12px;
  color: #94a3b8;
  flex-shrink: 0;
}

/*button back */
.back-btn {
  display: inline-flex;
  align-items: center;
  gap: 8px;
  background: none;
  border: none;
  color: #475569;
  font-size: 13.5px;
  font-weight: 600;
  cursor: pointer;
  padding: 8px 0;
  margin-top: 4px;
}

.back-btn:hover {
  color: #2563eb;
}
</style>