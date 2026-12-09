<script setup>
import { ref, computed, onMounted } from 'vue'

const { articles, fetchArticles } = useArticles()

onMounted(() => {
  fetchArticles()
})

const showCreateModal = ref(false)
function openCreateModal() {
  showCreateModal.value = true
}

function onArticleCreated(article) {
  if (article) {
    articles.value.unshift(article)
  }
  showCreateModal.value = false
}

function stripHtml(html) {
  if (!html) return ''
  if (typeof document === 'undefined') return html
  const tmp = document.createElement('div')
  tmp.innerHTML = html
  return tmp.textContent || tmp.innerText || ''
}

const categoryDefs = [
  { key: 'following', label: 'Following', icon: 'heart' },
  { key: 'general', label: 'General Post', icon: 'layers' },
  { key: 'code', label: 'Code Life', icon: 'code' },
  { key: 'reads', label: 'Read', icon: 'bookmark' },
  { key: 'ranking', label: 'Ranking List', icon: 'trophy' }
]

function countFor(key) {
  if (key === 'general') return articles.value.length
  if (key === 'following') return articles.value.filter(a => a.isFollowing).length
  if (key === 'reads') return articles.value.filter(a => a.isRead).length
  if (key === 'ranking') return null
  return articles.value.filter(a => a.category === key).length
}

const categories = computed(() =>
  categoryDefs.map(cat => ({ ...cat, count: countFor(cat.key) }))
)

const activeCategory = ref('general')
function setCategory(key) {
  activeCategory.value = key
}

const activeTab = ref('popular')

const sortedArticles = computed(() => {
  let list = [...articles.value]

  if (activeCategory.value === 'following') {
    list = list.filter(a => a.isFollowing)
  } else if (activeCategory.value === 'reads') {
    list = list.filter(a => a.isRead)
  } else if (activeCategory.value !== 'general' && activeCategory.value !== 'ranking') {
    list = list.filter(a => a.category === activeCategory.value)
  }

  if (activeCategory.value === 'ranking') {
    return list.sort((a, b) => b.viewsNum - a.viewsNum)
  }

  if (activeTab.value === 'latest') {
    return list.sort((a, b) => a.daysAgo - b.daysAgo)
  }
  return list.sort((a, b) => b.viewsNum - a.viewsNum)
})
</script>

<template>
  <div class="articles-page">
    <div class="articles-layout" :class="{ 'ranking-mode': activeCategory === 'ranking' }">

      <ArticlesSidebarLeft
        :categories="categories"
        :active-category="activeCategory"
        @select="setCategory"
      />

      <!-- Main content -->
      <main class="center-col">

        <!-- Search + Create -->
        <div v-if="activeCategory !== 'ranking'" class="search-row">
          <div class="search-box">
            <svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="11" cy="11" r="8"/><line x1="21" y1="21" x2="16.65" y2="16.65"/></svg>
            <input type="text" placeholder="Search articles, topics, or authors..." />
          </div>
          <button class="create-btn" @click="openCreateModal">
            <svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><line x1="12" y1="5" x2="12" y2="19"/><line x1="5" y1="12" x2="19" y2="12"/></svg>
            Create Article
          </button>
        </div>

        <div v-else class="ranking-header-row">
          <h2 class="ranking-page-title">Top of Article</h2>
          <button class="create-btn" @click="openCreateModal">
            <svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><line x1="12" y1="5" x2="12" y2="19"/><line x1="5" y1="12" x2="19" y2="12"/></svg>
            Create Article
          </button>
        </div>

        <!-- Tabs -->
        <div class="tab-row">
          <button class="tab-btn" :class="{ active: activeTab === 'popular' }" @click="activeTab = 'popular'">
            <svg xmlns="http://www.w3.org/2000/svg" width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><polyline points="23 6 13.5 15.5 8.5 10.5 1 18"/><polyline points="17 6 23 6 23 12"/></svg>
            Popular
          </button>
          <button class="tab-btn" :class="{ active: activeTab === 'latest' }" @click="activeTab = 'latest'">
            <svg xmlns="http://www.w3.org/2000/svg" width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="10"/><polyline points="12 6 12 12 16 14"/></svg>
            The Latest
          </button>
        </div>

        <!-- Article list -->
        <transition-group tag="div" name="article-shuffle" class="article-list">
          <NuxtLink
            v-for="(item, index) in sortedArticles"
            :key="item.id"
            :to="`/articles/${item.id}`"
            class="article-card"
          >
            <div v-if="activeCategory === 'ranking'" class="rank-col">
              <span class="rank-number">{{ index + 1 }}</span>
            </div>
            <div class="article-body">
              <h3 class="article-title">{{ item.title }}</h3>
              <p class="article-excerpt">{{ stripHtml(item.excerpt) }}</p>
              <div class="article-meta">
                <img class="author-avatar" :src="item.avatar" :alt="item.author" />
                <span class="author-name">{{ item.author }}</span>
                <span class="meta-stat">
                  <svg xmlns="http://www.w3.org/2000/svg" width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"/><circle cx="12" cy="12" r="3"/></svg>
                  {{ item.views }}
                </span>
                <span class="meta-stat">
                  <svg xmlns="http://www.w3.org/2000/svg" width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M14 9V5a3 3 0 0 0-3-3l-4 9v11h11.28a2 2 0 0 0 2-1.7l1.38-9a2 2 0 0 0-2-2.3z"/><path d="M7 22H4a2 2 0 0 1-2-2v-7a2 2 0 0 1 2-2h3"/></svg>
                  {{ item.likes }}
                </span>
              </div>
              <div class="article-tags">
                <span v-for="tag in item.tags" :key="tag" class="tag-pill">#{{ tag }}</span>
              </div>
            </div>
           <div v-if="item.image" class="article-thumb" :style="{ backgroundImage: `url(${item.image})` }"></div>
          </NuxtLink>
        </transition-group>
      </main>

      <ArticlesSidebarRight v-if="activeCategory !== 'ranking'" />

    </div>

    <ArticlesCreateArticleModal v-model="showCreateModal" @created="onArticleCreated" />
  </div>
</template>

<style scoped>
.articles-page {
  width: 100%;
  box-sizing: border-box;
}

.articles-layout {
  display: grid;
  grid-template-columns: 220px 1fr 260px;
  gap: 24px;
  align-items: start;
  margin-top: 8px;
}

.articles-layout.ranking-mode {
  grid-template-columns: 220px 1fr;
}

.ranking-header-row {
  display: flex;
  align-items: center;
  justify-content: space-between;
}

.ranking-page-title {
  font-size: 22px;
  font-weight: 800;
  color: #1e293b;
  margin: 0;
}

.rank-col {
  width: 40px;
  flex-shrink: 0;
  display: flex;
  align-items: flex-start;
  justify-content: center;
  padding-top: 4px;
}

.rank-number {
  width: 32px;
  height: 32px;
  border-radius: 10px;
  background: linear-gradient(135deg, #eff6ff, #dbeafe);
  color: #2563eb;
  font-size: 16px;
  font-weight: 800;
  display: flex;
  align-items: center;
  justify-content: center;
}

.center-col {
  display: flex;
  flex-direction: column;
  gap: 16px;
  min-width: 0;
}

.search-row {
  display: flex;
  gap: 12px;
  align-items: center;
}

.search-box {
  flex: 1;
  display: flex;
  align-items: center;
  gap: 8px;
  background: #ffffff;
  border: 1px solid #f1f5f9;
  border-radius: 12px;
  padding: 10px 14px;
  color: #94a3b8;
}

.search-box input {
  border: none;
  outline: none;
  background: none;
  font-size: 14px;
  color: #1e293b;
  width: 100%;
}

.create-btn {
  display: flex;
  align-items: center;
  gap: 6px;
  background: #2563eb;
  color: #ffffff;
  border: none;
  border-radius: 12px;
  padding: 11px 18px;
  font-size: 14px;
  font-weight: 700;
  cursor: pointer;
  white-space: nowrap;
}

.create-btn:hover {
  background: #1d4ed8;
}

.tab-row {
  display: flex;
  gap: 8px;
}

.tab-btn {
  border: none;
  background: #ffffff;
  border: 1px solid #f1f5f9;
  color: #64748b;
  font-size: 13px;
  font-weight: 700;
  padding: 8px 18px;
  border-radius: 10px;
  cursor: pointer;
  display: flex;
  align-items: center;
  gap: 6px;
}

.tab-btn.active {
  background: #1e293b;
  color: #ffffff;
  border-color: #1e293b;
}

.article-list {
  display: flex;
  flex-direction: column;
  gap: 14px;
  position: relative;
}

.article-shuffle-move {
  transition: transform 0.4s ease;
}

.article-shuffle-enter-active,
.article-shuffle-leave-active {
  transition: all 0.3s ease;
}

.article-shuffle-enter-from {
  opacity: 0;
  transform: translateY(-8px);
}

.article-shuffle-leave-to {
  opacity: 0;
}

.article-shuffle-leave-active {
  position: absolute;
  width: 100%;
}

.article-card {
  position: relative;
  background: #ffffff;
  border: 1px solid #f1f5f9;
  border-radius: 16px;
  padding: 18px;
  display: flex;
  gap: 18px;
  justify-content: space-between;
  text-decoration: none;
  color: inherit;
}

.article-body {
  flex: 1;
  min-width: 0;
  display: flex;
  flex-direction: column;
  gap: 6px;
}

.article-title {
  font-size: 16px;
  font-weight: 700;
  color: #1e293b;
  margin: 0;
}

.article-excerpt {
  font-size: 13px;
  color: #64748b;
  line-height: 1.5;
  margin: 0;
  display: -webkit-box;
  -webkit-box-orient: vertical;
  overflow: hidden;
}

.article-meta {
  display: flex;
  align-items: center;
  gap: 8px;
  margin-top: 4px;
  font-size: 12px;
  color: #94a3b8;
}

.author-avatar {
  width: 22px;
  height: 22px;
  border-radius: 50%;
  object-fit: cover;
  background: #e2e8f0;
}

.author-name {
  font-weight: 700;
  color: #475569;
  margin-right: 6px;
}

.meta-stat {
  display: flex;
  align-items: center;
  gap: 4px;
}

.article-tags {
  display: flex;
  gap: 8px;
  margin-top: 6px;
}

.tag-pill {
  font-size: 11px;
  font-weight: 600;
  color: #2563eb;
  background: #eff6ff;
  padding: 4px 10px;
  border-radius: 20px;
}

.article-thumb {
  width: 220px;
  min-width: 220px;
  border-radius: 12px;
  background-size: cover;
  background-position: center;
  background-color: #e2e8f0;
}
</style>