<script setup>
import { ref, computed, onMounted, onUnmounted } from 'vue'
import { Vue3Lottie } from 'vue3-lottie'

const route = useRoute()

const { getById, articles, fetchArticles, incrementView } = useArticles()

const article = ref(null)
const loading = ref(true)
const isSaved = ref(false)
const currentReaction = ref(null)
const reactionCount = ref(0)
const showReactionPicker = ref(false)

const reactionsList = [
  { type: 'like', animation: '/animations/like.json', scale: 1.6 },
  { type: 'love', animation: '/animations/love.json', scale: 1.0 },
  { type: 'haha', animation: '/animations/haha.json', scale: 1.1 },
  { type: 'wow', animation: '/animations/wow.json', scale: 1.1 },
  { type: 'sad', animation: '/animations/sad.json', scale: 1.3 },
  { type: 'angry', animation: '/animations/angry.json', scale: 1.1 },
]

function getReactionScale(type) {
  return reactionsList.find(r => r.type === type)?.scale || 1
}

function getAnimationPath(type) {
  return reactionsList.find(r => r.type === type)?.animation
}

function selectReaction(type) {
  showReactionPicker.value = false
  if (currentReaction.value === type) {
    currentReaction.value = null
    reactionCount.value = Math.max(0, reactionCount.value - 1)
  } else {
    if (!currentReaction.value) reactionCount.value += 1
    currentReaction.value = type
  }
}

function quickReact() {
  selectReaction(currentReaction.value || 'like')
}

const showComments = ref(false)
const commentText = ref('')
const comments = ref([])


function toggleSave() {
  isSaved.value = !isSaved.value
}

function toggleComments() {
  showComments.value = !showComments.value
}

function submitComment() {
  if (!commentText.value.trim()) return
  comments.value.unshift({
    id: Date.now(),
    author: 'You',
    text: commentText.value.trim()
  })
  commentText.value = ''
}

const { apiFetch } = useApi('web')
const showShareMenu = ref(false)
const sharingToFeed = ref(false)

function toggleShareMenu() {
  showShareMenu.value = !showShareMenu.value
}

function copyArticleLink() {
  navigator.clipboard.writeText(window.location.href)
  alert('Link copied to clipboard!')
  showShareMenu.value = false
}

async function shareArticleToFeed() {
  showShareMenu.value = false
  if (sharingToFeed.value) return
  sharingToFeed.value = true
  try {
    await apiFetch(`/posts/share-article/${route.params.id}`, { method: 'POST' })
    alert('Shared to your feed!')
  } catch (e) {
    console.error('Share article error:', e)
    alert('Failed to share. Please try again.')
  } finally {
    sharingToFeed.value = false
  }
}

function handleOutsideShareClick(e) {
  if (!e.target.closest('.share-btn-wrapper')) {
    showShareMenu.value = false
  }
}

onMounted(() => {
  document.addEventListener('click', handleOutsideShareClick)
})
onUnmounted(() => {
  document.removeEventListener('click', handleOutsideShareClick)
})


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

function goToCategory(key) {
  navigateTo(`/articles?category=${key}`)
}

onMounted(async () => {
  loading.value = true
  await fetchArticles()
  article.value = await getById(route.params.id)
  reactionCount.value = article.value?.likes || 0
  loading.value = false

  if (article.value) {
    incrementView(route.params.id)
    article.value.views = String(Number(article.value.viewsNum || 0) + 1)
  }
})

</script>

<template>
  <div class="articles-page">
    <div class="articles-layout">
     <ArticlesSidebarLeft :categories="categories" active-category="" @select="goToCategory" />

      <main class="center-col">
        <div v-if="loading" class="loading-state">
          <p>Loading...</p>
        </div>

        <div v-else-if="article" class="article-detail">
          <NuxtLink to="/articles" class="back-link">← Back to Articles</NuxtLink>

          <div v-if="article.image" class="detail-thumb" :style="{ backgroundImage: `url(${article.image})` }"></div>

          <h1 class="detail-title">{{ article.title }}</h1>

          <div class="detail-meta">
            <img :src="article.avatar" :alt="article.author" class="detail-avatar" />
            <span class="detail-author">{{ article.author }}</span>
            <span class="detail-stat">
              <svg xmlns="http://www.w3.org/2000/svg" width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M2.062 12.348a1 1 0 0 1 0-.696 10.75 10.75 0 0 1 19.876 0 1 1 0 0 1 0 .696 10.75 10.75 0 0 1-19.876 0"/><circle cx="12" cy="12" r="3"/></svg>
              {{ article.views }}
            </span>
   
          </div>

          <div class="detail-tags">
            <span v-for="tag in article.tags" :key="tag" class="tag-pill">#{{ tag }}</span>
          </div>

        <div class="detail-content" v-html="article.content"></div>

          <div class="action-bar">
           <div
              class="reaction-wrapper"
              @mouseenter="showReactionPicker = true"
              @mouseleave="showReactionPicker = false"
            >
              <div v-if="showReactionPicker" class="reaction-picker">
                <div class="reaction-picker-inner">
                  <button
                    v-for="r in reactionsList"
                    :key="r.type"
                    type="button"
                    class="reaction-lottie-btn"
                    @click="selectReaction(r.type)"
                  >
                    <ClientOnly>
                      <Vue3Lottie
                        :key="`picker-${r.type}`"
                        :animationLink="r.animation"
                        :width="34"
                        :height="34"
                        :loop="true"
                        :autoplay="true"
                      />
                    </ClientOnly>
                  </button>
                </div>
              </div>

              <button type="button" class="action-btn" :class="{ active: currentReaction }" @click="quickReact">
                <span
                  v-if="currentReaction"
                  class="lottie-scale-wrapper"
                  :style="{ transform: `scale(${getReactionScale(currentReaction)})` }"
                >
                  <ClientOnly>
                    <Vue3Lottie
                      :key="currentReaction"
                      :animationLink="getAnimationPath(currentReaction)"
                      :width="17"
                      :height="17"
                      :loop="true"
                      :autoplay="true"
                    />
                  </ClientOnly>
                </span>
                <svg v-else xmlns="http://www.w3.org/2000/svg" width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M14 9V5a3 3 0 0 0-3-3l-4 9v11h11.28a2 2 0 0 0 2-1.7l1.38-9a2 2 0 0 0-2-2.3z"/><path d="M7 22H4a2 2 0 0 1-2-2v-7a2 2 0 0 1 2-2h3"/></svg>
                <span>{{ reactionCount }}</span>
              </button>
            </div>

            <button type="button" class="action-btn" @click="toggleComments">
              <svg xmlns="http://www.w3.org/2000/svg" width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M21 15a2 2 0 0 1-2 2H7l-4 4V5a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2z"/></svg>
              <span>{{ comments.length }}</span>
            </button>

            <div class="share-btn-wrapper">
              <button type="button" class="action-btn" @click.stop="toggleShareMenu">
                <svg xmlns="http://www.w3.org/2000/svg" width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="18" cy="5" r="3"/><circle cx="6" cy="12" r="3"/><circle cx="18" cy="19" r="3"/><line x1="8.59" y1="13.51" x2="15.42" y2="17.49"/><line x1="15.41" y1="6.51" x2="8.59" y2="10.49"/></svg>
                <span>Share</span>
              </button>

                <div v-if="showShareMenu" class="share-dropdown">
                  <button type="button" class="share-item" :disabled="sharingToFeed" @click.stop="shareArticleToFeed">
                  <span class="share-icon">
                    <svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                      <path d="m22 2-7 20-4-9-9-4Z"/>
                      <path d="M22 2 11 13"/>
                    </svg>
                  </span>
                  {{ sharingToFeed ? 'Sharing...' : 'Share to feed' }}
                </button>
                <button type="button" class="share-item" @click.stop="copyArticleLink">
                  <span class="share-icon">
                    <svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                      <path d="M10 13a5 5 0 0 0 7.54.54l3-3a5 5 0 0 0-7.07-7.07l-1.72 1.71"/>
                      <path d="M14 11a5 5 0 0 0-7.54-.54l-3 3a5 5 0 0 0 7.07 7.07l1.71-1.71"/>
                    </svg>
                  </span>
                  Copy link
                </button>
              </div>

            </div>

            <button type="button" class="action-btn save-btn" :class="{ active: isSaved }" @click="toggleSave">
              <svg xmlns="http://www.w3.org/2000/svg" width="17" height="17" viewBox="0 0 24 24" :fill="isSaved ? 'currentColor' : 'none'" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M19 21l-7-5-7 5V5a2 2 0 0 1 2-2h10a2 2 0 0 1 2 2z"/></svg>
              <span>Save</span>
            </button>
          </div>

          <div v-if="showComments" class="comments-section">
            <div class="comment-input-row">
              <input v-model="commentText" type="text" placeholder="Write a comment..." class="comment-input" @keyup.enter="submitComment" />
              <button type="button" class="comment-submit-btn" @click="submitComment">Post</button>
            </div>
            <div v-if="comments.length === 0" class="no-comments">No comments yet.</div>
            <div v-for="c in comments" :key="c.id" class="comment-item">
              <div class="comment-avatar">{{ c.author.charAt(0) }}</div>
              <div class="comment-body">
                <span class="comment-author">{{ c.author }}</span>
                <p class="comment-text">{{ c.text }}</p>
              </div>
            </div>
          </div>
        </div>

        <div v-else class="not-found">
          <p>Article not found.</p>
          <NuxtLink to="/articles">← Back to Articles</NuxtLink>
        </div>
      </main>

      <ArticlesSidebarRight />
    </div>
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

.center-col {
  display: flex;
  flex-direction: column;
  gap: 16px;
  min-width: 0;
}

.loading-state {
  text-align: center;
  padding: 60px 0;
  color: #64748b;
}

.article-detail {
  background: #ffffff;
  border: 1px solid #f1f5f9;
  border-radius: 18px;
  padding: 24px;
}

.back-link {
  display: inline-block;
  margin-bottom: 16px;
  color: #2563eb;
  font-weight: 600;
  text-decoration: none;
  font-size: 14px;
}

.detail-thumb {
  width: 100%;
  aspect-ratio: 16 / 8;
  border-radius: 16px;
  background-size: cover;
  background-position: center;
  background-color: #e2e8f0;
  margin-bottom: 20px;
}

.detail-title {
  font-size: 28px;
  font-weight: 800;
  color: #1e293b;
  margin: 0 0 14px 0;
}

.detail-meta {
  display: flex;
  align-items: center;
  gap: 10px;
  font-size: 13px;
  color: #64748b;
  margin-bottom: 14px;
}

.detail-avatar {
  width: 28px;
  height: 28px;
  border-radius: 50%;
  object-fit: cover;
}

.detail-author {
  font-weight: 700;
  color: #1e293b;
  margin-right: 8px;
}

.detail-tags {
  display: flex;
  gap: 8px;
  margin-bottom: 20px;
}

.detail-stat {
  display: inline-flex;
  align-items: center;
  gap: 4px;
}

.tag-pill {
  font-size: 12px;
  font-weight: 600;
  color: #2563eb;
  background: #eff6ff;
  padding: 4px 10px;
  border-radius: 20px;
}

.detail-content {
  font-size: 15px;
  line-height: 1.8;
  color: #334155;
  white-space: pre-wrap;
}

.not-found {
  text-align: center;
  padding: 60px 0;
  color: #64748b;
}
.action-bar {
  display: flex;
  align-items: center;
  gap: 10px;
  padding: 18px 4px;
  border-top: 1px solid #f1f5f9;
  border-bottom: 1px solid #f1f5f9;
  margin-top: 12px;
}

.action-btn {
  display: flex;
  align-items: center;
  gap: 7px;
  border: 1px solid #f1f5f9;
  background: #ffffff;
  color: #64748b;
  font-size: 13.5px;
  font-weight: 700;
  padding: 9px 18px;
  border-radius: 999px;
  cursor: pointer;
  transition: background 0.15s ease, color 0.15s ease, border-color 0.15s ease;
}

.action-btn:hover {
  background: #f8fafc;
  color: #1e293b;
  border-color: #e2e8f0;
}

.action-btn.active {
  background: #eff6ff;
  color: #2563eb;
  border-color: #dbeafe;
}

.save-btn {
  margin-left: auto;
}

.comments-section {
  margin-top: 16px;
  display: flex;
  flex-direction: column;
  gap: 14px;
}

.comment-input-row {
  display: flex;
  gap: 8px;
}

.comment-input {
  flex: 1;
  border: 1px solid #e2e8f0;
  border-radius: 10px;
  padding: 10px 14px;
  font-size: 13px;
  outline: none;
}

.comment-submit-btn {
  background: #2563eb;
  color: #ffffff;
  border: none;
  border-radius: 10px;
  padding: 10px 18px;
  font-size: 13px;
  font-weight: 700;
  cursor: pointer;
}

.no-comments {
  text-align: center;
  color: #94a3b8;
  font-size: 13px;
  padding: 16px 0;
}

.comment-item {
  display: flex;
  gap: 10px;
}

.comment-avatar {
  width: 32px;
  height: 32px;
  border-radius: 50%;
  background: #eff6ff;
  color: #2563eb;
  display: flex;
  align-items: center;
  justify-content: center;
  font-weight: 700;
  font-size: 13px;
  flex-shrink: 0;
}

.comment-body {
  flex: 1;
  background: #f8fafc;
  border-radius: 12px;
  padding: 8px 12px;
}

.comment-author {
  font-size: 12.5px;
  font-weight: 700;
  color: #1e293b;
}

.comment-text {
  font-size: 13px;
  color: #334155;
  margin: 2px 0 0 0;
}

.reaction-wrapper {
  position: relative;
}

.reaction-picker {
  position: absolute;
  bottom: 100%;
  left: 0;
  padding-bottom: 8px;
  z-index: 20;
  white-space: nowrap;
}

.reaction-picker-inner {
  background: #ffffff;
  border-radius: 30px;
  box-shadow: 0 8px 20px rgba(0, 0, 0, 0.15);
  padding: 6px 8px;
  display: flex;
  gap: 2px;
}

.reaction-lottie-btn {
  background: none;
  border: none;
  cursor: pointer;
  padding: 2px;
  border-radius: 50%;
  transition: transform 0.15s ease;
  display: flex;
  align-items: center;
  justify-content: center;
}

.reaction-lottie-btn:hover {
  transform: scale(1.35);
}

.lottie-scale-wrapper {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  overflow: visible;
}

.share-btn-wrapper {
  position: relative;
}

.share-dropdown {
  position: absolute;
  top: 44px;
  left: 0;
  background: #ffffff;
  border: 1px solid #f1f5f9;
  border-radius: 12px;
  box-shadow: 0 8px 20px rgba(0, 0, 0, 0.12);
  min-width: 190px;
  z-index: 50;
  overflow: hidden;
}

.share-item {
  display: flex;
  align-items: center;
  gap: 10px;
  width: 100%;
  padding: 10px 14px;
  border: none;
  background: none;
  text-align: left;
  font-size: 13px;
  font-weight: 600;
  color: #334155;
  cursor: pointer;
}

.share-item:hover {
  background: #f8fafc;
}

.share-item:disabled {
  opacity: 0.6;
  cursor: not-allowed;
}

.share-icon {
  display: flex;
  align-items: center;
  justify-content: center;
  color: #64748b;
  flex-shrink: 0;
}

</style>