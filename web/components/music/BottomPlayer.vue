<script setup>
import { ref, watch, computed, onMounted, onBeforeUnmount } from 'vue'

const props = defineProps({
  song: { type: Object, default: null },
  isPlaying: { type: Boolean, default: false }
})

const emit = defineEmits(['toggle-play', 'like', 'close'])

const audioRef = ref(null)
const currentTime = ref(0)
const duration = ref(0)

const progressPercent = computed(() => {
  if (!duration.value) return 0
  return Math.min(100, (currentTime.value / duration.value) * 100)
})

function formatTime(seconds) {
  if (!seconds || isNaN(seconds)) return '0:00'
  const m = Math.floor(seconds / 60)
  const s = Math.floor(seconds % 60)
  return `${m}:${String(s).padStart(2, '0')}`
}


function loadAndPlay(newUrl) {
  if (!audioRef.value || !newUrl) return
  audioRef.value.src = newUrl
  currentTime.value = 0
  audioRef.value.load()
  if (props.isPlaying) {
    audioRef.value.play().catch(() => {})
  }
}

watch(() => props.song?.audioUrl, (newUrl) => {
  loadAndPlay(newUrl)
})

onMounted(() => {
  if (props.song?.audioUrl) {
    loadAndPlay(props.song.audioUrl)
  }
})

// ពេលចុច play/pause ពី music.vue
watch(() => props.isPlaying, (playing) => {
  if (!audioRef.value) return
  if (playing) audioRef.value.play().catch(() => {})
  else audioRef.value.pause()
})

function onLoadedMetadata() {
  duration.value = audioRef.value?.duration || 0
}

function onTimeUpdate() {
  currentTime.value = audioRef.value?.currentTime || 0
}

function seek(e) {
  const track = e.currentTarget
  const rect = track.getBoundingClientRect()
  const ratio = Math.min(1, Math.max(0, (e.clientX - rect.left) / rect.width))
  if (audioRef.value && duration.value) {
    audioRef.value.currentTime = ratio * duration.value
    currentTime.value = audioRef.value.currentTime
  }
}

onBeforeUnmount(() => {
  audioRef.value?.pause()
})
</script>

<template>
  <div class="bottom-player">
    <audio
      ref="audioRef"
      @loadedmetadata="onLoadedMetadata"
      @timeupdate="onTimeUpdate"
    />
   <div class="bp-song">
      <img :src="song?.cover || '/images/default-cover.png'" :alt="song?.title || 'No song'" class="bp-cover" />
      <div class="bp-info">
        <div class="bp-title">{{ song?.title || 'មិនទាន់មានចម្រៀងកំពុងលេង' }}</div>
        <div class="bp-artist">{{ song?.artist || '' }}</div>
      </div>
      <button class="bp-like" :class="{ liked: song?.liked }" @click="$emit('like')">
        <svg viewBox="0 0 24 24" :fill="song?.liked ? '#7c3aed' : 'none'" stroke="currentColor" stroke-width="2" width="16" height="16"> 
          
        </svg>
      </button>
    </div>

    <div class="bp-controls">
      <div class="bp-buttons">
        <button class="bp-icon-btn">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="16" height="16">
            <polyline points="16 3 21 3 21 8" /><line x1="4" y1="20" x2="21" y2="3" />
            <polyline points="21 16 21 21 16 21" /><line x1="15" y1="15" x2="21" y2="21" /><line x1="4" y1="4" x2="9" y2="9" />
          </svg>
        </button>
        <button class="bp-icon-btn">
          <svg viewBox="0 0 24 24" fill="currentColor" width="16" height="16"><path d="M6 6h2v12H6zm3.5 6 8.5 6V6z" /></svg>
        </button>
        <button class="bp-play-btn" @click="$emit('toggle-play')">
          <svg v-if="isPlaying" viewBox="0 0 24 24" fill="currentColor" width="16" height="16"><path d="M6 4h4v16H6zm8 0h4v16h-4z" /></svg>
          <svg v-else viewBox="0 0 24 24" fill="currentColor" width="16" height="16"><path d="M8 5v14l11-7z" /></svg>
        </button>
        <button class="bp-icon-btn">
          <svg viewBox="0 0 24 24" fill="currentColor" width="16" height="16"><path d="M16 6h2v12h-2zM6 6l8.5 6L6 18z" /></svg>
        </button>
      <button class="bp-icon-btn">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="16" height="16">
            <polyline points="17 1 21 5 17 9" /><path d="M3 11V9a4 4 0 0 1 4-4h14" />
            <polyline points="7 23 3 19 7 15" /><path d="M21 13v2a4 4 0 0 1-4 4H3" />
          </svg>
        </button>
        <button class="bp-close-btn" @click="$emit('close')">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="16" height="16">
            <line x1="18" y1="6" x2="6" y2="18" /><line x1="6" y1="6" x2="18" y2="18" />
          </svg>
        </button>
      </div>

     <div class="bp-progress">
        <span class="bp-time">{{ formatTime(currentTime) }}</span>
        <div class="bp-track" @click="seek">
          <div class="bp-fill" :style="{ width: progressPercent + '%' }"></div>
        </div>
        <span class="bp-time">{{ formatTime(duration) }}</span>
      </div>

    </div>

    <div class="bp-right">
      <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="16" height="16" class="bp-volume-icon">
        <polygon points="11 5 6 9 2 9 2 15 6 15 11 19 11 5" /><path d="M15.54 8.46a5 5 0 0 1 0 7.07" />
      </svg>
      <div class="bp-volume-track">
        <div class="bp-volume-fill"></div>
      </div>
      <button class="bp-icon-btn">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="16" height="16">
          <line x1="8" y1="6" x2="21" y2="6" /><line x1="8" y1="12" x2="21" y2="12" /><line x1="8" y1="18" x2="21" y2="18" />
          <line x1="3" y1="6" x2="3.01" y2="6" /><line x1="3" y1="12" x2="3.01" y2="12" /><line x1="3" y1="18" x2="3.01" y2="18" />
        </svg>
      </button>
    </div>
  </div>
</template>

<style scoped>
.bottom-player {
  position: sticky;
  bottom: 16px;
  left: 0;
  right: 0;
  display: grid;
  grid-template-columns: 220px 1fr 220px;
  align-items: center;
  gap: 20px;
  background: #ffffff;
  border: 1px solid #f1f5f9;
  border-radius: 18px;
  padding: 14px 24px;
  margin-top: 16px;
  box-shadow: 0 8px 24px rgba(15, 23, 42, 0.08);
  z-index: 40;
}

.bp-song {
  display: flex;
  align-items: center;
  gap: 12px;
  min-width: 0;
}

.bp-cover {
  width: 44px;
  height: 44px;
  border-radius: 10px;
  object-fit: cover;
  flex-shrink: 0;
}

.bp-info {
  min-width: 0;
}

.bp-title {
  font-size: 13.5px;
  font-weight: 700;
  color: #0f172a;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}

.bp-artist {
  font-size: 12px;
  color: #94a3b8;
}

.bp-like {
  background: none;
  border: none;
  color: #2563eb;
  cursor: pointer;
  flex-shrink: 0;
  display: flex;
}

.bp-controls {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 8px;
}

.bp-buttons {
  display: flex;
  align-items: center;
  gap: 18px;
}

.bp-icon-btn {
  background: none;
  border: none;
  color: #475569;
  cursor: pointer;
  display: flex;
}

.bp-play-btn {
  width: 32px;
  height: 32px;
  border-radius: 50%;
  background: #2563eb;
  color: #ffffff;
  border: none;
  display: flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
}

.bp-close-btn {
  background: none;
  border: none;
  color: #64748b;
  cursor: pointer;
  display: flex;
  align-items: center;
  justify-content: center;
  margin-left: 4px;
}

.bp-close-btn:hover {
  color: #0f172a;
}

.bp-progress {
  display: flex;
  align-items: center;
  gap: 10px;
  width: 100%;
}

.bp-time {
  font-size: 11px;
  color: #94a3b8;
  width: 34px;
  flex-shrink: 0;
}

.bp-time:last-child {
  text-align: right;
}

.bp-track {
  flex: 1;
  height: 4px;
  background: #f1f5f9;
  border-radius: 4px;
  overflow: hidden;
  cursor: pointer;
}

.bp-fill {
  height: 100%;
  background: #2563eb;
  border-radius: 4px;
}

.bp-right {
  display: flex;
  align-items: center;
  justify-content: flex-end;
  gap: 10px;
}

.bp-volume-icon {
  color: #475569;
}

.bp-volume-track {
  width: 80px;
  height: 4px;
  background: #f1f5f9;
  border-radius: 4px;
  overflow: hidden;
}

.bp-volume-fill {
  width: 65%;
  height: 100%;
  background: #2563eb;
  border-radius: 4px;
}
</style>