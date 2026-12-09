<script setup>
defineProps({
  playlist: { type: Object, required: true }
})

defineEmits(['play'])
</script>

<template>
  <div class="playlist-card" @click="$emit('play', playlist)">
    <div class="playlist-cover">
      <img :src="playlist.cover" :alt="playlist.name" />
      <button class="playlist-play-btn">
        <svg viewBox="0 0 24 24" fill="currentColor" width="16" height="16">
          <path d="M8 5v14l11-7z" />
        </svg>
      </button>
    </div>
    <div class="playlist-name">{{ playlist.name }}</div>
    <div class="playlist-count">{{ playlist.count }} Songs</div>
  </div>
</template>

<style scoped>
.playlist-card {
  cursor: pointer;
}

.playlist-cover {
  position: relative;
  width: 100%;
  aspect-ratio: 1 / 1;
  border-radius: 16px;
  overflow: hidden;
  margin-bottom: 10px;
}

.playlist-cover img {
  width: 100%;
  height: 100%;
  object-fit: cover;
  display: block;
}

.playlist-play-btn {
  position: absolute;
  top: 10px;
  right: 10px;
  width: 30px;
  height: 30px;
  border-radius: 50%;
  background: rgba(255, 255, 255, 0.9);
  border: none;
  color: #0f172a;
  display: flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
  opacity: 0;
  transform: translateY(-4px);
  transition: opacity 0.15s ease, transform 0.15s ease;
}

.playlist-card:hover .playlist-play-btn {
  opacity: 1;
  transform: translateY(0);
}

.playlist-name {
  font-size: 14px;
  font-weight: 700;
  color: #0f172a;
}

.playlist-count {
  font-size: 12.5px;
  color: #94a3b8;
  margin-top: 2px;
}
</style>