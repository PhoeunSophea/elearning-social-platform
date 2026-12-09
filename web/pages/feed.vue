<script setup>
import { ref, onMounted } from 'vue'
import StoryBar from '~/components/feed/StoryBar.vue'
import PostCard from '~/components/feed/PostCard.vue'
import CreatePostCard from './CreatePostCard.vue'
import LeftMenu from '~/components/common/LeftMenu.vue'
import RightSidebar from '~/components/common/RightSidebar.vue'

const { apiFetch } = useApi()
const config = useRuntimeConfig()
const { user: currentUser, avatarUrl: myAvatarUrl, fullName: myFullName } = useCurrentUser()

const route = useRoute()

const posts = ref([])
const loading = ref(true)
const refreshing = ref(false)  
const errorMessage = ref('')

// Show only saved posts when ?filter=saved
const filteredPosts = computed(() => {
  if (route.query.filter === 'following') {
    return posts.value.filter(p => p.isFollowing === true)
  }
  if (route.query.filter === 'saved') {
    return posts.value.filter(p => p.isSaved === true)
  }
  return posts.value
})

function timeAgo(dateStr) {
  const diff = (Date.now() - new Date(dateStr).getTime()) / 1000
  if (diff < 60) return 'just now'
  if (diff < 3600) return `${Math.floor(diff / 60)} minutes ago`
  if (diff < 86400) return `${Math.floor(diff / 3600)} hours ago`
  return `${Math.floor(diff / 86400)} days ago`
}

function buildImageUrl(path) {
  if (!path) return null
  return `${config.public.apiBase}${path}`
}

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
    savesCount: p.save_count || 0,
    sharesCount: p.share_count || 0,
    viewsCount: p.view_count,
    isFollowing: p.is_following || false,
    isFollowedBy: p.is_followed_by || false,
    isSaved: p.is_saved || false,
    sharedPost: p.shared_post ? mapPost(p.shared_post) : null,
    sharedQuote: p.shared_quote ? {
      id: p.shared_quote.id,
      title: p.shared_quote.title,
      content: p.shared_quote.content,
      category: p.shared_quote.category,
      authorName: p.shared_quote.author_name,
      authorAvatar: buildImageUrl(p.shared_quote.author_avatar)
    } : null,

    sharedArticle: p.shared_article ? {
      id: p.shared_article.id,
      title: p.shared_article.title,
      description: p.shared_article.description,
      coverImage: buildImageUrl(p.shared_article.cover_image),
      authorName: p.shared_article.author_name,
      authorAvatar: buildImageUrl(p.shared_article.author_avatar)
    } : null
  }
}

async function fetchPosts({ silent = false } = {}) {
  if (silent) {
    refreshing.value = true
  } else {
    loading.value = true
  }
  errorMessage.value = ''
  try {
    const endpoint = route.query.filter === 'popular' ? '/posts/popular' : '/posts/'
    const res = await apiFetch(endpoint)
    posts.value = res.data.posts.map(mapPost)
  } catch (e) {
    errorMessage.value = e?.data?.message || 'Failed to load posts'
    console.error('Fetch posts error:', e)
  } finally {
    loading.value = false
    refreshing.value = false
  }
}
const { fetchUserStats } = useCurrentUser()

function handleNewPost(rawPost) {
  posts.value.unshift(mapPost(rawPost))
  fetchUserStats()   
}

function handleShared(data) {
  if (data && data.originalPost) {
    const original = data.originalPost
    posts.value.unshift({
      id: Date.now(),
      userId: currentUser.value?.id,
      authorName: myFullName(),
      avatar: myAvatarUrl(),
      createdAt: 'just now',
      showFollow: false,
      content: data.note || '',
      images: [],              
      sharedPost: original,    
      likedUsers: [],
      reactionsCount: 0,
      myReaction: null,
      commentsCount: 0,
      savesCount: 0,
      sharesCount: 0,
      viewsCount: 0
    })
  } else {
    fetchPosts({ silent: true })
  }
  fetchUserStats()
}

//deletepost
function handleDeleted(postId) {
  posts.value = posts.value.filter(p => p.id !== postId)
}

function handleSaveToggled({ postId, isSaved }) {
  const target = posts.value.find(p => p.id === postId)
  if (target) target.isSaved = isSaved
}

onMounted(() => {
  fetchPosts()
})

// Re-fetch when switching between Feed and Popular, since they call different endpoints
watch(() => route.query.filter, (newFilter, oldFilter) => {
  const isPopularChange = newFilter === 'popular' || oldFilter === 'popular'
  if (isPopularChange) {
    fetchPosts()
  }
})

</script>

<template>
  <div class="feed-page">
    <StoryBar />

    <div class="feed-layout">

      <aside class="left-col">
        <LeftMenu />
      </aside>

      <main class="center-col">

        <CreatePostCard @posted="handleNewPost" />

        <!-- ➕ Loading / Error / Empty states -->
        <div v-if="loading" class="loading-state">Loading posts...</div>
        <div v-else-if="errorMessage" class="error-state">{{ errorMessage }}</div>
       <div v-else-if="filteredPosts.length === 0" class="empty-state">
        {{
          route.query.filter === 'following' ? 'No posts from people you follow yet' :
          route.query.filter === 'saved' ? 'No saved posts yet' :
          'No posts yet'
        }}
      </div>

      <div v-else class="posts-container">
          <PostCard
            v-for="post in filteredPosts"
            :key="post.id"
            :post="post"
            @shared="handleShared"
            @deleted="handleDeleted"
            @save-toggled="handleSaveToggled"
          />
      </div>

      </main>

      <aside class="right-col">
        <RightSidebar />
      </aside>

    </div>
  </div>
</template>

<style scoped>
.feed-page {
  width: 100%;
  box-sizing: border-box;
}

.feed-layout {
  display: grid;
  grid-template-columns: 260px 1fr 300px;
  gap: 24px;
  align-items: start;
  margin-top: 24px;
}

.left-col,
.right-col {
  position: sticky;
  top: 88px;                
  max-height: calc(100vh - 100px);
  overflow-y: auto;
  scrollbar-width: none; 
  -ms-overflow-style: none;    
}

.left-col::-webkit-scrollbar,
.right-col::-webkit-scrollbar {
  display: none;              
}

.center-col {
  display: flex;
  flex-direction: column;
  gap: 16px;
}

.posts-container {
  display: flex;
  flex-direction: column;
  gap: 16px;
}

/* ➕ States styling */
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

.placeholder-card {
  background: #ffffff;
  border-radius: 18px;
  padding: 20px;
  border: 1px solid #f1f5f9;
  color: #64748b;
}
</style>