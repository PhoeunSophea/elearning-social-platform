<script setup>
import { ref, computed, onMounted, onBeforeUnmount, nextTick } from 'vue'
import { Vue3Lottie } from 'vue3-lottie'

const heroSlides = [
  {
    id: 1,
    tag: 'FEATURED',
    title: 'Shadow Legends',
    subtitle: 'Epic battles. Legendary heroes. Become a legend!',
    image: '/images/game1.png'
  },
  {
    id: 2,
    tag: 'FEATURED',
    title: 'Ocean Odyssey',
    subtitle: 'Dive into a world beneath the waves.',
    image: '/images/game2.png'
  },
  {
    id: 3,
    tag: 'FEATURED',
    title: 'Sky Raiders',
    subtitle: 'Command your fleet. Rule the skies.',
    image: '/images/game3.png'
  }
]

const promoUpdate = {
  label: 'NEW UPDATE',
  title: 'Racing Master',
  note: 'v2.5 is out now!',
  image: '/images/game4.png'
}

const statBar = [
  { icon: 'controller', animation: '/animations/games.json', value: '35K+', label: 'Games', scale: 1.2},
  { icon: 'players', animation: '/animations/community.json', value: '18M+', label: 'Players', scale: 1.2 },
  { icon: 'genres', animation: '/animations/genre.json', value: '150+', label: 'Genres', scale: 1.8 },
  { icon: 'online', animation: '/animations/time.json', value: '420', label: 'Online Now', scale: 1.2 }
]

const continuePlaying = [
  { id: 1, title: 'Clash Kingdoms', progress: 60, image: '/images/game6.png' },
  { id: 2, title: 'Island Adventure', progress: 35, image: '/images/game10.png' },
  { id: 3, title: 'Space Frontiers', progress: 80, image: '/images/game11.png' },
  { id: 4, title: 'Zombie Survival', progress: 45, image: '/images/game12.png' }
]

const trendingGames = [
  { id: 1, title: 'Call of Arena', genre: 'Action • RPG', rating: 4.8, players: '2.4M', image: 'images/game7.png' },
  { id: 2, title: 'Gods of Olympus', genre: 'RPG • Strategy', rating: 4.7, players: '1.8M', image: 'images/game8.png' },
  { id: 3, title: 'CarX Street', genre: 'Racing • Sport', rating: 4.6, players: '3.1M', image: 'images/game9.png' },
  { id: 4, title: 'Block Puzzle', genre: 'Puzzle • Casual', rating: 4.9, players: '1.2M', image: 'images/game7.png' },
  { id: 5, title: 'Fishing Master', genre: 'Sports • Simulation', rating: 4.7, players: '952K', image: 'images/game13.png' },
]

const newReleases = [
  { id: 1, title: 'Cyber Nexus', genre: 'Action • Sci-Fi', rating: 4.6, image: '/images/game14.png' },
  { id: 2, title: 'Magic Academy', genre: 'RPG • Adventure', rating: 4.8, image: '/images/game15.png' },
  { id: 3, title: 'Merge Planet', genre: 'Puzzle • Casual', rating: 4.7, image: '/images/game16.png' },
  { id: 4, title: 'Ninja Legends', genre: 'Action • Fighting', rating: 4.6, image: '/images/game17.png' },
  { id: 5, title: 'My Farm Life', genre: 'Simulation • Casual', rating: 4.9, image: '/images/game18.png' }
]

const quickAccessItems = [
  { key: 'home', label: 'Home' },
  { key: 'favorites', label: 'Favorites' },
  { key: 'recent', label: 'Recently Played' },
  { key: 'mygames', label: 'My Games' },
  { key: 'achievements', label: 'Achievements' },
  { key: 'rewards', label: 'Rewards' },
  { key: 'settings', label: 'Settings' }
]

const activeQuickAccess = ref('home')

function setQuickAccess(key) {
  activeQuickAccess.value = key
}
// Game modal state
const popoverVisible = ref(false)
const popoverGame = ref(null)

function openPopover(game) {
  popoverGame.value = game
  popoverVisible.value = true
  document.body.style.overflow = 'hidden'
}

function closePopover() {
  popoverVisible.value = false
  popoverGame.value = null
  document.body.style.overflow = ''
}

function onKeydown(e) {
  if (e.key === 'Escape') closePopover()
}

onMounted(() => {
  document.addEventListener('keydown', onKeydown)
})

onBeforeUnmount(() => {
  document.removeEventListener('keydown', onKeydown)
})

//  Hero carousel state
const activeSlide = ref(0)

const currentSlide = computed(() => heroSlides[activeSlide.value])

function goToSlide(index) {
  activeSlide.value = index
}

function prevSlide() {
  activeSlide.value = (activeSlide.value - 1 + heroSlides.length) % heroSlides.length
}

function nextSlide() {
  activeSlide.value = (activeSlide.value + 1) % heroSlides.length
}
</script>

<template>
  <div class="games-page">
    <div class="games-layout">

      <!-- Left sidebar -->
      <aside class="left-col">
        <nav class="quick-access-card">
          <button
            v-for="item in quickAccessItems"
            :key="item.key"
            class="quick-access-item"
            :class="{ active: activeQuickAccess === item.key }"
            @click="setQuickAccess(item.key)"
          >
            <span class="quick-access-icon">
              <svg v-if="item.key === 'home'" xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M3 9l9-7 9 7v11a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"/><polyline points="9 22 9 12 15 12 15 22"/></svg>
              <svg v-else-if="item.key === 'favorites'" xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M2 9.5a5.5 5.5 0 0 1 9.591-3.676.56.56 0 0 0 .818 0A5.49 5.49 0 0 1 22 9.5c0 2.29-1.5 4-3 5.5l-5.492 5.313a2 2 0 0 1-3 .019L5 15c-1.5-1.5-3-3.2-3-5.5"/></svg>
              <svg v-else-if="item.key === 'recent'" xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="10"/><polyline points="12 6 12 12 16 14"/></svg>
              <svg v-else-if="item.key === 'mygames'" xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><line x1="6" y1="12" x2="10" y2="12"/><line x1="8" y1="10" x2="8" y2="14"/><circle cx="16" cy="10" r="1"/><circle cx="18" cy="13" r="1"/><rect x="2" y="6" width="20" height="12" rx="4"/></svg>
              <svg v-else-if="item.key === 'achievements'" xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="8" r="6"/><path d="M8.21 13.89L7 23l5-3 5 3-1.21-9.12"/></svg>
              <svg v-else-if="item.key === 'rewards'" xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><polyline points="20 12 20 22 4 22 4 12"/><rect x="2" y="7" width="20" height="5"/><line x1="12" y1="22" x2="12" y2="7"/><path d="M12 7H7.5a2.5 2.5 0 0 1 0-5C11 2 12 7 12 7z"/><path d="M12 7h4.5a2.5 2.5 0 0 0 0-5C13 2 12 7 12 7z"/></svg>
              <svg v-else xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="3"/><path d="M19.4 15a1.65 1.65 0 0 0 .33 1.82l.06.06a2 2 0 1 1-2.83 2.83l-.06-.06a1.65 1.65 0 0 0-1.82-.33 1.65 1.65 0 0 0-1 1.51V21a2 2 0 0 1-4 0v-.09A1.65 1.65 0 0 0 9 19.4a1.65 1.65 0 0 0-1.82.33l-.06.06a2 2 0 1 1-2.83-2.83l.06-.06a1.65 1.65 0 0 0 .33-1.82 1.65 1.65 0 0 0-1.51-1H3a2 2 0 0 1 0-4h.09A1.65 1.65 0 0 0 4.6 9a1.65 1.65 0 0 0-.33-1.82l-.06-.06a2 2 0 1 1 2.83-2.83l.06.06a1.65 1.65 0 0 0 1.82.33H9a1.65 1.65 0 0 0 1-1.51V3a2 2 0 0 1 4 0v.09a1.65 1.65 0 0 0 1 1.51 1.65 1.65 0 0 0 1.82-.33l.06-.06a2 2 0 1 1 2.83 2.83l-.06.06a1.65 1.65 0 0 0-.33 1.82V9a1.65 1.65 0 0 0 1.51 1H21a2 2 0 0 1 0 4h-.09a1.65 1.65 0 0 0-1.51 1z"/></svg>
            </span>
            {{ item.label }}
          </button>
        </nav>

        <div class="promo-card">
          <div class="promo-icon">
            <ClientOnly>
              <Vue3Lottie
                animationLink="/animations/trophy.json"
                :width="80"
                :height="50"
                :loop="true"
                :autoplay="true"
              />
            </ClientOnly>
          </div>
          <h4>Play &amp; Win</h4>
          <p>Collect points and get awesome rewards!</p>
          <button class="promo-btn">Explore Rewards</button>
        </div>

      </aside>

      <!-- Main content -->
      <main class="center-col">

        <!-- Hero carousel -->
        <div class="hero-row">
          <div class="hero-carousel">
            <div
              class="hero-slide"
              :style="{ backgroundImage: `url(${currentSlide.image})` }"
            >
              <div class="hero-overlay"></div>
              <div class="hero-content">
                <h1 class="hero-title">{{ currentSlide.title }}</h1>
                <p class="hero-subtitle">{{ currentSlide.subtitle }}</p>
                <div class="hero-actions">
                  <button class="play-now-btn">
                    <svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" viewBox="0 0 24 24" fill="currentColor"><path d="M8 5v14l11-7z"/></svg>
                    Play Now
                  </button>
                  <button class="favorite-btn">
                    <svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M2 9.5a5.5 5.5 0 0 1 9.591-3.676.56.56 0 0 0 .818 0A5.49 5.49 0 0 1 22 9.5c0 2.29-1.5 4-3 5.5l-5.492 5.313a2 2 0 0 1-3 .019L5 15c-1.5-1.5-3-3.2-3-5.5"/></svg>
                    Add to Favorites
                  </button>
                </div>
              </div>

              <button class="hero-nav hero-nav-left" @click="prevSlide">
                <svg xmlns="http://www.w3.org/2000/svg" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><polyline points="15 18 9 12 15 6"/></svg>
              </button>
              <button class="hero-nav hero-nav-right" @click="nextSlide">
                <svg xmlns="http://www.w3.org/2000/svg" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><polyline points="9 18 15 12 9 6"/></svg>
              </button>

              <div class="hero-dots">
                <button
                  v-for="(slide, idx) in heroSlides"
                  :key="slide.id"
                  class="hero-dot"
                  :class="{ active: idx === activeSlide }"
                  @click="goToSlide(idx)"
                ></button>
              </div>
            </div>
          </div>

          <div
            class="promo-update-card"
            :style="{ backgroundImage: `url(${promoUpdate.image})` }"
          >
            <div class="promo-update-overlay"></div>
            <div class="promo-update-content">
              <span class="promo-update-label">{{ promoUpdate.label }}</span>
              <h3>{{ promoUpdate.title }}</h3>
              <p>{{ promoUpdate.note }}</p>
              <button class="update-now-btn">Update Now</button>
            </div>
          </div>
        </div>

        <!-- Stats bar -->
        <div class="stats-bar">
         <div v-for="(stat, idx) in statBar" :key="idx" class="stat-block">
            <span class="stat-icon" :class="`stat-icon-${stat.icon}`">
              <span class="stat-icon-scale" :style="{ transform: `scale(${stat.scale})` }">
                <ClientOnly>
                  <Vue3Lottie
                    :animationLink="stat.animation"
                    :width="32"
                    :height="32"
                    :loop="true"
                    :autoplay="true"
                  />
                </ClientOnly>
              </span>
            </span>
            <div class="stat-text">
                <span class="stat-value">{{ stat.value }}</span>
                <span class="stat-label">{{ stat.label }}</span>
            </div>
            </div>
        </div>

        <!-- Continue Playing -->
        <section class="game-section">
          <div class="section-header">
            <h3>▶ Continue Playing</h3>
            <a href="#" class="view-all-link">View All</a>
          </div>
          <div class="continue-grid">
            <div v-for="game in continuePlaying" :key="game.id" class="continue-card">
              <div class="continue-thumb" :style="{ backgroundImage: `url(${game.image})` }"></div>
              <div class="continue-footer">
                <div class="continue-info">
                  <span class="continue-title">{{ game.title }}</span>
                  <div class="progress-track">
                    <div class="progress-fill" :style="{ width: game.progress + '%' }"></div>
                  </div>
                </div>
                  <button class="continue-play-btn" @click="openPopover(game, $event)">
                  <svg xmlns="http://www.w3.org/2000/svg" width="14" height="14" viewBox="0 0 24 24" fill="currentColor"><path d="M8 5v14l11-7z"/></svg>
                </button>
              </div>
            </div>
          </div>
        </section>
      <!-- Game Detail Modal -->
        <Transition name="modal-fade">
          <div v-if="popoverVisible" class="popover-backdrop" @click.self="closePopover">
            <div class="play-popover" role="dialog" aria-modal="true">
              <button class="popover-close" @click="closePopover">✕</button>
              <div class="popover-thumb" :style="{ backgroundImage: `url(${popoverGame.image})` }"></div>
              <div class="popover-body">
                <h4 class="popover-title">{{ popoverGame.title }}</h4>
                <p class="popover-genre">{{ popoverGame.genre || popoverGame.label || '' }}</p>
                <div v-if="popoverGame.rating || popoverGame.players" class="popover-stats">
                  <span v-if="popoverGame.rating">⭐ {{ popoverGame.rating }}</span>
                  <span v-if="popoverGame.players">👤 {{ popoverGame.players }}</span>
                </div>
                <div class="popover-actions">
                  <button class="play-primary" @click="closePopover">
                    <svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" viewBox="0 0 24 24" fill="currentColor"><path d="M8 5v14l11-7z"/></svg>
                    Play Now
                  </button>
                  <button class="play-secondary" @click="closePopover">Add to Queue</button>
                </div>
              </div>
            </div>
          </div>
        </Transition>

        <!-- Trending Games -->
        <section class="game-section">
          <div class="section-header">
            <h3>🔥 Trending Games</h3>
            <a href="#" class="view-all-link">View All</a>
          </div>
          <div class="game-grid">
            <div v-for="game in trendingGames" :key="game.id" class="game-card">
              <div class="game-thumb" :style="{ backgroundImage: `url(${game.image})` }">
                <span class="badge badge-trending">TRENDING</span>
                <button class="game-play-btn" @click="openPopover(game, $event)">
                  <svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" viewBox="0 0 24 24" fill="currentColor"><path d="M8 5v14l11-7z"/></svg>
                </button>
              </div>
              <div class="game-info">
                <span class="game-title">{{ game.title }}</span>
                <span class="game-genre">{{ game.genre }}</span>
                <div class="game-meta">
                  <span class="game-rating">⭐ {{ game.rating }}</span>
                  <span class="game-players">👤 {{ game.players }}</span>
                </div>
              </div>
            </div>
          </div>
        </section>

        <!-- New Releases -->
        <section class="game-section">
          <div class="section-header">
            <h3>✨ New Releases</h3>
            <a href="#" class="view-all-link">View All</a>
          </div>
          <div class="game-grid">
            <div v-for="game in newReleases" :key="game.id" class="game-card">
              <div class="game-thumb" :style="{ backgroundImage: `url(${game.image})` }">
                <span class="badge badge-new">NEW</span>
                <button class="game-play-btn" @click="openPopover(game, $event)">
                  <svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" viewBox="0 0 24 24" fill="currentColor"><path d="M8 5v14l11-7z"/></svg>
                </button>
              </div>
              <div class="game-info">
                <span class="game-title">{{ game.title }}</span>
                <span class="game-genre">{{ game.genre }}</span>
                <div class="game-meta">
                  <span class="game-rating">⭐ {{ game.rating }}</span>
                </div>
              </div>
            </div>
          </div>
        </section>
</main>
    </div>

    <!-- Game Detail Modal -->
    <Transition name="modal-fade">
      <div v-if="popoverVisible" class="popover-backdrop" @click.self="closePopover">
        <div class="play-popover" role="dialog" aria-modal="true">
          <button class="popover-close" @click="closePopover">✕</button>
          <div class="popover-thumb" :style="{ backgroundImage: `url(${popoverGame.image})` }"></div>
          <div class="popover-body">
            <h4 class="popover-title">{{ popoverGame.title }}</h4>
            <p class="popover-genre">{{ popoverGame.genre || popoverGame.label || '' }}</p>
            <div v-if="popoverGame.rating || popoverGame.players" class="popover-stats">
              <span v-if="popoverGame.rating">⭐ {{ popoverGame.rating }}</span>
              <span v-if="popoverGame.players">👤 {{ popoverGame.players }}</span>
            </div>
            <div class="popover-actions">
              <button class="play-primary" @click="closePopover">
                <svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" viewBox="0 0 24 24" fill="currentColor"><path d="M8 5v14l11-7z"/></svg>
                Play Now
              </button>
              <button class="play-secondary" @click="closePopover">Add to Queue</button>
            </div>
          </div>
        </div>
      </div>
    </Transition>
  </div>
</template>

<style scoped>
.games-page {
  width: 100%;
  box-sizing: border-box;
}

.games-layout {
  display: grid;
  grid-template-columns: 260px 1fr;
  gap: 24px;
  align-items: start;
  margin-top: 2px;
}

/* Left sidebar */
.left-col {
  display: flex;
  flex-direction: column;
  gap: 16px;
  position: sticky;
  top: 84px;
}

.quick-access-card {
  background: #ffffff;
  border-radius: 18px;
  border: 1px solid #f1f5f9;
  padding: 10px;
  display: flex;
  flex-direction: column;
  gap: 2px;
}

.quick-access-item {
  display: flex;
  align-items: center;
  gap: 12px;
  padding: 11px 14px;
  border-radius: 12px;
  border: none;
  background: none;
  font-size: 14px;
  font-weight: 600;
  color: #475569;
  cursor: pointer;
  text-align: left;
  transition: background 0.15s ease, color 0.15s ease;
}

.quick-access-item:hover {
  background: #f8fafc;
  color: #1e293b;
}

.quick-access-item.active {
  background: linear-gradient(90deg, #2563eb, #3b82f6);
  color: #ffffff;
}

.quick-access-icon {
  display: inline-flex;
  align-items: center;
  justify-content: center;
}

.promo-card {
  background: linear-gradient(160deg, #dbeafe 0%, #bfdbfe 100%);
  border-radius: 18px;
  padding: 20px;
  display: flex;
  flex-direction: column;
  gap: 4px;
}

.promo-icon {
  width: 40px;
  height: 40px;
  margin-bottom: 4px;
}
.promo-card h4 {
  font-size: 16px;
  font-weight: 700;
  color: #1e3a8a;
  margin: 0;
}

.promo-card p {
  font-size: 13px;
  color: #1d4ed8;
  margin: 4px 0 12px 0;
  line-height: 1.5;
}

.promo-btn {
  background: #2563eb;
  color: #ffffff;
  border: none;
  border-radius: 12px;
  padding: 10px;
  font-size: 13px;
  font-weight: 700;
  cursor: pointer;
}

.promo-btn:hover {
  background: #1d4ed8;
}
/* Center column */
.center-col {
  display: flex;
  flex-direction: column;
  gap: 24px;
  min-width: 0;
}

/* Hero */
.hero-row {
  display: grid;
  grid-template-columns: 1fr 280px;
  gap: 16px;
}

.hero-carousel {
  border-radius: 20px;
  overflow: hidden;
  position: relative;
}

.hero-slide {
  position: relative;
  height: 320px;
  background-size: cover;
  background-position: center;
  display: flex;
  align-items: flex-end;
}

.hero-overlay {
  position: absolute;
  inset: 0;
  background: linear-gradient(90deg, rgba(10, 10, 20, 0.85) 0%, rgba(10, 10, 20, 0.35) 55%, rgba(10, 10, 20, 0.1) 100%);
}

.hero-content {
  position: relative;
  padding: 32px;
  max-width: 480px;
}

.hero-tag {
  display: inline-block;
  background: rgba(255, 255, 255, 0.15);
  color: #ffffff;
  font-size: 12px;
  font-weight: 700;
  padding: 5px 12px;
  border-radius: 20px;
  margin-bottom: 12px;
  backdrop-filter: blur(4px);
}

.hero-title {
  font-size: 34px;
  font-weight: 800;
  color: #ffffff;
  margin: 0 0 8px 0;
  letter-spacing: 0.5px;
  text-transform: uppercase;
}

.hero-subtitle {
  font-size: 14px;
  color: #e2e8f0;
  margin: 0 0 20px 0;
  line-height: 1.5;
}

.hero-actions {
  display: flex;
  gap: 10px;
}

.play-now-btn {
  display: flex;
  align-items: center;
  gap: 8px;
  background: #2563eb;
  color: #ffffff;
  border: none;
  border-radius: 12px;
  padding: 11px 20px;
  font-size: 14px;
  font-weight: 700;
  cursor: pointer;
}

.play-now-btn:hover {
  background: #1d4ed8;
}

.favorite-btn {
  display: flex;
  align-items: center;
  gap: 8px;
  background: rgba(255, 255, 255, 0.1);
  border: 1px solid rgba(255, 255, 255, 0.4);
  color: #ffffff;
  border-radius: 12px;
  padding: 11px 20px;
  font-size: 14px;
  font-weight: 600;
  cursor: pointer;
  backdrop-filter: blur(4px);
}

.favorite-btn:hover {
  background: rgba(255, 255, 255, 0.2);
}

.hero-nav {
  position: absolute;
  top: 50%;
  transform: translateY(-50%);
  width: 36px;
  height: 36px;
  border-radius: 50%;
  background: rgba(0, 0, 0, 0.4);
  border: none;
  color: #ffffff;
  display: flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
}

.hero-nav:hover {
  background: rgba(0, 0, 0, 0.6);
}

.hero-nav-left {
  left: 16px;
}

.hero-nav-right {
  right: 16px;
}

.hero-dots {
  position: absolute;
  bottom: 16px;
  left: 50%;
  transform: translateX(-50%);
  display: flex;
  gap: 6px;
}

.hero-dot {
  width: 7px;
  height: 7px;
  border-radius: 50%;
  border: none;
  background: rgba(255, 255, 255, 0.4);
  cursor: pointer;
  padding: 0;
}

.hero-dot.active {
  background: #2563eb;
  width: 20px;
  border-radius: 4px;
}

.promo-update-card {
  position: relative;
  border-radius: 20px;
  background-size: cover;
  background-position: center;
  overflow: hidden;
  min-height: 320px;
  display: flex;
  align-items: flex-end;
}

.promo-update-overlay {
  position: absolute;
  inset: 0;
  background: linear-gradient(180deg, rgba(29, 78, 216, 0.85) 0%, rgba(15, 23, 42, 0.5) 100%);
}

.promo-update-content {
  position: relative;
  padding: 20px;
}

.promo-update-label {
  display: inline-block;
  background: #7c3aed;
  color: #ffffff;
  font-size: 11px;
  font-weight: 700;
  padding: 4px 10px;
  border-radius: 20px;
  margin-bottom: 10px;
}

.promo-update-content h3 {
  color: #ffffff;
  font-size: 22px;
  font-weight: 800;
  margin: 0 0 4px 0;
}

.promo-update-content p {
  color: #e2e8f0;
  font-size: 13px;
  margin: 0 0 14px 0;
}

.update-now-btn {
  background: #ffffff;
  color: #1d4ed8;
  border: none;
  border-radius: 10px;
  padding: 9px 16px;
  font-size: 13px;
  font-weight: 700;
  cursor: pointer;
}

/* Stats bar */
.stats-bar {
  background: #ffffff;
  border-radius: 18px;
  border: 1px solid #f1f5f9;
  padding: 20px 24px;
  display: grid;
  grid-template-columns: repeat(4, 1fr);
}

.stat-block {
  display: flex;
  align-items: center;
  gap: 12px;
  padding: 0 16px;
  border-right: 1px solid #f1f5f9;
}

.stat-block:last-child {
  border-right: none;
}

.stat-icon {
  width: 54px;
  height: 54px;
  display: flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
}

.stat-icon-scale {
  display: inline-flex;
  align-items: center;
  justify-content: center;
}

.stat-icon-controller {  color: #f97316; }
.stat-icon-players {  color: #7c3aed; }
.stat-icon-genres {  color: #16a34a; }
.stat-icon-online { color: #2563eb; }

.stat-text {
  display: flex;
  flex-direction: column;
}

.stat-value {
  font-size: 18px;
  font-weight: 800;
  color: #1e293b;
}

.stat-label {
  font-size: 12px;
  color: #64748b;
}

/* Section header */
.game-section {
  display: flex;
  flex-direction: column;
  gap: 14px;
}

.section-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
}

.section-header h3 {
  font-size: 17px;
  font-weight: 700;
  color: #1e293b;
  margin: 0;
}

.view-all-link {
  font-size: 13px;
  font-weight: 600;
  color: #2563eb;
  text-decoration: none;
}

.view-all-link:hover {
  text-decoration: underline;
}

/* Continue playing */
.continue-grid {
  display: grid;
  grid-template-columns: repeat(4, 1fr);
  gap: 14px;
}

.continue-card {
  background: #ffffff;
  border-radius: 16px;
  border: 1px solid #f1f5f9;
  overflow: hidden;
}

.continue-thumb {
  height: 110px;
  background-size: cover;
  background-position: center;
}

.continue-footer {
  display: flex;
  align-items: center;
  gap: 10px;
  padding: 12px;
}

.continue-info {
  flex: 1;
  min-width: 0;
  display: flex;
  flex-direction: column;
  gap: 6px;
}

.continue-title {
  font-size: 13px;
  font-weight: 700;
  color: #1e293b;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}

.progress-track {
  height: 5px;
  background: #f1f5f9;
  border-radius: 4px;
  overflow: hidden;
}

.progress-fill {
  height: 100%;
  background: #2563eb;
  border-radius: 4px;
}

.continue-play-btn {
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
  flex-shrink: 0;
}

.continue-play-btn:hover {
  background: #1d4ed8;
}

/* Trending / New releases grid */
.game-grid {
  display: grid;
  grid-template-columns: repeat(5, 1fr);
  gap: 14px;
}

.game-card {
  background: #ffffff;
  border-radius: 16px;
  border: 1px solid #f1f5f9;
  overflow: hidden;
}

.game-thumb {
  position: relative;
  height: 130px;
  background-size: cover;
  background-position: center;
}

.badge {
  position: absolute;
  top: 10px;
  left: 10px;
  font-size: 10px;
  font-weight: 800;
  padding: 4px 8px;
  border-radius: 6px;
  letter-spacing: 0.4px;
}

.badge-trending {
  background: #2563eb;
  color: #ffffff;
}

.badge-new {
  background: #1d4ed8;
  color: #ffffff;
}

.game-play-btn {
  position: absolute;
  bottom: 10px;
  right: 10px;
  width: 32px;
  height: 32px;
  border-radius: 50%;
  background: #ffffff;
  color: #1e293b;
  border: none;
  display: flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
}

.game-play-btn:hover {
  background: #f1f5f9;
}

.game-info {
  padding: 12px;
  display: flex;
  flex-direction: column;
  gap: 4px;
}

.game-title {
  font-size: 13px;
  font-weight: 700;
  color: #1e293b;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}

.game-genre {
  font-size: 12px;
  color: #64748b;
}

.game-meta {
  display: flex;
  gap: 10px;
  margin-top: 4px;
  font-size: 12px;
  color: #475569;
}
/* Game detail modal styles */
.popover-backdrop {
  position: fixed;
  inset: 0;
  background: rgba(15, 23, 42, 0.55);
  display: flex;
  align-items: center;
  justify-content: center;
  z-index: 1000;
  padding: 20px;
  overflow-y: auto;
}
.play-popover {
  position: relative;
  background: #ffffff;
  border-radius: 22px;
  box-shadow: 0 24px 60px rgba(2, 6, 23, 0.35);
  overflow: hidden;
  width: 100%;
  max-width: 460px;
}

.popover-thumb {
  width: 100%;
  height: 220px;
  background-size: cover;
  background-position: center;
}

.popover-body {
  display: flex;
  flex-direction: column;
  gap: 8px;
  padding: 22px 24px 26px;
}

.popover-title {
  margin: 0;
  font-size: 22px;
  font-weight: 800;
  color: #0f172a;
}

.popover-genre {
  margin: 0;
  font-size: 14px;
  color: #64748b;
}

.popover-stats {
  display: flex;
  gap: 14px;
  font-size: 13px;
  color: #475569;
  margin-top: 2px;
}

.popover-actions {
  display: flex;
  gap: 10px;
  margin-top: 14px;
}

.play-primary {
  display: flex;
  align-items: center;
  gap: 8px;
  background: linear-gradient(90deg, #2563eb, #3b82f6);
  color: white;
  border: none;
  padding: 12px 20px;
  border-radius: 12px;
  font-size: 14px;
  font-weight: 700;
  cursor: pointer;
}

.play-primary:hover {
  background: #1d4ed8;
}

.play-secondary {
  background: #f1f5f9;
  border: none;
  color: #1e293b;
  padding: 12px 18px;
  border-radius: 12px;
  font-size: 14px;
  font-weight: 700;
  cursor: pointer;
}

.play-secondary:hover {
  background: #e2e8f0;
}

.popover-close {
  position: absolute;
  right: 14px;
  top: 14px;
  width: 32px;
  height: 32px;
  border-radius: 50%;
  border: none;
  background: rgba(15, 23, 42, 0.5);
  color: #ffffff;
  display: flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
  z-index: 2;
}

.popover-close:hover {
  background: rgba(15, 23, 42, 0.75);
}

.modal-fade-enter-active,
.modal-fade-leave-active {
  transition: opacity 0.2s ease;
}

.modal-fade-enter-from,
.modal-fade-leave-to {
  opacity: 0;
}
</style>