<script setup>
import { Vue3Lottie } from 'vue3-lottie'

defineProps({
  topQuotes: { type: Array, default: () => [] },
  categories: { type: Array, default: () => [] }
})

const emit = defineEmits(['selectCategory', 'notInterested', 'blockUser', 'reportQuote'])
</script>

<template>
  <aside class="quote-sidebar">

    <!-- Top Quotes -->
    <div class="sidebar-card">
      <div class="card-header">
        <div class="card-title">
            <span class="icon-badge trophy">
                <ClientOnly>
                <Vue3Lottie
                    animationLink="https://assets9.lottiefiles.com/packages/lf20_touohxv0.json"
                    :width="34"
                    :height="34"
                    :loop="true"
                    :autoplay="true"
                />
                </ClientOnly>
            </span>
            Top Quotes
            </div>
        <NuxtLink to="/quote/top" class="view-all">View all</NuxtLink>
      </div>

      <div class="top-quote-list">
        <div v-for="(tq, index) in topQuotes" :key="tq.id" class="top-quote-row">
          <span class="rank">{{ index + 1 }}</span>

          <div class="avatar-ring-xs">
                <img :src="tq.avatar" alt="avatar" class="thumb-avatar" />
          </div>

          <p class="tq-text">{{ tq.text }}</p>
          <div class="tq-likes">
            <svg xmlns="http://www.w3.org/2000/svg" width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
              <path d="M20.84 4.61a5.5 5.5 0 0 0-7.78 0L12 5.67l-1.06-1.06a5.5 5.5 0 0 0-7.78 7.78l1.06 1.06L12 21.23l7.78-7.78 1.06-1.06a5.5 5.5 0 0 0 0-7.78z"/>
            </svg>
            {{ tq.likes }}
          </div>
        </div>
      </div>
    </div>

    <!-- Categories -->
    <div class="sidebar-card">
      <div class="card-header">
        <div class="card-title">
            <span class="icon-badge tag">
                <ClientOnly>
                <Vue3Lottie
                    animationLink="/animations/category.json"
                    :width="34"
                    :height="34"
                    :loop="true"
                    :autoplay="true"
                />
                </ClientOnly>
            </span>
            Categories
            </div>
        <NuxtLink to="/quote/categories" class="view-all">View all</NuxtLink>
      </div>

      <div class="category-grid">
        <button
            v-for="cat in categories"
            :key="cat.name"
            class="category-chip"
            @click="emit('selectCategory', cat.name)"
            >
            <span v-if="cat.animation" class="chip-lottie">
                <ClientOnly>
                <Vue3Lottie
                    :animationLink="cat.animation"
                    :width="34"
                    :height="30"
                    :loop="true"
                    :autoplay="true"
                />
                </ClientOnly>
            </span>
            <span v-else class="chip-emoji">{{ cat.emoji }}</span>
            <span class="chip-label">{{ cat.name }}</span>
            </button>
      </div>
    </div>

  
    
  </aside>
</template>

<style scoped>
.quote-sidebar {
  display: flex;
  flex-direction: column;
  gap: 16px;
}

.sidebar-card {
  background: #ffffff;
  border: 1px solid #f1f5f9;
  border-radius: 18px;
  padding: 18px;
}

.card-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  margin-bottom: 16px;
}

.card-title {
  display: flex;
  align-items: center;
  gap: 10px;
  font-size: 15px;
  font-weight: 700;
  color: #0f172a;
}

.icon-badge {
  width: 32px;
  height: 32px;
  border-radius: 10px;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 16px;
  flex-shrink: 0;
}



.view-all {
  font-size: 13px;
  font-weight: 600;
  color: #2563eb;
  text-decoration: none;
}

.view-all:hover {
  text-decoration: underline;
}

/* Top Quotes */
.top-quote-list {
  display: flex;
  flex-direction: column;
  gap: 16px;
}

.top-quote-row {
  display: grid;
  grid-template-columns: 20px 48px 1fr auto;
  align-items: center;
  gap: 12px;
}

.rank {
  font-size: 13px;
  font-weight: 700;
  color: #94a3b8;
  text-align: center;
}

.avatar-ring-xs {
  width: 44px;
  height: 44px;
  border-radius: 50%;
  padding: 2px;
  border: 2px solid #2563eb;
  display: flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
}

.thumb-avatar {
  width: 100%;
  height: 100%;
  border-radius: 50%;
  object-fit: cover;
}

.tq-text {
  font-size: 13px;
  font-weight: 600;
  color: #1e293b;
  line-height: 1.4;
  margin: 0;
}

.tq-likes {
  display: flex;
  align-items: center;
  gap: 4px;
  font-size: 12px;
  font-weight: 600;
  color: #64748b;
  white-space: nowrap;
}

/* Categories */
.category-grid {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 10px;
}

.category-chip {
  display: flex;
  align-items: center;
  gap: 8px;
  background: #eff6ff;
  border: 1.5px solid transparent;
  border-radius: 12px;
  padding: 12px 14px;
  font-size: 13px;
  font-weight: 700;
  cursor: pointer;
  transition: all 0.15s ease;
}

.chip-emoji {
  font-size: 15px;
}

.chip-label {
  font-weight: 700;
  color: #2563eb;
}

.category-chip:hover {
  background: #dbeafe;
  border-color: #93c5fd;
  transform: translateY(-1px);
}

.qa-icon {
  width: 34px;
  height: 34px;
  border-radius: 10px;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 16px;
  flex-shrink: 0;
}

.qa-icon.neutral { background: #e2e8f0; }
.qa-icon.danger { background: #fee2e2; }
.qa-icon.warning { background: #fef3c7; }

.qa-title {
  font-size: 13px;
  font-weight: 700;
  color: #0f172a;
}

.qa-desc {
  font-size: 12px;
  color: #94a3b8;
  margin-top: 1px;
}
</style>