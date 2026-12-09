<script setup>
import { ref } from 'vue'
import MusicSidebar from '~/components/music/MusicSidebar.vue'

const activeTab = ref('artists')

const topArtists = ref([
  { id: 1, name: 'Preap Sovath', listeners: '12.5M', avatar: '/images/art2.png' },
  { id: 2, name: 'Tep Piseth', listeners: '10.2M', avatar: '/images/art1.png' },
  { id: 3, name: 'Sinn Sisamouth', listeners: '8.7M', avatar: '/images/art3.png' },
  { id: 4, name: 'Aok sokunkanha', listeners: '7.1M', avatar: '/images/art4.png' },
  { id: 5, name: 'Mann Vanda', listeners: '6.3M', avatar: '/images/art5.png' },
  { id: 6, name: 'Ny Rathana', listeners: '5.9M', avatar: '/images/art6.png' },
  { id: 7, name: 'Meas Soaphea', listeners: '6.3M', avatar: '/images/art7.png' },
  { id: 8, name: 'G-Deveth', listeners: '5.9M', avatar: '/images/art8.png' },
])

function goToArtist(artist) {
  navigateTo({
    path: `/artists/${encodeURIComponent(artist.name)}`,
    query: { avatar: artist.avatar }
  })
}

</script>

<template>
  <div class="artists-page">
    <div class="artists-shell">
      <MusicSidebar :active-tab="activeTab" @select-tab="tab => (activeTab = tab)" />

      <div class="artists-main">
        <div class="page-header">
          <h1>Artists</h1>
          <p>Browse all artists</p>
        </div>

        <div class="artist-grid">
          <div
            v-for="artist in topArtists"
            :key="artist.id"
            class="artist-card"
            @click="goToArtist(artist)"
          >
            <img :src="artist.avatar" :alt="artist.name" class="artist-avatar" />
            <div class="artist-name">{{ artist.name }}</div>
            <div class="artist-listeners">{{ artist.listeners }} listeners</div>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<style scoped>
.artists-page {
  width: 100%;
  box-sizing: border-box;
  display: flex;
  flex-direction: column;
  min-height: 100%;
}

.artists-shell {
  display: grid;
  grid-template-columns: 260px 1fr;
  gap: 24px;
  align-items: start;
  flex: 1;
}

.artists-main {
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

.artist-grid {
  display: grid;
  grid-template-columns: repeat(4, 1fr);
  gap: 20px;
}

.artist-card {
  background: #ffffff;
  border: 1px solid #f1f5f9;
  border-radius: 16px;
  padding: 20px;
  text-align: center;
  cursor: pointer;
}

.artist-avatar {
  width: 88px;
  height: 88px;
  border-radius: 50%;
  object-fit: cover;
  margin: 0 auto 12px auto;
}

.artist-name {
  font-size: 14px;
  font-weight: 700;
  color: #0f172a;
}

.artist-listeners {
  font-size: 12px;
  color: #94a3b8;
  margin-top: 2px;
}

@media (max-width: 1024px) {
  .artists-shell {
    grid-template-columns: 1fr;
  }
  .artist-grid {
    grid-template-columns: repeat(2, 1fr);
  }
}
</style>