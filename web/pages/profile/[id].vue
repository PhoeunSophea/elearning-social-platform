<script setup>
import { ref, onMounted, computed, watch } from 'vue'
import PostCard from '~/components/feed/PostCard.vue'
import LeftMenu from '~/components/common/LeftMenu.vue'

const route = useRoute()
const router = useRouter()
const { apiFetch } = useApi()
const config = useRuntimeConfig()
const { user: sessionUser, fetchCurrentUser } = useCurrentUser()
const { avatarUrl, fullName, fetchUserProfile, fetchUserPosts, followUser, unfollowUser } = useUser()

const profile = ref(null)       // { id, user_name, first_name, last_name, avatar_url, posts, following, followers, is_following, is_me }
const posts = ref([])
const loading = ref(true)
const errorMessage = ref('')
const activeTab = ref('posts') // 'posts' | 'photo' | 'video'
const followLoading = ref(false)

function buildImageUrl(path) {
  if (!path) return null
  return `${config.public.apiBase}${path}`
}

// same mapping logic as profile.vue / feed.vue, kept consistent so PostCard gets the props it expects
function mapPost(p) {
  return {
    id: p.id,
    userId: p.user_id,
    authorName: `${p.first_name || ''} ${p.last_name || ''}`.trim() || p.user_name,
    avatar: buildImageUrl(p.avatar_url) || 'https://i.pravatar.cc/150',
    createdAtRaw: p.created_at,
    showFollow: true,
    content: p.content,
    images: p.images ? p.images.map(img => buildImageUrl(img)) : [],
    video: p.video_url ? buildImageUrl(p.video_url) : null,
    stickers: p.stickers || [],
    likedUsers: [],
    reactionsCount: p.reaction_count,
    myReaction: p.my_reaction,
    commentsCount: p.comment_count,
    savesCount: 0,
    sharesCount: p.share_count || 0,
    viewsCount: p.view_count,
    isFollowing: p.is_following || false,
    sharedPost: p.shared_post ? mapPost(p.shared_post) : null
  }
}

async function loadProfile() {
  loading.value = true
  errorMessage.value = ''
  try {
    const id = route.params.id

    // If viewing our own id, send them to the main /profile page instead
    if (sessionUser.value && String(sessionUser.value.id) === String(id)) {
      router.replace('/profile')
      return
    }

    const [profileData, postsData] = await Promise.all([
      fetchUserProfile(id),
      fetchUserPosts(id)
    ])

    profile.value = profileData
    posts.value = (postsData.posts || []).map(mapPost)
  } catch (e) {
    errorMessage.value = e?.data?.message || 'Failed to load profile'
    console.error('Fetch user profile error:', e)
  } finally {
    loading.value = false
  }
}

async function toggleFollow() {
  if (!profile.value || followLoading.value) return
  followLoading.value = true
  try {
    if (profile.value.is_following) {
      await unfollowUser(profile.value.id)
      profile.value.is_following = false
      profile.value.followers = Math.max(0, profile.value.followers - 1)
    } else {
      await followUser(profile.value.id)
      profile.value.is_following = true
      profile.value.followers = profile.value.followers + 1
    }
  } catch (e) {
    console.error('Follow/unfollow error:', e)
  } finally {
    followLoading.value = false
  }
}

function handleShared() {
  loadProfile()
}

function handleDeleted(postId) {
  posts.value = posts.value.filter(p => p.id !== postId)
}

// counts for tabs
const photoCount = computed(() =>
  posts.value.reduce((sum, p) => sum + (p.images?.length || 0), 0)
)
const videoCount = computed(() =>
  posts.value.reduce((sum, p) => sum + (p.video ? 1 : 0), 0)
)

// filtered posts shown in the feed depending on active tab
const visiblePosts = computed(() => {
  if (activeTab.value === 'photo') {
    return posts.value.filter(p => p.images && p.images.length > 0)
  }
  if (activeTab.value === 'video') {
    return posts.value.filter(p => !!p.video)
  }
  return posts.value
})

// media grid for right sidebar: latest images first, then video thumbnails
const mediaItems = computed(() => {
  const items = []
  for (const p of posts.value) {
    for (const img of p.images || []) {
      items.push({ type: 'image', url: img, postId: p.id })
    }
    if (p.video) {
      items.push({ type: 'video', url: p.video, postId: p.id })
    }
  }
  return items.slice(0, 9)
})

function setTab(tab) {
  activeTab.value = tab
}

function profileFullName() {
  return fullName(profile.value)
}

function profileAvatarUrl() {
  return avatarUrl(profile.value)
}

onMounted(async () => {
  await fetchCurrentUser()
  await loadProfile()
})

// re-fetch if navigating from one user's profile to another (id changes, component reused)
watch(() => route.params.id, () => {
  loadProfile()
})
</script>

<template>
  <div class="profile-page">
    <div class="profile-layout">

      <aside class="left-col">
        <LeftMenu />
      </aside>

      <main class="center-col">

        <div v-if="loading && !profile" class="loading-state">Loading profile...</div>
        <div v-else-if="errorMessage && !profile" class="error-state">{{ errorMessage }}</div>

        <template v-else-if="profile">
          <!-- Profile header with cover + overlapping avatar -->
          <div class="profile-header-card">
            <div
              class="cover-photo"
              :style="profile.cover_url ? {
                backgroundImage: `url(${buildImageUrl(profile.cover_url)})`,
                backgroundSize: 'cover',
                backgroundPosition: 'center top'
              } : {}"
            ></div>

            <div class="header-body">
              <img :src="profileAvatarUrl()" alt="Avatar" class="profile-avatar" />

              <div class="header-text">
                <h2 class="profile-name">{{ profileFullName() }}</h2>
                <span class="profile-username">@{{ profile.user_name }}</span>
              </div>

              <div class="header-actions">
                <button
                  class="follow-btn"
                  :class="{ following: profile.is_following }"
                  :disabled="followLoading"
                  @click="toggleFollow"
                >
                  {{ profile.is_following ? 'Following' : 'Follow' }}
                </button>
              </div>
            </div>

            <div class="profile-stats">
              <div class="stat-item">
                <span class="stat-value">{{ profile.posts }}</span>
                <span class="stat-label">Posts</span>
              </div>
              <div class="stat-item">
                <span class="stat-value">{{ profile.followers }}</span>
                <span class="stat-label">Followers</span>
              </div>
              <div class="stat-item">
                <span class="stat-value">{{ profile.following }}</span>
                <span class="stat-label">Following</span>
              </div>
            </div>

            <!-- Tabs -->
            <div class="profile-tabs">
              <button
                class="tab-item"
                :class="{ active: activeTab === 'posts' }"
                @click="setTab('posts')"
              >
                Posts
                <span class="tab-count">{{ posts.length }}</span>
              </button>
              <button
                class="tab-item"
                :class="{ active: activeTab === 'photo' }"
                @click="setTab('photo')"
              >
                Photo
                <span class="tab-count">{{ photoCount }}</span>
              </button>
              <button
                class="tab-item"
                :class="{ active: activeTab === 'video' }"
                @click="setTab('video')"
              >
                Video
                <span class="tab-count">{{ videoCount }}</span>
              </button>
            </div>
          </div>

          <!-- Posts -->
          <div v-if="loading" class="loading-state">Loading posts...</div>
          <div v-else-if="errorMessage" class="error-state">{{ errorMessage }}</div>
          <div v-else-if="visiblePosts.length === 0" class="empty-state">No posts yet</div>

          <div v-else class="posts-container">
            <PostCard
              v-for="post in visiblePosts"
              :key="post.id"
              :post="post"
              @shared="handleShared"
              @deleted="handleDeleted"
            />
          </div>
        </template>

      </main>

      <aside class="right-col">
        <div class="media-card">
          <div class="media-card-header">
            <h3>Media</h3>
            <button class="view-more-btn" @click="setTab(mediaItems.some(m => m.type === 'video') ? 'video' : 'photo')">
              View More
            </button>
          </div>

          <div v-if="mediaItems.length === 0" class="media-empty">No media yet</div>

          <div v-else class="media-grid">
            <div
              v-for="(item, idx) in mediaItems"
              :key="idx"
              class="media-thumb"
            >
              <img v-if="item.type === 'image'" :src="item.url" alt="Media" />
              <video v-else :src="item.url" muted preload="metadata"></video>
              <div v-if="item.type === 'video'" class="media-video-badge">
                <svg xmlns="http://www.w3.org/2000/svg" width="12" height="12" viewBox="0 0 24 24" fill="#fff"><path d="M8 5v14l11-7z"/></svg>
              </div>
            </div>
          </div>
        </div>
      </aside>

    </div>
  </div>
</template>

<style scoped>
.profile-page {
  width: 100%;
  box-sizing: border-box;
}

.profile-layout {
  display: grid;
  grid-template-columns: 260px 1fr 300px;
  gap: 24px;
  align-items: start;
  margin-top: 24px;
}

.center-col {
  display: flex;
  flex-direction: column;
  gap: 16px;
  min-width: 0;
}

/* Profile header */
.profile-header-card {
  background: #ffffff;
  border-radius: 20px;
  overflow: hidden;
  border: 1px solid #edf2f7;
  box-shadow: 0 2px 4px rgba(0, 0, 0, 0.02);
}

.cover-photo {
  width: 100%;
  height: 280px;
  background: linear-gradient(135deg, #1e293b 0%, #2563eb 60%, #f59e0b 100%);
  background-size: cover;
  background-position: center top;
}

.header-body {
  display: flex;
  align-items: center;
  gap: 16px;
  padding: 0 24px;
  margin-top: -48px;
}
.profile-avatar {
  width: 96px;
  height: 96px;
  border-radius: 50%;
  object-fit: cover;
  border: 4px solid #ffffff;
  background: #ffffff;
}

.header-text {
  padding-top: 54px;
  display: flex;
  flex-direction: column;
  gap: 2px;
}

.profile-name {
  font-size: 20px;
  font-weight: 700;
  color: #1e293b;
  margin: 0;
}

.profile-username {
  font-size: 14px;
  color: #64748b;
}

.header-actions {
  margin-left: auto;
  padding-top: 54px;
}

.follow-btn {
  background: #2563eb;
  color: #ffffff;
  border: none;
  border-radius: 10px;
  padding: 8px 20px;
  font-size: 14px;
  font-weight: 600;
  cursor: pointer;
  transition: background 0.15s ease;
}

.follow-btn:hover {
  background: #1d4ed8;
}

.follow-btn.following {
  background: #f1f5f9;
  color: #1e293b;
}

.follow-btn.following:hover {
  background: #e2e8f0;
}

.follow-btn:disabled {
  opacity: 0.6;
  cursor: not-allowed;
}

.profile-stats {
  display: flex;
  gap: 32px;
  padding: 16px 24px;
}

.stat-item {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 2px;
}

.stat-value {
  font-size: 18px;
  font-weight: 700;
  color: #1e293b;
}

.stat-label {
  font-size: 13px;
  color: #64748b;
}

/* Tabs */
.profile-tabs {
  display: flex;
  gap: 8px;
  padding: 0 16px;
  border-top: 1px solid #f1f5f9;
}

.tab-item {
  background: none;
  border: none;
  padding: 14px 12px;
  font-size: 14px;
  font-weight: 600;
  color: #64748b;
  cursor: pointer;
  display: flex;
  align-items: center;
  gap: 6px;
  border-bottom: 2px solid transparent;
  transition: color 0.15s ease, border-color 0.15s ease;
}

.tab-item:hover {
  color: #1e293b;
}

.tab-item.active {
  color: #2563eb;
  border-bottom-color: #2563eb;
}

.tab-count {
  font-size: 12px;
  font-weight: 700;
  color: #94a3b8;
  background: #f1f5f9;
  border-radius: 10px;
  padding: 1px 7px;
}

.tab-item.active .tab-count {
  color: #2563eb;
  background: #eff6ff;
}

.posts-container {
  display: flex;
  flex-direction: column;
  gap: 16px;
}

.loading-state,
.error-state,
.empty-state {
  text-align: center;
  padding: 40px;
  background: #ffffff;
  border-radius: 18px;
  border: 1px solid #f1f5f9;
  color: #64748b;
}

/* Right sidebar */
.right-col {
  position: sticky;
  top: 84px;
}

.media-card {
  background: #ffffff;
  border-radius: 18px;
  border: 1px solid #f1f5f9;
  padding: 18px;
  box-shadow: 0 2px 4px rgba(0, 0, 0, 0.02);
}

.media-card-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  margin-bottom: 14px;
}

.media-card-header h3 {
  font-size: 15px;
  font-weight: 700;
  color: #1e293b;
  margin: 0;
}

.view-more-btn {
  background: none;
  border: none;
  font-size: 13px;
  font-weight: 600;
  color: #2563eb;
  cursor: pointer;
  padding: 0;
}

.view-more-btn:hover {
  text-decoration: underline;
}

.media-empty {
  text-align: center;
  color: #94a3b8;
  font-size: 13px;
  padding: 20px 0;
}

.media-grid {
  display: grid;
  grid-template-columns: repeat(3, 1fr);
  gap: 8px;
}

.media-thumb {
  position: relative;
  aspect-ratio: 1 / 1;
  border-radius: 10px;
  overflow: hidden;
  background: #000;
}

.media-thumb img,
.media-thumb video {
  width: 100%;
  height: 100%;
  object-fit: cover;
  display: block;
}

.media-video-badge {
  position: absolute;
  bottom: 6px;
  right: 6px;
  background: rgba(0, 0, 0, 0.5);
  border-radius: 50%;
  width: 20px;
  height: 20px;
  display: flex;
  align-items: center;
  justify-content: center;
}
</style>