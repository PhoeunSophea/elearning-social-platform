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

const activeTab = ref('history')
const isPlaying = ref(false)
const hasSelectedSong = ref(false)
const currentSong = ref({
  title: '',
  artist: '',
  cover: '/images/default-cover.png',
  audioUrl: '',
  liked: false,
})

const { fetchContinueListening, incrementPlayCount } = useSongs()
const historySongs = ref([])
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

async function loadHistory() {
  isLoading.value = true
  try {
    const res = await fetchContinueListening(50)
    historySongs.value = (res.data || []).map(mapItem)
  } catch (e) {
    console.warn('load history failed:', e)
    historySongs.value = []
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

onMounted(loadHistory)
</script>

<template>
  <div class="history-page">
    <div class="history-shell">
      <MusicSidebar :active-tab="activeTab" @select-tab="tab => (activeTab = tab)" />

      <div class="history-main">
        <div class="page-header">
          <h1>History</h1>
           <p>All the songs you've listened to</p>
        </div>

        <div v-if="isLoading" class="empty-state">កំពុងផ្ទុក...</div>
        <div v-else-if="historySongs.length === 0" class="empty-state">
           You haven't listened to any songs yet
        </div>

        <div v-else class="history-list">
          <div
            v-for="(song, i) in historySongs"
            :key="song.id"
            class="history-row"
            @click="playSong(song)"
          >
            <span class="history-rank">{{ i + 1 }}</span>
            <img :src="song.cover" :alt="song.title" class="history-cover" />
            <div class="history-info">
              <div class="history-title">{{ song.title }}</div>
              <div class="history-artist">{{ song.artist }}</div>
            </div>
            <span class="history-duration">{{ song.duration }}</span>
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
    />
  </div>
</template>

<style scoped>
.history-page {
  width: 100%;
  box-sizing: border-box;
  display: flex;
  flex-direction: column;
  min-height: 100%;
}

.history-shell {
  display: grid;
  grid-template-columns: 260px 1fr;
  gap: 24px;
  align-items: start;
  flex: 1;
}

.history-main {
  display: flex;
  flex-direction: column;
  gap: 20px;
  min-width: 0;
}

.page-header h1 {
  font-size: 24px;
  font-weight: 800;
  color: #0f172a;
  margin: 0 0 4px 0;
}

.page-header p {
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

.history-list {
  background: #ffffff;
  border: 1px solid #f1f5f9;
  border-radius: 18px;
  padding: 4px 16px;
}

.history-row {
  display: flex;
  align-items: center;
  gap: 12px;
  padding: 12px 0;
  border-bottom: 1px solid #f8fafc;
  cursor: pointer;
}

.history-row:last-child {
  border-bottom: none;
}

.history-rank {
  font-size: 13px;
  font-weight: 700;
  color: #60a5fa;
  width: 20px;
}

.history-cover {
  width: 44px;
  height: 44px;
  border-radius: 10px;
  object-fit: cover;
}

.history-info {
  flex: 1;
  min-width: 0;
}

.history-title {
  font-size: 13.5px;
  font-weight: 700;
  color: #0f172a;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}

.history-artist {
  font-size: 12px;
  color: #94a3b8;
}

.history-duration {
  font-size: 12px;
  color: #94a3b8;
  flex-shrink: 0;
}
</style>