<script setup>
import { ref, computed, onMounted } from 'vue'
import { Vue3Lottie } from 'vue3-lottie'

const { articles, fetchArticles } = useArticles()

onMounted(() => {
  if (articles.value.length === 0) fetchArticles()
})

const weeklyDigest = computed(() => {
  return [...articles.value].sort((a, b) => b.viewsNum - a.viewsNum).slice(0, 4)
})

function formatDaysAgo(days) {
  if (days === 0) return 'Today'
  if (days === 1) return '1 day ago'
  return `${days} days ago`
}

const recommendedAuthors = ref([
  { name: 'Dara Code', avatar: '/images/men2.png', followers: '2.1K', isFollowing: false },
  { name: 'Sopheak Dev', avatar: '/images/women2.png', followers: '890', isFollowing: false },
  { name: 'Vutea', avatar: '/images/men6.png', followers: '4.6K', isFollowing: false },
  { name: 'Visal Bang', avatar: '/images/visal.png', followers: '1.5K', isFollowing: false },
  { name: 'jenni', avatar: '/images/women3.png', followers: '3.2K', isFollowing: false }
])

function toggleFollow(author) {
  author.isFollowing = !author.isFollowing
}
</script>

<template>
  <aside class="right-col">
    <div class="side-card digest-card">
      <div class="side-card-header">
        <div class="side-title">
          <ClientOnly>
            <Vue3Lottie
              animationLink="animations/mail.json"
              :height="24"
              :width="24"
              style="display:inline-block; vertical-align:middle;"
            />
          </ClientOnly>
          Weekly Digest
        </div>
        <span class="side-badge">Top picks</span>
      </div>
      <div class="digest-list">
        <NuxtLink
          v-for="(item, index) in weeklyDigest"
          :key="item.id"
          :to="`/articles/${item.id}`"
          class="digest-row"
        >
          <div class="digest-thumb">
            <span class="digest-rank">{{ index + 1 }}</span>
          </div>
          <div class="digest-info">
            <span class="digest-title">{{ item.title }}</span>
            <span class="digest-meta">{{ item.views }} views · {{ formatDaysAgo(item.daysAgo) }}</span>
          </div>
        </NuxtLink>
      </div>
    </div>

    <div class="side-card">
      <h4 class="side-title">Recommended Authors</h4>
      <div class="author-list">
        <div class="author-row" v-for="author in recommendedAuthors" :key="author.name">
          <img :src="author.avatar" :alt="author.name" class="square-avatar-img" />
          <div class="author-row-info">
            <span class="author-row-name">{{ author.name }}</span>
            <span class="author-row-sub">{{ author.followers }} followers</span>
          </div>
          <button
            class="follow-btn"
            :class="{ following: author.isFollowing }"
            @click="toggleFollow(author)"
          >
            {{ author.isFollowing ? 'Following' : 'Follow' }}
          </button>
        </div>
      </div>
    </div>
  </aside>
</template>

<style scoped>
.right-col {
  display: flex;
  flex-direction: column;
  gap: 16px;
  position: sticky;
  top: 84px;
}

.side-card {
  background: #ffffff;
  border: 1px solid #f1f5f9;
  border-radius: 18px;
  padding: 16px;
}

.digest-card {
  padding: 14px 12px;
  background: linear-gradient(180deg, #ffffff 0%, #f8faff 100%);
  border: 1px solid #eef2ff;
}

.side-card-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  margin-bottom: 12px;
}

.side-badge {
  font-size: 11px;
  font-weight: 700;
  color: #2563eb;
  background: #eff6ff;
  padding: 3px 10px;
  border-radius: 20px;
}

.side-title {
  font-size: 14px;
  font-weight: 800;
  color: #1e293b;
  margin: 0 0 12px 0;
}

.digest-list {
  display: flex;
  flex-direction: column;
  gap: 10px;
}

.digest-row {
  display: flex;
  gap: 10px;
  align-items: center;
  text-decoration: none;
  padding: 6px;
  border-radius: 12px;
  transition: background 0.15s ease, transform 0.15s ease;
}

.digest-row:hover {
  background: #f1f5f9;
  transform: translateX(2px);
}

.digest-thumb {
  width: 44px;
  height: 44px;
  border-radius: 10px;
  flex-shrink: 0;
  display: flex;
  align-items: center;
  justify-content: center;
  background: #eff6ff;
}

.digest-rank {
  font-size: 18px;
  font-weight: 800;
  color: #2563eb;
}

.digest-info {
  display: flex;
  flex-direction: column;
  gap: 2px;
  min-width: 0;
}

.digest-title {
  font-size: 12.5px;
  font-weight: 700;
  color: #1e293b;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}

.digest-meta {
  font-size: 11px;
  color: #94a3b8;
}

.author-list {
  display: flex;
  flex-direction: column;
}

.author-row {
  display: flex;
  align-items: center;
  gap: 10px;
  padding: 8px 0;
}

.square-avatar-img {
  width: 34px;
  height: 34px;
  border-radius: 10px;
  object-fit: cover;
  flex-shrink: 0;
  background: #e2e8f0;
  border: 1px solid #2563eb;
}

.author-row-info {
  flex: 1;
  min-width: 0;
  display: flex;
  flex-direction: column;
  gap: 1px;
}

.author-row-name {
  font-size: 13px;
  font-weight: 700;
  color: #1e293b;
}

.author-row-sub {
  font-size: 11px;
  color: #94a3b8;
}

.follow-btn {
  background: #2563eb;
  color: #ffffff;
  border: none;
  border-radius: 15px;
  padding: 6px 12px;
  font-size: 12px;
  font-weight: 700;
  cursor: pointer;
  white-space: nowrap;
}

.follow-btn:hover {
  background: #1d4ed8;
}

.follow-btn.following {
  background: #ffffff;
  color: #2563eb;
  border: 1px solid #2563eb;
}

.follow-btn.following:hover {
  background: #eff6ff;
}
</style>