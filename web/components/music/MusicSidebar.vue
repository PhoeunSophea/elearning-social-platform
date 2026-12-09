<script setup>
import { Vue3Lottie } from 'vue3-lottie'

defineProps({
  activeTab: { type: String, default: 'discover' }
})

const emit = defineEmits(['select-tab'])

</script>

<template>
  <div class="music-sidebar">
    <div class="sidebar-brand">
     <span class="brand-icon-wrap">
        <ClientOnly>
          <Vue3Lottie
            animation-link="/animations/music.json"
            :width="42"
            :height="42"
            :loop="true"
            :autoplay="true"
          />
        </ClientOnly>
      </span>
      <span class="brand-text">Music</span>
    </div>

    <div class="sidebar-group-label">Main</div>
    <nav class="sidebar-nav">
      <button class="nav-item" :class="{ active: activeTab === 'discover' }" @click="navigateTo('/music')">
        <svg class="nav-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
          <path d="M3 9.5 12 3l9 6.5V21a1 1 0 0 1-1 1h-5v-7H9v7H4a1 1 0 0 1-1-1Z" />
        </svg>
        <span>Discover</span>
      </button>
      <button class="nav-item" :class="{ active: activeTab === 'favorites' }" @click="navigateTo('/my-music')">
        <svg class="nav-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
          <path d="M20.84 4.61a5.5 5.5 0 0 0-7.78 0L12 5.67l-1.06-1.06a5.5 5.5 0 0 0-7.78 7.78l1.06 1.06L12 21.23l7.78-7.78 1.06-1.06a5.5 5.5 0 0 0 0-7.78z" />
        </svg>
        <span>My Music</span>
      </button>

      <button class="nav-item" :class="{ active: activeTab === 'artists' }" @click="navigateTo('/artists')">
        <svg class="nav-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
          <circle cx="9" cy="8" r="3" /><path d="M3 20a6 6 0 0 1 12 0" />
          <circle cx="18" cy="9" r="2.2" /><path d="M15.5 20a4.5 4.5 0 0 1 7.5-3.4" />
        </svg>
        <span>Artists</span>
      </button>
      <button class="nav-item" :class="{ active: activeTab === 'albums' }" @click="emit('select-tab', 'albums')">
        <svg class="nav-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
          <circle cx="12" cy="12" r="9" /><circle cx="12" cy="12" r="2.5" />
        </svg>
        <span>Albums</span>
      </button>
    </nav>

    <div class="sidebar-group-label">Other</div>
    <nav class="sidebar-nav">
      <button class="nav-item" :class="{ active: activeTab === 'history' }" @click="navigateTo('/history')">
        <svg class="nav-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
          <circle cx="12" cy="12" r="9" /><polyline points="12 7 12 12 16 14" />
        </svg>
        <span>History</span>
      </button>
      <button class="nav-item" :class="{ active: activeTab === 'settings' }" @click="emit('select-tab', 'settings')">
        <svg class="nav-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
          <circle cx="12" cy="12" r="3" />
          <path d="M19.4 15a1.65 1.65 0 0 0 .33 1.82l.06.06a2 2 0 1 1-2.83 2.83l-.06-.06a1.65 1.65 0 0 0-1.82-.33 1.65 1.65 0 0 0-1 1.51V21a2 2 0 0 1-4 0v-.09A1.65 1.65 0 0 0 9 19.4a1.65 1.65 0 0 0-1.82.33l-.06.06a2 2 0 1 1-2.83-2.83l.06-.06a1.65 1.65 0 0 0 .33-1.82 1.65 1.65 0 0 0-1.51-1H3a2 2 0 0 1 0-4h.09A1.65 1.65 0 0 0 4.6 9a1.65 1.65 0 0 0-.33-1.82l-.06-.06a2 2 0 1 1 2.83-2.83l.06.06a1.65 1.65 0 0 0 1.82.33H9a1.65 1.65 0 0 0 1-1.51V3a2 2 0 0 1 4 0v.09a1.65 1.65 0 0 0 1 1.51 1.65 1.65 0 0 0 1.82-.33l.06-.06a2 2 0 1 1 2.83 2.83l-.06.06a1.65 1.65 0 0 0-.33 1.82V9a1.65 1.65 0 0 0 1.51 1H21a2 2 0 0 1 0 4h-.09a1.65 1.65 0 0 0-1.51 1z" />
        </svg>
        <span>Settings</span>
      </button>
    </nav>

    <div class="premium-card">
      <div class="premium-icon">👑</div>
      <div class="premium-title">Upgrade to Premium</div>
      <div class="premium-text">Enjoy ad-free music and more benefits.</div>
      <button class="premium-btn">Upgrade Now</button>
    </div>
  </div>
</template>

<style scoped>
.music-sidebar {
  display: flex;
  flex-direction: column;
  gap: 4px;
  background: #ffffff;
  border: 1px solid #f1f5f9;
  border-radius: 20px;
  padding: 20px 16px;
  position: sticky;
  top: 24px;
}

.sidebar-brand {
  display: flex;
  align-items: flex-end;
  gap: 4px;
  font-size: 18px;
  font-weight: 800;
  color: #0f172a;
  padding: 4px 10px 16px 10px;
  margin-left: -6px;
}

.brand-icon-wrap {
  width: 42px;
  height: 42px;
  flex-shrink: 0;
  display: inline-flex;
  align-items: flex-end;
  justify-content: center;
  overflow: hidden;
  margin-bottom: -2px;
}
.brand-text {
  flex-shrink: 0;
  padding-bottom: 4px;
}

.sidebar-brand svg {
  color: #7c3aed;
}

.sidebar-group-label {
  font-size: 11px;
  font-weight: 700;
  letter-spacing: 0.05em;
  text-transform: uppercase;
  color: #94a3b8;
  padding: 12px 10px 6px 10px;
  display: flex;
  align-items: center;
  justify-content: space-between;
}

.add-playlist-btn {
  background: none;
  border: none;
  color: #94a3b8;
  cursor: pointer;
  display: flex;
}

.sidebar-nav {
  display: flex;
  flex-direction: column;
  gap: 2px;
}

.nav-item {
  display: flex;
  align-items: center;
  gap: 12px;
  background: none;
  border: none;
  text-align: left;
  padding: 10px 10px;
  border-radius: 10px;
  font-size: 13.5px;
  font-weight: 600;
  color: #475569;
  cursor: pointer;
  transition: background 0.15s ease, color 0.15s ease;
}

.nav-item:hover {
  background: #f8fafc;
}

.nav-item.active {
  background: #eff6ff;
  color: #2563eb;
}

.nav-icon {
  width: 18px;
  height: 18px;
  flex-shrink: 0;
}

.playlist-item {
  font-weight: 500;
}

.playlist-dot {
  width: 10px;
  height: 10px;
  border-radius: 3px;
  flex-shrink: 0;
}

.premium-card {
  margin-top: 16px;
  background: linear-gradient(135deg, #eff6ff, #dbeafe);
  border-radius: 16px;
  padding: 18px;
}

.premium-icon {
  font-size: 20px;
  margin-bottom: 8px;
}

.premium-title {
  font-size: 14px;
  font-weight: 800;
  color: #1e3a8a;
  margin-bottom: 4px;
}

.premium-text {
  font-size: 12px;
  color: #1d4ed8;
  line-height: 1.5;
  margin-bottom: 14px;
}

.premium-btn {
  width: 100%;
  background: #2563eb;
  color: #ffffff;
  border: none;
  border-radius: 10px;
  padding: 10px 0;
  font-size: 13px;
  font-weight: 700;
  cursor: pointer;
}
</style>