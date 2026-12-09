<script setup>
import { ref, onMounted, watch } from 'vue'
import PostCard from '~/components/feed/PostCard.vue'
import LeftMenu from '~/components/common/LeftMenu.vue'
import RightSidebar from '~/components/common/RightSidebar.vue'

const route = useRoute()
const { apiFetch } = useApi()
const config = useRuntimeConfig()

useHead({ title: `#${route.params.tag}` })

const posts = ref([])
const loading = ref(true)
const errorMessage = ref('')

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
    isSaved: p.is_saved || false,
    sharedPost: p.shared_post ? mapPost(p.shared_post) : null
  }
}

async function fetchHashtagPosts() {
  loading.value = true
  errorMessage.value = ''
  try {
    const res = await apiFetch(`/posts/hashtag/${route.params.tag}`)
    posts.value = res.data.posts.map(mapPost)
  } catch (e) {
    errorMessage.value = e?.data?.message || 'Failed to load posts'
  } finally {
    loading.value = false
  }
}

function handleDeleted(postId) {
  posts.value = posts.value.filter(p => p.id !== postId)
}

onMounted(fetchHashtagPosts)
watch(() => route.params.tag, fetchHashtagPosts)
</script>

<template>
  <div class="hashtag-page">
    <div class="hashtag-layout">
      <aside class="left-col">
        <LeftMenu />
      </aside>

      <main class="center-col">
        <h1 class="hashtag-title">#{{ route.params.tag }}</h1>

        <div v-if="loading" class="state-box">Loading posts...</div>
        <div v-else-if="errorMessage" class="state-box">{{ errorMessage }}</div>
        <div v-else-if="posts.length === 0" class="state-box">No posts found for #{{ route.params.tag }}</div>

        <div v-else class="posts-container">
          <PostCard
            v-for="post in posts"
            :key="post.id"
            :post="post"
            @deleted="handleDeleted"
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
.hashtag-page {
  width: 100%;
  box-sizing: border-box;
}

.hashtag-layout {
  display: grid;
  grid-template-columns: 260px 1fr 300px;
  gap: 24px;
  align-items: start;
  margin-top: 24px;
}

.hashtag-title {
  font-size: 22px;
  font-weight: 800;
  color: #0f172a;
  margin: 0 0 16px 0;
}

.posts-container {
  display: flex;
  flex-direction: column;
  gap: 16px;
}

.state-box {
  text-align: center;
  padding: 40px;
  background: #ffffff;
  border-radius: 18px;
  border: 1px solid #f1f5f9;
  color: #64748b;
}

@media (max-width: 900px) {
  .hashtag-layout {
    grid-template-columns: 1fr;
  }
}
</style>