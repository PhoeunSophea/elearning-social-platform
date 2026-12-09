<script setup>
defineProps({
  song: { type: Object, required: true },
  index: { type: Number, required: true }
})

defineEmits(['play', 'add'])
</script>

<template>
  <div class="song-row" @dblclick="$emit('play', song)">
    <div class="song-rank">{{ String(index + 1).padStart(2, '0') }}</div>
    <img :src="song.cover" :alt="song.title" class="song-cover" />
    <div class="song-info">
      <div class="song-title">{{ song.title }}</div>
      <div class="song-artist">{{ song.artist }}</div>
    </div>
    <div class="song-duration">{{ song.duration }}</div>
    <button class="song-add-btn" @click.stop="$emit('add', song)">
      <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="16" height="16">
        <line x1="12" y1="5" x2="12" y2="19" />
        <line x1="5" y1="12" x2="19" y2="12" />
      </svg>
    </button>
    <button class="song-more-btn">
      <svg viewBox="0 0 24 24" fill="currentColor" width="16" height="16">
        <circle cx="12" cy="5" r="1.5" /><circle cx="12" cy="12" r="1.5" /><circle cx="12" cy="19" r="1.5" />
      </svg>
    </button>
  </div>
</template>

<style scoped>
.song-row {
  display: flex;
  align-items: center;
  gap: 16px;
  padding: 12px 6px;
  border-bottom: 1px solid #f8fafc;
  cursor: pointer;
  transition: background 0.15s ease;
}

.song-row:last-child {
  border-bottom: none;
}

.song-row:hover {
  background: #faf9ff;
}

.song-rank {
  width: 20px;
  font-size: 13px;
  font-weight: 700;
  color: #a78bfa;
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
  font-size: 14px;
  font-weight: 700;
  color: #0f172a;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}

.song-artist {
  font-size: 12.5px;
  color: #94a3b8;
  margin-top: 2px;
}

.song-duration {
  font-size: 13px;
  color: #94a3b8;
  width: 40px;
  text-align: right;
}

.song-add-btn,
.song-more-btn {
  background: none;
  border: none;
  color: #7c3aed;
  cursor: pointer;
  padding: 6px;
  border-radius: 8px;
  display: flex;
  align-items: center;
  justify-content: center;
}

.song-more-btn {
  color: #94a3b8;
}

.song-add-btn:hover,
.song-more-btn:hover {
  background: #f1f5f9;
}
</style>