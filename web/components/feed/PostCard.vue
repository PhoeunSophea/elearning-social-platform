<script setup>
import { ref, computed, onMounted, onUnmounted, nextTick } from 'vue'
import { Vue3Lottie } from 'vue3-lottie'
import { activeVideoEl } from '../../composables/useActiveVideo.js'
import ShareModal from './ShareModal.vue'
import EditPostModal from './EditPostModal.vue'
import Swal from 'sweetalert2'


const props = defineProps({
  post: {
    type: Object,
    required: true
  }
})

const emit = defineEmits(['shared', 'deleted', 'save-toggled', 'updated'])

//fetch time
const { apiFetch } = useApi()
const nowTick = ref(Date.now())
let timer = null

onMounted(() => {
  timer = setInterval(() => {
    nowTick.value = Date.now()
  }, 60000)
  setupViewObserver()
  setupVideoAutoPlayPause() 
})

onUnmounted(() => {
  clearInterval(timer)
  viewObserver?.disconnect()  
  clearTimeout(viewTimer)     
  videoVisibilityObserver?.disconnect()
  document.body.style.overflow = ''
})

const displayTime = computed(() => {
  nowTick.value
  const diff = (Date.now() - new Date(props.post.createdAtRaw).getTime()) / 1000
  if (diff < 60) return 'just now'
  if (diff < 3600) return `${Math.floor(diff / 60)} minutes ago`
  if (diff < 86400) return `${Math.floor(diff / 3600)} hours ago`
  return `${Math.floor(diff / 86400)} days ago`
})

// See more / See less
const CONTENT_LIMIT = 300
const isExpanded = ref(false)

const isLongContent = computed(() => {
  return (props.post.content || '').length > CONTENT_LIMIT
})

function toggleExpand() {
  isExpanded.value = !isExpanded.value
}

function splitHashtags(text) {
  if (!text) return []
  const parts = []
 
  const regex = /([#@][\p{L}\p{N}\p{M}_\u200B\u200C\u200D]+)/gu
  let lastIndex = 0
  let m
  while ((m = regex.exec(text)) !== null) {
    if (m.index > lastIndex) {
      parts.push({ type: 'plain', value: text.slice(lastIndex, m.index) })
    }
    const token = m[1]
    parts.push({ type: token.startsWith('#') ? 'hashtag' : 'mention', value: token })
    lastIndex = regex.lastIndex
  }
  if (lastIndex < text.length) {
    parts.push({ type: 'plain', value: text.slice(lastIndex) })
  }
  return parts
}

function stripHtml(html) {
  if (!html) return ''
  if (typeof document === 'undefined') return html
  const tmp = document.createElement('div')
  tmp.innerHTML = html
  return tmp.textContent || tmp.innerText || ''
}

function goToHashtag(tag) {
  const clean = tag.replace(/^#/, '').replace(/[\u200B\u200C\u200D]/g, '')
  navigateTo(`/hashtag/${encodeURIComponent(clean)}`)
}

async function goToMention(mention) {
  const username = mention.replace(/^@/, '').replace(/[\u200B\u200C\u200D]/g, '')
  try {
    const res = await apiFetch(`/users/?q=${encodeURIComponent(username)}&paging_options[perpage]=5`)
    const users = res.data.users || []
    const match = users.find(u => u.user_name.toLowerCase() === username.toLowerCase())
    if (!match) return 

    if (currentUser.value?.id === match.id) {
      navigateTo('/profile')
    } else {
      navigateTo(`/profile/${match.id}`)
    }
  } catch (e) {
    console.error('Resolve mention error:', e)
  }
}

// code 
const parsedContent = computed(() => {
  const raw = props.post.content || ''
  const content = (isLongContent.value && !isExpanded.value)
    ? raw.slice(0, CONTENT_LIMIT).trimEnd() + '...'
    : raw
  const parts = []
  const regex = /```([\s\S]*?)```/g
  let lastIndex = 0
  let match

  while ((match = regex.exec(content)) !== null) {
    if (match.index > lastIndex) {
      const textChunk = content.slice(lastIndex, match.index)
      if (textChunk.trim()) parts.push({ type: 'text', value: textChunk })
    }
    parts.push({ type: 'code', value: match[1].trim() })
    lastIndex = regex.lastIndex
  }

  if (lastIndex < content.length) {
    const textChunk = content.slice(lastIndex)
    if (textChunk.trim()) parts.push({ type: 'text', value: textChunk })
  }

  return parts
})

const config = useRuntimeConfig()

const { getStickerById } = useStickers()


const { avatarUrl: myAvatarUrl } = useCurrentUser()

/* View count state */
const viewCount = ref(props.post.viewsCount || 0)
const hasCountedView = ref(false)
const postCardRef = ref(null)
let viewObserver = null
let viewTimer = null
let videoVisibilityObserver = null 

async function countView() {
  if (hasCountedView.value) return
  hasCountedView.value = true
  viewCount.value += 1
  try {
    await apiFetch(`/posts/${props.post.id}/view`, { method: 'POST' })
  } catch (e) {
    console.error('Increment view error:', e)
  }
}

function setupViewObserver() {
  if (!postCardRef.value || hasCountedView.value) return

  viewObserver = new IntersectionObserver(
    (entries) => {
      entries.forEach((entry) => {
        if (entry.isIntersecting) {
          viewTimer = setTimeout(() => {
            countView()
            viewObserver?.disconnect()
          }, 1000)
        } else {
          clearTimeout(viewTimer)
        }
      })
    },
    { threshold: 0.5 } 
  )

  viewObserver.observe(postCardRef.value)
}

/*for AutoPause */
function setupVideoAutoPlayPause() {
  if (!postCardRef.value) return

  videoVisibilityObserver = new IntersectionObserver(
    (entries) => {
      entries.forEach((entry) => {
        const vid = feedVideoRef.value
        if (!vid) return

        if (entry.isIntersecting) {
         
          if (vid.paused) {
            vid.muted = true       
            vid.play().catch(() => {}) 
            activeVideoEl.value = vid
          }
        } else {
        
          if (!vid.paused) {
            vid.pause()
          }
        }
      })
    },
    { threshold: 0.5 }
  )

  videoVisibilityObserver.observe(postCardRef.value)
}

/* Share state */
const shareCount = ref(props.post.sharesCount || 0)
const showShareModal = ref(false)

function openShareModal() {
  showShareModal.value = !showShareModal.value
}

function onShared(payload) {
  shareCount.value += 1
  showShareModal.value = false
  emit('shared', {
    originalPost: props.post,      
    note: payload?.note || ''
  })
}
/* Save state */
const isSaved = ref(props.post.isSaved || false)
const saveLoading = ref(false)
const baseSaveCount = props.post.savesCount || 0

const saveCount = computed(() => baseSaveCount + (isSaved.value ? 1 : 0))

async function toggleSave() {
  if (saveLoading.value) return
  saveLoading.value = true

  const previous = isSaved.value
  isSaved.value = !isSaved.value 

  try {
    if (isSaved.value) {
      await apiFetch(`/posts/${props.post.id}/save`, { method: 'POST' })
    } else {
      await apiFetch(`/posts/${props.post.id}/save`, { method: 'DELETE' })
    }
    emit('save-toggled', { postId: props.post.id, isSaved: isSaved.value })
  } catch (e) {
    console.error('Toggle save error:', e)
    isSaved.value = previous // rollback on failure
  } finally {
    saveLoading.value = false
  }
}

/* Delete post state */
const showPostMenu = ref(false)
const isDeleting = ref(false)

function togglePostMenu() {
  showPostMenu.value = !showPostMenu.value
}

function closePostMenu() {
  showPostMenu.value = false
}

const showEditModal = ref(false)

function openEditModal() {
  closePostMenu()
  showEditModal.value = true
}

function onPostUpdated(updatedPost) {
  const base = config.public.apiBase || ''
  const toFullUrl = (path) => {
    if (!path) return path
    return path.startsWith('http') ? path : base + path
  }

  props.post.content = updatedPost.content
  props.post.images = (updatedPost.images || []).map(toFullUrl)
  props.post.video = updatedPost.video_url ? toFullUrl(updatedPost.video_url) : null

  emit('updated', props.post)
}

//deletepost with animation
async function deletePost() {
  closePostMenu()

  const result = await Swal.fire({
    html: `
      <div style="display:flex;flex-direction:column;align-items:center;gap:6px;">
        <div style="width:64px;height:64px;border-radius:50%;background:#fef2f2;display:flex;align-items:center;justify-content:center;margin-bottom:8px;">
          <svg xmlns="http://www.w3.org/2000/svg" width="28" height="28" viewBox="0 0 24 24" fill="none" stroke="#e11d48" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
            <polyline points="3 6 5 6 21 6"/>
            <path d="M19 6l-1 14a2 2 0 0 1-2 2H8a2 2 0 0 1-2-2L5 6"/>
            <path d="M10 11v6"/><path d="M14 11v6"/>
          </svg>
        </div>
        <span style="font-size:17px;font-weight:700;color:#1e293b;">Delete this post?</span>
        <span style="font-size:13px;color:#64748b;">This post will be permanently deleted and cannot be recovered</span>
      </div>
    `,
    showCancelButton: true,
    confirmButtonText: 'Delete',
    cancelButtonText: 'Cancel',
    reverseButtons: true,
    buttonsStyling: false,
    customClass: {
      popup: 'kf-swal-popup',
      confirmButton: 'kf-swal-confirm',
      cancelButton: 'kf-swal-cancel',
      actions: 'kf-swal-actions'
    }
  })

  if (!result.isConfirmed) return

  isDeleting.value = true
  try {
    await apiFetch(`/posts/${props.post.id}`, { method: 'DELETE' })
    emit('deleted', props.post.id)

    Swal.fire({
      html: `
        <div style="display:flex;flex-direction:column;align-items:center;gap:6px;">
          <div style="width:56px;height:56px;border-radius:50%;background:#eff6ff;display:flex;align-items:center;justify-content:center;margin-bottom:4px;">
            <svg xmlns="http://www.w3.org/2000/svg" width="26" height="26" viewBox="0 0 24 24" fill="none" stroke="#0066ff" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
              <polyline points="20 6 9 17 4 12"/>
            </svg>
          </div>
          <span style="font-size:15px;font-weight:600;color:#1e293b;">Post deleted successfully</span>
        </div>
      `,
      showConfirmButton: false,
      timer: 1500,
      customClass: { popup: 'kf-swal-popup' }
    })
  } catch (e) {
    console.error('Delete post error:', e)
    Swal.fire({
      html: `
        <div style="display:flex;flex-direction:column;align-items:center;gap:6px;">
          <span style="font-size:15px;font-weight:600;color:#e11d48;">Failed to delete post</span>
          <span style="font-size:13px;color:#64748b;">Please try again</span>
        </div>
      `,
      customClass: {
        popup: 'kf-swal-popup',
        confirmButton: 'kf-swal-confirm',
        actions: 'kf-swal-actions'
      },
      buttonsStyling: false,
      confirmButtonText: 'OK'
    })
  } finally {
    isDeleting.value = false
  }
}

//Video preview state

const feedVideoRef = ref(null)
const isVideoPlaying = ref(false)

async function toggleFeedVideo() {
  const vid = feedVideoRef.value
  if (!vid) return
  
  if (activeVideoEl.value && activeVideoEl.value !== vid) {
    activeVideoEl.value.pause()
  }
  vid.muted = false
  vid.controls = true
  try {
    await vid.play()
    activeVideoEl.value = vid
  } catch (e) {
    console.error('Play blocked:', e)
  }
}

function onFeedVideoEnded() {
  isVideoPlaying.value = false
  if (activeVideoEl.value === feedVideoRef.value) {
    activeVideoEl.value = null
  }
}

//preview photo post
const showPreview = ref(false)
const previewIndex = ref(0)

function openPreview(index) {
  previewIndex.value = index
  showPreview.value = true
}

function closePreview() {
  showPreview.value = false
}

function nextPreview() {
  if (previewIndex.value < props.post.images.length - 1) {
    previewIndex.value += 1
  }
}

function prevPreview() {
  if (previewIndex.value > 0) {
    previewIndex.value -= 1
  }
}

function onPreviewKeydown(e) {
  if (e.key === 'Escape') closePreview()
  if (e.key === 'ArrowRight') nextPreview()
  if (e.key === 'ArrowLeft') prevPreview()
}

/*  Reaction state  */
const currentReaction = ref(props.post.myReaction || null)
const reactionCount = ref(props.post.reactionsCount || 0)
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

async function selectReaction(type) {
  showReactionPicker.value = false

  const wasReacted = !!currentReaction.value
  const oldType = currentReaction.value

  try {
    if (currentReaction.value === type) {
      await apiFetch(`/posts/${props.post.id}/react`, { method: 'DELETE' })
      currentReaction.value = null
      reactionCount.value = Math.max(0, reactionCount.value - 1)
    } else {
      await apiFetch(`/posts/${props.post.id}/react`, {
        method: 'POST',
        body: { reaction_type: type }
      })
      if (!wasReacted) reactionCount.value += 1
      currentReaction.value = type
    }
  } catch (e) {
    console.error('React error:', e)
    currentReaction.value = oldType
  }
}

function quickReact() {
  selectReaction(currentReaction.value || 'like')
}

const showComments = ref(false)
const comments = ref([])
const commentsLoading = ref(false)
const newCommentText = ref('')
const replyingTo = ref(null)
const replyText = ref('')

function timeAgoShort(dateStr) {
  const diff = (Date.now() - new Date(dateStr).getTime()) / 1000
  if (diff < 60) return 'now'
  if (diff < 3600) return `${Math.floor(diff / 60)}m`
  if (diff < 86400) return `${Math.floor(diff / 3600)}h`
  return `${Math.floor(diff / 86400)}d`
}

function commentAuthorName(c) {
  return `${c.first_name || ''} ${c.last_name || ''}`.trim() || c.user_name
}

function commentAvatarUrl(c) {
  return c.avatar_url ? `${config.public.apiBase}${c.avatar_url}` : 'https://i.pravatar.cc/150'
}

async function toggleComments() {
  showComments.value = !showComments.value

  if (showComments.value) {
    document.body.style.overflow = 'hidden'
    if (comments.value.length === 0) {
      await fetchComments()
    }
  } else {
    document.body.style.overflow = ''
  }
}

async function fetchComments() {
  commentsLoading.value = true
  try {
    const res = await apiFetch(`/posts/${props.post.id}/comments`)
    comments.value = res.data || []
  } catch (e) {
    console.error('Fetch comments error:', e)
  } finally {
    commentsLoading.value = false
  }
}

async function submitComment() {
  if (!newCommentText.value.trim()) return
  try {
    await apiFetch(`/posts/${props.post.id}/comments`, {
      method: 'POST',
      body: { content: newCommentText.value }
    })
    newCommentText.value = ''
    await fetchComments()
  } catch (e) {
    console.error('Submit comment error:', e)
  }
}

function startReply(comment) {
  replyingTo.value = { commentId: comment.id, userName: commentAuthorName(comment) }
  replyText.value = ''
}

function cancelReply() {
  replyingTo.value = null
  replyText.value = ''
}

async function submitReply() {
  if (!replyText.value.trim() || !replyingTo.value) return
  try {
    const contentWithMention = `${replyingTo.value.userName}::${replyText.value}`   
    await apiFetch(`/posts/${props.post.id}/comments`, {
      method: 'POST',
      body: { content: contentWithMention, parent_id: replyingTo.value.commentId }
    })
    cancelReply()
    await fetchComments()
  } catch (e) {
    console.error('Submit reply error:', e)
  }
}

function parseCommentContent(content) {
  const match = content?.match(/^(.+?)::(.*)$/s)   
  if (match) {
    return { mention: match[1], text: match[2] }
  }
  return { mention: null, text: content }
}

// Local like state 
const commentLikes = ref({})

function toggleCommentLike(commentId) {
  commentLikes.value[commentId] = !commentLikes.value[commentId]
}

function isCommentLiked(commentId) {
  return !!commentLikes.value[commentId]
}

// ➕ Delete comment (own comment only)
const deletingCommentId = ref(null)

function isOwnComment(c) {
  return currentUser.value?.id === c.user_id
}

async function deleteComment(commentId) {
  const result = await Swal.fire({
    title: 'Delete this comment?',
    text: 'This action cannot be undone.',
    icon: 'warning',
    showCancelButton: true,
    confirmButtonText: 'Delete',
    cancelButtonText: 'Cancel',
    reverseButtons: true,
    buttonsStyling: false,
    customClass: {
      popup: 'kf-swal-popup',
      confirmButton: 'kf-swal-confirm',
      cancelButton: 'kf-swal-cancel',
      actions: 'kf-swal-actions'
    }
  })
  if (!result.isConfirmed) return

  deletingCommentId.value = commentId
  try {
    await apiFetch(`/posts/comments/${commentId}`, { method: 'DELETE' })
    await fetchComments()
  } catch (e) {
    console.error('Delete comment error:', e)
    Swal.fire({
      title: 'Failed to delete comment',
      icon: 'error',
      customClass: { popup: 'kf-swal-popup', confirmButton: 'kf-swal-confirm', actions: 'kf-swal-actions' },
      buttonsStyling: false,
      confirmButtonText: 'OK'
    })
  } finally {
    deletingCommentId.value = null
  }
}

//  Follow state
const { user: currentUser } = useCurrentUser()
const isFollowing = ref(props.post.isFollowing)
const isFollowedBy = ref(props.post.isFollowedBy)
const followLoading = ref(false)

// hide button follow for ur post
const isOwnPost = computed(() => currentUser.value?.id === props.post.userId)

const authorProfileLink = computed(() =>
  isOwnPost.value ? '/profile' : `/profile/${props.post.userId}`
)

//  Author Hover Card
const config2 = config 
const showAuthorPopup = ref(false)
const authorPopupData = ref(null)
const authorPopupLoading = ref(false)
let hoverTimeout = null
let leaveTimeout = null

function buildAuthorImg(path) {
  if (!path) return null
  return `${config.public.apiBase}${path}`
}

async function fetchAuthorPopupData() {
  if (authorPopupData.value || authorPopupLoading.value) return
  authorPopupLoading.value = true
  try {
    const res = await apiFetch(`/users/${props.post.userId}/profile`)
    authorPopupData.value = res.data
  } catch (e) {
    console.error('Fetch author popup error:', e)
  } finally {
    authorPopupLoading.value = false
  }
}

function onAuthorMouseEnter() {
  clearTimeout(leaveTimeout)
  hoverTimeout = setTimeout(() => {
    showAuthorPopup.value = true
    fetchAuthorPopupData()
  }, 300)
}

function onAuthorMouseLeave() {
  clearTimeout(hoverTimeout)
  leaveTimeout = setTimeout(() => {
    showAuthorPopup.value = false
  }, 200)
}

async function togglePopupFollow() {
  if (!authorPopupData.value) return
  try {
    if (isFollowing.value) {
      await apiFetch(`/users/${props.post.userId}/follow`, { method: 'DELETE' })
      isFollowing.value = false
    } else {
      await apiFetch(`/users/${props.post.userId}/follow`, { method: 'POST' })
      isFollowing.value = true
    }
  } catch (e) {
    console.error('Popup follow toggle error:', e)
  }
}
// End Author Hover Card 


async function toggleFollow() {
  followLoading.value = true
  try {
    if (isFollowing.value) {
      await apiFetch(`/users/${props.post.userId}/follow`, { method: 'DELETE' })
      isFollowing.value = false
    } else {
      await apiFetch(`/users/${props.post.userId}/follow`, { method: 'POST' })
      isFollowing.value = true
    }
  } catch (e) {
    console.error('Follow toggle error:', e)
  } finally {
    followLoading.value = false
  }
}

</script>

<template>
  <div class="post-card" ref="postCardRef">

    <!-- Post Header -->
    <div class="post-header">
      <div
        class="author-info"
        @mouseenter="onAuthorMouseEnter"
        @mouseleave="onAuthorMouseLeave"
      >
        <div class="author-hover-wrapper">
          <NuxtLink :to="authorProfileLink">
            <img :src="post.avatar || 'https://via.placeholder.com/40'" alt="Avatar" class="avatar" />
          </NuxtLink>

          <!-- Author Hover Popup -->
          <div v-if="showAuthorPopup" class="author-popup" @mouseenter="onAuthorMouseEnter" @mouseleave="onAuthorMouseLeave">
            <div
              class="popup-cover"
              :style="authorPopupData?.cover_url ? {
                backgroundImage: `url(${buildAuthorImg(authorPopupData.cover_url)})`,
                backgroundSize: 'cover',
                backgroundPosition: 'center top'
              } : {}"
            ></div>
            <div class="popup-body">
              <img :src="post.avatar || 'https://via.placeholder.com/40'" alt="Avatar" class="popup-avatar" />
              <h4 class="popup-name">{{ post.authorName }}</h4>
              <span class="popup-username" v-if="authorPopupData">@{{ authorPopupData.user_name }}</span>

              <div class="popup-actions">
                <button
                  v-if="!isOwnPost"
                  class="popup-follow-btn"
                  :class="{ following: isFollowing }"
                  @click="togglePopupFollow"
                >
                  {{ isFollowing ? 'Following' : 'Follow' }}
                </button>
                <NuxtLink :to="authorProfileLink" class="popup-view-btn">
                  View Profile
                </NuxtLink>
              </div>
            </div>
          </div>
        </div>

        <div class="author-meta">
          <NuxtLink :to="authorProfileLink" class="author-name-link">
            <h4 class="author-name">{{ post.authorName }}</h4>
          </NuxtLink>
          <span class="post-time">{{ displayTime }}</span>
        </div>
      </div>

      <div class="header-right">
        <button
          v-if="!isOwnPost"
          class="follow-btn"
          :class="{ following: isFollowing }"
          :disabled="followLoading"
          @click="toggleFollow"
        >
          {{ isFollowing ? 'Following' : (isFollowedBy ? 'Follow Back' : 'Follow') }}
        </button>

        <div v-if="isOwnPost" class="post-menu-wrapper" v-click-outside="closePostMenu">
          <button class="post-menu-btn" @click="togglePostMenu">
            <svg xmlns="http://www.w3.org/2000/svg" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
              <circle cx="12" cy="5" r="1.5"/>
              <circle cx="12" cy="12" r="1.5"/>
              <circle cx="12" cy="19" r="1.5"/>
            </svg>
          </button>

         <div v-if="showPostMenu" class="post-menu-dropdown">
            <button class="post-menu-item edit" @click="openEditModal">
             <svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                <path d="M21.174 6.812a1 1 0 0 0-3.986-3.987L3.842 16.174a2 2 0 0 0-.5.83l-1.321 4.352a.5.5 0 0 0 .623.622l4.353-1.32a2 2 0 0 0 .83-.497z"/>
                <path d="m15 5 4 4"/>
              </svg>
              Edit Post
            </button>
            <button class="post-menu-item delete" :disabled="isDeleting" @click="deletePost">
              <svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                <polyline points="3 6 5 6 21 6"/>
                <path d="M19 6l-1 14a2 2 0 0 1-2 2H8a2 2 0 0 1-2-2L5 6"/>
                <path d="M10 11v6"/><path d="M14 11v6"/>
                <path d="M9 6V4a1 1 0 0 1 1-1h4a1 1 0 0 1 1 1v2"/>
              </svg>
              {{ isDeleting ? 'Deleting...' : 'Delete' }}
            </button>
          </div>
        </div>

        <EditPostModal
          v-if="showEditModal"
          :post="post"
          :visible="showEditModal"
          @close="showEditModal = false"
          @updated="onPostUpdated"
        />

      </div>

    </div>

    <!-- Post Body -->
    <div class="post-body">
     <div v-if="post.content" class="post-text">
      <template v-for="(part, i) in parsedContent" :key="i">

        <span v-if="part.type === 'text'" class="post-text-segment">
          <template v-for="(seg, si) in splitHashtags(part.value)" :key="si">
            <a
              v-if="seg.type === 'hashtag'"
              href="#"
              class="hashtag-link"
              @click.prevent="goToHashtag(seg.value)"
            >{{ seg.value }}</a>
            <a
              v-else-if="seg.type === 'mention'"
              href="#"
              class="hashtag-link"
              @click.prevent="goToMention(seg.value)"
            >{{ seg.value }}</a>
            <template v-else>{{ seg.value }}</template>
          </template>
        </span>

        <pre v-else class="post-code-block"><code>{{ part.value }}</code></pre>
      </template>
      <button
        v-if="isLongContent"
        type="button"
        class="see-more-btn"
        @click="toggleExpand"
      >
        {{ isExpanded ? 'See less...' : 'See more...' }}
      </button>
      </div>

    <!--  Stickers comes directly from post.stickers  -->
    <div v-if="post.stickers && post.stickers.length" class="post-sticker-grid">
      <div
        v-for="sid in post.stickers"
        :key="sid"
        class="post-sticker"
      >
        <ClientOnly>
          <Vue3Lottie
            v-if="getStickerById(sid)"
            :animationLink="getStickerById(sid).animation"
            :width="80"
            :height="80"
            :loop="true"
            :autoplay="true"
          />
        </ClientOnly>
      </div>
    </div>

  <!-- Video only -->
    <div v-if="post.video && (!post.images || post.images.length === 0)" class="video-thumbnail-wrapper" @click="toggleFeedVideo">
      <video
        ref="feedVideoRef"
        :src="post.video"
        class="post-video-thumb"
        muted
        preload="metadata"
        playsinline
        @ended="onFeedVideoEnded"
        @play="isVideoPlaying = true"
        @pause="isVideoPlaying = false"
      ></video>
      <div v-if="!isVideoPlaying" class="video-play-overlay">
        <svg xmlns="http://www.w3.org/2000/svg" width="28" height="28" viewBox="0 0 24 24" fill="#fff"><path d="M8 5v14l11-7z"/></svg>
      </div>
    </div>

    <!-- Video Images together — -->
   <div
      v-if="post.video && post.images && post.images.length > 0"
      class="post-media-grid has-video"
      :class="`grid-count-${Math.min(1 + post.images.length, 4)}`"
    >
      <div class="media-item video-thumbnail-wrapper" @click="toggleFeedVideo">
        <video
          ref="feedVideoRef"
          :src="post.video"
          class="post-media post-video-thumb-grid"
          muted
          preload="metadata"
          playsinline
          @ended="onFeedVideoEnded"
          @play="isVideoPlaying = true"
          @pause="isVideoPlaying = false"
        ></video>
        <div v-if="!isVideoPlaying" class="video-play-overlay">
          <svg xmlns="http://www.w3.org/2000/svg" width="28" height="28" viewBox="0 0 24 24" fill="#fff"><path d="M8 5v14l11-7z"/></svg>
        </div>
      </div>

      <div
        v-for="(img, index) in post.images.slice(0, 3)"
        :key="index"
        class="media-item"
        @click="openPreview(index)"
      >
        <img :src="img" alt="Post Image" class="post-media" />
        <div v-if="index === 2 && post.images.length > 3" class="more-overlay">
          +{{ post.images.length - 3 }}
        </div>
      </div>
    </div>

    <!-- Images only -->
    <div
      v-if="!post.video && post.images && post.images.length > 0"
      class="post-media-grid"
      :class="`grid-count-${Math.min(post.images.length, 4)}`"
    >
      <div
        v-for="(img, index) in post.images.slice(0, 4)"
        :key="index"
        class="media-item"
        @click="openPreview(index)"
      >
        <img :src="img" alt="Post Image" class="post-media" />
        <div v-if="index === 3 && post.images.length > 4" class="more-overlay">
          +{{ post.images.length - 4 }}
        </div>
      </div>
    </div>

     <!-- Shared Quote preview -->
      <div v-if="post.sharedQuote" class="shared-quote-preview">
        <div class="quote-mark">❝</div>
        <p class="shared-quote-content">{{ post.sharedQuote.content }}</p>
        <div class="shared-quote-footer">
          <img :src="post.sharedQuote.authorAvatar || 'https://i.pravatar.cc/150'" alt="" class="shared-quote-avatar" />
          <span class="shared-quote-author">{{ post.sharedQuote.authorName }}</span>
          <span class="shared-quote-category" v-if="post.sharedQuote.category">{{ post.sharedQuote.category }}</span>
        </div>
      </div>

      <!-- Shared Article preview -->
      <div v-if="post.sharedArticle" class="shared-article-preview" @click="navigateTo(`/articles/${post.sharedArticle.id}`)">
        <img
          v-if="post.sharedArticle.coverImage"
          :src="post.sharedArticle.coverImage"
          alt=""
          class="shared-article-cover"
        />
        <div class="shared-article-body">
          <h4 class="shared-article-title">{{ post.sharedArticle.title }}</h4>
          <p v-if="post.sharedArticle.description" class="shared-article-desc">{{ stripHtml(post.sharedArticle.description) }}</p>
          <div class="shared-article-footer">
            <img :src="post.sharedArticle.authorAvatar || 'https://i.pravatar.cc/150'" alt="" class="shared-article-avatar" />
            <span class="shared-article-author">{{ post.sharedArticle.authorName }}</span>
          </div>
        </div>
        </div>

      
      <!-- Shared/Reposted original post preview -->
      <div v-if="post.sharedPost" class="shared-post-preview">
        <div class="shared-header">
          <NuxtLink :to="post.sharedPost.userId === currentUser?.id ? '/profile' : `/profile/${post.sharedPost.userId}`">
            <img :src="post.sharedPost.avatar" alt="" class="shared-avatar" />
          </NuxtLink>
          <div class="shared-meta">
            <NuxtLink
              :to="post.sharedPost.userId === currentUser?.id ? '/profile' : `/profile/${post.sharedPost.userId}`"
              class="author-name-link"
            >
              <span class="shared-name">{{ post.sharedPost.authorName }}</span>
            </NuxtLink>
            <span class="shared-time">{{ post.sharedPost.createdAt }}</span>
          </div>
        </div>
        
        <p v-if="post.sharedPost.content" class="shared-content">{{ post.sharedPost.content }}</p>
        <img
          v-if="post.sharedPost.images && post.sharedPost.images.length > 0"
          :src="post.sharedPost.images[0]"
          alt=""
          class="shared-image"
        />
      </div>
    </div>

    <!-- Liked Profiles Bar -->
    <div v-if="post.likedUsers && post.likedUsers.length > 0" class="liked-profiles-bar">
      <div class="liked-users-container">
        <div class="avatar-group">
          <img
            v-for="(userAvatar, index) in post.likedUsers"
            :key="index"
            :src="userAvatar"
            alt="Liker"
            class="liker-avatar"
          />
        </div>
        <span class="liked-text">Liked</span>
      </div>
    </div>

    <!--  Footer Bar -->
    <div class="post-footer-bar">
      <div class="views-section">
        <span class="view-icon">
          <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" class="lucide lucide-eye-icon lucide-eye"><path d="M2.062 12.348a1 1 0 0 1 0-.696 10.75 10.75 0 0 1 19.876 0 1 1 0 0 1 0 .696 10.75 10.75 0 0 1-19.876 0"/><circle cx="12" cy="12" r="3"/></svg>
        </span>
        <span class="view-count">{{ viewCount }}</span>
      </div>

      <div class="clean-actions-group">

        <!-- Reaction -->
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

          <button class="clean-action-item" @click="quickReact">
            <span class="icon">
              <span
                v-if="currentReaction"
                class="lottie-scale-wrapper"
                :style="{ transform: `scale(${getReactionScale(currentReaction)})` }"
              >
                <ClientOnly>
                  <Vue3Lottie
                    :key="currentReaction"
                    :animationLink="getAnimationPath(currentReaction)"
                    :width="18"
                    :height="18"
                    :loop="true"
                    :autoplay="true"
                  />
                </ClientOnly>
              </span>
              <svg v-else xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" class="lucide lucide-heart-icon lucide-heart"><path d="M2 9.5a5.5 5.5 0 0 1 9.591-3.676.56.56 0 0 0 .818 0A5.49 5.49 0 0 1 22 9.5c0 2.29-1.5 4-3 5.5l-5.492 5.313a2 2 0 0 1-3 .019L5 15c-1.5-1.5-3-3.2-3-5.5"/></svg>
            </span>
            <span class="count">{{ reactionCount }}</span>
          </button>
        </div>

        <!-- Comment -->
        <button class="clean-action-item" @click="toggleComments">
          <span class="icon">
            <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" class="lucide lucide-message-circle-more-icon lucide-message-circle-more"><path d="M2.992 16.342a2 2 0 0 1 .094 1.167l-1.065 3.29a1 1 0 0 0 1.236 1.168l3.413-.998a2 2 0 0 1 1.099.092 10 10 0 1 0-4.777-4.719"/><path d="M8 12h.01"/><path d="M12 12h.01"/><path d="M16 12h.01"/></svg>
          </span>
          <span class="count">{{ post.commentsCount || 0 }}</span>
        </button>

        <button
          class="clean-action-item"
          :class="{ saved: isSaved }"
          @click="toggleSave"
        >
          <span class="icon">
            <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" :fill="isSaved ? '#0066ff' : 'none'" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" class="lucide lucide-bookmark-icon lucide-bookmark"><path d="M17 3a2 2 0 0 1 2 2v15a1 1 0 0 1-1.496.868l-4.512-2.578a2 2 0 0 0-1.984 0l-4.512 2.578A1 1 0 0 1 5 20V5a2 2 0 0 1 2-2z"/></svg>
          </span>
          <span class="count">{{ saveCount }}</span>
        </button>

      <div class="share-wrapper">
        <button class="clean-action-item" @click="openShareModal">
          <span class="icon">
            <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" class="lucide lucide-share2-icon lucide-share-2"><circle cx="18" cy="5" r="3"/><circle cx="6" cy="12" r="3"/><circle cx="18" cy="19" r="3"/><line x1="8.59" x2="15.42" y1="13.51" y2="17.49"/><line x1="15.41" x2="8.59" y1="6.51" y2="10.49"/></svg>
          </span>
          <span class="count">{{ shareCount }}</span>
        </button>

        <ShareModal
          :post="post"
          :visible="showShareModal"
          @close="showShareModal = false"
          @shared="onShared"
        />
      </div>
      </div>
    </div>

        <!-- Comment Modal Trigger removed inline, now opens via Teleport modal below -->
    <Teleport to="body">
      <div v-if="showComments" class="comment-modal-overlay" @click.self="toggleComments">
        <div class="comment-modal">

          <!-- Modal Header -->
          <div class="comment-modal-header">
            <h3>{{ post.authorName }}'s post</h3>
            <button class="comment-modal-close" @click="toggleComments">✕</button>
          </div>

          <!-- Scrollable body: post preview + comments -->
          <div class="comment-modal-body">

            <div class="comment-modal-post-preview">
              <div class="cmp-author-row">
                <img :src="post.avatar || 'https://via.placeholder.com/40'" class="cmp-avatar" />
                <div>
                  <div class="cmp-name">{{ post.authorName }}</div>
                  <div class="cmp-time">{{ displayTime }}</div>
                </div>
              </div>
              <p v-if="post.content" class="cmp-text">{{ post.content }}</p>
              <img
                v-if="post.images && post.images.length"
                :src="post.images[0]"
                class="cmp-image"
              />
              <div class="cmp-stats">
                <button type="button" class="cmp-stat-item" @click="quickReact">
                  <svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24" :fill="currentReaction ? '#ef4444' : 'none'" :stroke="currentReaction ? '#ef4444' : 'currentColor'" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M2 9.5a5.5 5.5 0 0 1 9.591-3.676.56.56 0 0 0 .818 0A5.49 5.49 0 0 1 22 9.5c0 2.29-1.5 4-3 5.5l-5.492 5.313a2 2 0 0 1-3 .019L5 15c-1.5-1.5-3-3.2-3-5.5"/></svg>
                  {{ reactionCount }}
                </button>
                <button type="button" class="cmp-stat-item" disabled>
                  <svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M2.992 16.342a2 2 0 0 1 .094 1.167l-1.065 3.29a1 1 0 0 0 1.236 1.168l3.413-.998a2 2 0 0 1 1.099.092 10 10 0 1 0-4.777-4.719"/><path d="M8 12h.01"/><path d="M12 12h.01"/><path d="M16 12h.01"/></svg>
                  {{ post.commentsCount || 0 }}
                </button>
              </div>
            </div>

            <div v-if="commentsLoading" class="comments-loading">Loading comments...</div>

            <div v-else class="comments-list">
        <div v-for="c in comments" :key="c.id" class="comment-item">

          <img :src="commentAvatarUrl(c)" :alt="commentAuthorName(c)" class="comment-avatar" />

          <div class="comment-body">
            <div class="comment-bubble">
              <span class="comment-author">{{ commentAuthorName(c) }}</span>
              <p class="comment-text">
                <span v-if="parseCommentContent(c.content).mention" class="mention-tag-inline">
                  {{ parseCommentContent(c.content).mention }}
                </span>
                {{ parseCommentContent(c.content).text }}
              </p>
            </div>

          <!--comment-->
          <div class="comment-meta">
            <!--  Like button -->
            <button
              class="comment-like-btn"
              :class="{ liked: isCommentLiked(c.id) }"
              @click="toggleCommentLike(c.id)"
            >
              <svg viewBox="0 0 24 24" :fill="isCommentLiked(c.id) ? '#ef4444' : 'none'" stroke="currentColor" stroke-width="2">
                <path d="M2 9.5a5.5 5.5 0 0 1 9.591-3.676.56.56 0 0 0 .818 0A5.49 5.49 0 0 1 22 9.5c0 2.29-1.5 4-3 5.5l-5.492 5.313a2 2 0 0 1-3 .019L5 15c-1.5-1.5-3-3.2-3-5.5"/>
              </svg>
            </button>
            <span class="comment-time">{{ timeAgoShort(c.created_at) }}</span>
            <button class="comment-reply-btn" @click="startReply(c)">Reply</button>
            <button
              v-if="isOwnComment(c)"
              class="comment-delete-btn"
              :disabled="deletingCommentId === c.id"
              @click="deleteComment(c.id)"
            >
              {{ deletingCommentId === c.id ? 'Deleting...' : 'Delete' }}
            </button>
          </div>

          <!--  Reply input -->
          <div v-if="replyingTo && replyingTo.commentId === c.id" class="reply-input-row">
            <div class="reply-input-box">
              <span class="mention-tag">{{ replyingTo.userName }}</span>
              <input
                v-model="replyText"
                type="text"
                placeholder="Write a reply..."
                @keyup.enter="submitReply"
              />
            </div>
            <button class="comment-send-btn" @click="submitReply">Send</button>
            <button class="comment-cancel-btn" @click="cancelReply">Cancel</button>
          </div>

            <div v-if="c.replies && c.replies.length > 0" class="replies-list">
              <div v-for="rep in c.replies" :key="rep.id" class="comment-item reply-item">
                <img :src="commentAvatarUrl(rep)" :alt="commentAuthorName(rep)" class="comment-avatar reply-avatar" />
                <div class="comment-body">
                  
                  <div class="comment-bubble">
                    <span class="comment-author">{{ commentAuthorName(rep) }}</span>
                    <p class="comment-text">
                      <span v-if="parseCommentContent(rep.content).mention" class="mention-tag-inline">
                        {{ parseCommentContent(rep.content).mention }}
                      </span>
                      {{ parseCommentContent(rep.content).text }}
                    </p>
                  </div>

                  <div class="comment-meta">
                    <span class="comment-time">{{ timeAgoShort(rep.created_at) }}</span>
                    <button
                      v-if="isOwnComment(rep)"
                      class="comment-delete-btn"
                      :disabled="deletingCommentId === rep.id"
                      @click="deleteComment(rep.id)"
                    >
                      {{ deletingCommentId === rep.id ? 'Deleting...' : 'Delete' }}
                    </button>
                  </div>

                </div>
              </div>
            </div>

          </div>
        </div>

              <div v-if="comments.length === 0" class="comments-empty">No comments yet</div>
      </div>
          </div>
          <!-- /comment-modal-body -->

          <!-- Sticky comment input -->
          <div class="comment-modal-input-row">
            <img :src="myAvatarUrl()" alt="You" class="comment-avatar" />
            <input
              v-model="newCommentText"
              type="text"
              placeholder="Write a comment..."
              @keyup.enter="submitComment"
            />
            <button class="comment-send-btn" @click="submitComment">Send</button>
          </div>

        </div>
        <!-- /comment-modal -->
      </div>
    </Teleport>

    <!-- Photo Preview Modal -->
    <Teleport to="body">
      <div
        v-if="showPreview"
        class="photo-preview-overlay"
        tabindex="0"
        @click.self="closePreview"
        @keydown="onPreviewKeydown"
      >
        <button class="preview-close-btn" @click="closePreview">✕</button>

        <button
          v-if="previewIndex > 0"
          class="preview-nav-btn preview-nav-left"
          @click.stop="prevPreview"
        >‹</button>

        <div class="preview-image-wrapper">
          <img
            :src="post.images[previewIndex]"
            alt="Preview"
            class="preview-image"
          />
        </div>

        <button
          v-if="previewIndex < post.images.length - 1"
          class="preview-nav-btn preview-nav-right"
          @click.stop="nextPreview"
        >›</button>

    <div v-if="post.images.length > 1" class="preview-counter">
          {{ previewIndex + 1 }} / {{ post.images.length }}
        </div>
      </div>
    </Teleport>
    </div>
</template>

<style scoped>

/*hover profile */
.author-hover-wrapper {
  position: relative;
}

.author-popup {
  position: absolute;
  top: 100%;
  left: 0;
  margin-top: 8px;
  width: 260px;
  background: #ffffff;
  border-radius: 16px;
  box-shadow: 0 12px 28px rgba(0, 0, 0, 0.15);
  z-index: 50;
  overflow: hidden;
}

.popup-cover {
  width: 100%;
  height: 80px;
  background: linear-gradient(135deg, #1e293b 0%, #2563eb 60%, #f59e0b 100%);
}

.popup-body {
  padding: 0 16px 16px;
  display: flex;
  flex-direction: column;
}

.popup-avatar {
  width: 64px;
  height: 64px;
  border-radius: 50%;
  object-fit: cover;
  border: 3px solid #ffffff;
  margin-top: -32px;
}

.popup-name {
  font-size: 15px;
  font-weight: 700;
  color: #1e293b;
  margin: 8px 0 0 0;
}

.popup-username {
  font-size: 13px;
  color: #64748b;
  margin-bottom: 12px;
}

.popup-actions {
  display: flex;
  gap: 8px;
  margin-top: 10px;
}

.popup-follow-btn {
  flex: 1;
  background: #2563eb;
  color: #ffffff;
  border: none;
  border-radius: 8px;
  padding: 8px 0;
  font-size: 13px;
  font-weight: 600;
  cursor: pointer;
}

.popup-follow-btn.following {
  background: #f1f5f9;
  color: #1e293b;
}

.popup-view-btn {
  flex: 1;
  text-align: center;
  background: #f1f5f9;
  color: #1e293b;
  border-radius: 8px;
  padding: 8px 0;
  font-size: 13px;
  font-weight: 600;
  text-decoration: none;
  cursor: pointer;
}

.popup-view-btn:hover {
  background: #e2e8f0;
}

/*end hover profile*/
.post-card {
  background: #ffffff;
  border-radius: 20px;
  padding: 24px;
  border: 1px solid #edf2f7;
  display: flex;
  flex-direction: column;
  gap: 16px;
  box-shadow: 0 2px 4px rgba(0, 0, 0, 0.02);
}

.post-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
}

.author-info {
  display: flex;
  align-items: center;
  gap: 12px;
}

.avatar {
  width: 44px;
  height: 44px;
  border-radius: 50%;
  object-fit: cover;
}

.author-meta {
  display: flex;
  flex-direction: column;
  gap: 2px;
}

.author-name {
  font-size: 15px;
  font-weight: 600;
  color: #1e293b;
  margin: 0;
}

.post-time {
  font-size: 12px;
  color: #64748b;
}

.header-right {
  display: flex;
  align-items: center;
  gap: 12px;
}

.follow-btn {
  background: #0066ff;
  border: none;
  padding: 6px 16px;
  border-radius: 20px;
  font-size: 13px;
  font-weight: 600;
  color: #f1f5f9;
  cursor: pointer;

}

.follow-btn.following {
  background: #ffffff;
  color: #2563eb;
  border: 1.5px solid #2563eb;
  border-radius: 20px;
  padding: 6px 16px;
}

.follow-btn:disabled {
  opacity: 0.6;
  cursor: not-allowed;
}

.post-body {
  display: flex;
  flex-direction: column;
  gap: 6px;
}

.post-text {
  font-size: 14px;
  color: #334155;
  margin: 0;
  line-height: 1.5;
  display: flex;
  flex-direction: column;
  gap: 10px;
}

.post-text-segment {
  white-space: pre-wrap;
  word-break: break-word;
}

.hashtag-link {
  color: #2563eb;
  font-weight: 600;
  text-decoration: none;
  cursor: pointer;
}

.hashtag-link:hover {
  text-decoration: underline;
}

/*  Code block display in feed */
.post-code-block {
  background: #1e293b;
  color: #e2e8f0;
  border-radius: 10px;
  padding: 14px 16px;
  overflow-x: auto;
  margin: 0;
}

.post-code-block code {
  font-family: 'Courier New', ui-monospace, monospace;
  font-size: 13px;
  line-height: 1.6;
  white-space: pre;
}
.post-sticker-grid {
  display: flex;
  flex-wrap: wrap;
  gap: 8px;
}

.post-media-grid {
  display: grid;
  gap: 4px;
}
/*viedo*/

.video-thumbnail-wrapper {
  position: relative;
  width: 100%;
  margin: 0 auto;
  border-radius: 15px;
  overflow: hidden;
  cursor: pointer;
  background: #000;
}

.post-video-thumb {
  width: 100%;
  max-height: 480px;
  display: block;
  object-fit: contain;
  background: #000;
}

.post-video-thumb-grid {
  width: 100%;
  height: 100%;
  display: block;
  object-fit: contain;
  background: #000;
}
.video-play-overlay {
  position: absolute;
  inset: 0;
  display: flex;
  align-items: center;
  justify-content: center;
  background: rgba(0, 0, 0, 0.2);
}

.video-play-overlay svg {
  background: rgba(0, 0, 0, 0.5);
  border-radius: 50%;
  padding: 14px;
}

/* ➕ Video in full preview modal */
.preview-video {
  max-width: 90vw;
  max-height: 90vh;
  border-radius: 8px;
}

.grid-count-1 {
  grid-template-columns: 1fr;
}
.grid-count-1 .post-media {
  max-height: 480px;
}

.grid-count-2 {
  grid-template-columns: 1fr 1fr;
}
.grid-count-2 .post-media {
  height: 280px;
}

.has-video.grid-count-2 .post-media {
  height: 280px;
}

.grid-count-3 {
  grid-template-columns: 1fr 1fr;
}
.grid-count-3 .post-media {
  height: 220px;
}

.grid-count-4 {
  grid-template-columns: 1fr 1fr;
  grid-template-rows: 1fr 1fr;
}
.grid-count-4 .post-media {
  height: 200px;
}

.media-item {
  position: relative;
  width: 100%;
  height: 100%;
  border-radius: 15px;
  overflow: hidden;
}

.post-media {
  width: 100%;
  height: 100%;
  object-fit: cover;
  display: block;
}


.post-video-thumb-grid:fullscreen {
  width: 100% !important;
  height: 100% !important;
  max-height: none !important;
  object-fit: contain !important;
}

/* Safari / older browsers */
.post-video-thumb-grid:-webkit-full-screen {
  width: 100% !important;
  height: 100% !important;
  object-fit: contain !important;
}

.more-overlay {
  position: absolute;
  inset: 0;
  background: rgba(0, 0, 0, 0.55);
  color: #ffffff;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 24px;
  font-weight: 700;
}

.liked-profiles-bar {
  display: flex;
  justify-content: flex-end;
  border-bottom: 1px solid #f1f5f9;
  padding-bottom: 12px;
}

.liked-users-container {
  display: flex;
  align-items: center;
  gap: 8px;
}

.avatar-group {
  display: flex;
  align-items: center;
}

.liker-avatar {
  width: 28px;
  height: 28px;
  border-radius: 50%;
  border: 2px solid #ffffff;
  object-fit: cover;
  margin-left: -10px;
}

.liker-avatar:first-child {
  margin-left: 0;
}

.liked-text {
  font-size: 14px;
  font-weight: 600;
  color: #64748b;
}

.post-footer-bar {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding-top: 4px;
}

.views-section {
  display: flex;
  align-items: center;
  gap: 6px;
  font-size: 14px;
  font-weight: 600;
  color: #475569;
}

.view-icon {
  position: relative;
  top: 2px;
  display: inline-flex;
  align-items: center;
}

.view-icon svg {
  width: 18px;
  height: 18px;
}

.clean-actions-group {
  display: flex;
  align-items: center;
  gap: 20px;
}

.clean-action-item {
  background: transparent;
  border: none;
  display: flex;
  align-items: center;
  gap: 6px;
  font-size: 14px;
  color: #64748b;
  cursor: pointer;
  padding: 4px;
  transition: color 0.2s;
}

.clean-action-item .icon svg {
  width: 18px;
  height: 18px;
}

.clean-action-item:hover {
  color: #0066ff;
}

.clean-action-item .icon {
  font-size: 8px;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  position: relative;
  top: 1px;
}
/*save */
.clean-action-item.saved {
  color: #0066ff;
}

.clean-action-item.saved .icon {
  animation: savePop 0.3s ease;
}

@keyframes savePop {
  0% { transform: scale(1); }
  40% { transform: scale(1.3); }
  100% { transform: scale(1); }
}

/* Reaction picker */
.reaction-wrapper {
  position: relative;
}

.share-wrapper {
  position: relative;
}

.reaction-picker {
  position: absolute;
  bottom: 100%;
  left: 50%;
  transform: translateX(-50%);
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

/* Comment Modal (Facebook style popup) */
.comment-modal-overlay {
  position: fixed;
  inset: 0;
  background: rgba(0, 0, 0, 0.6);
  z-index: 1000;
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 20px;
}

.comment-modal {
  background: #ffffff;
  border-radius: 16px;
  width: 100%;
  max-width: 560px;
  max-height: 85vh;
  display: flex;
  flex-direction: column;
  overflow: hidden;
  box-shadow: 0 20px 50px rgba(0, 0, 0, 0.3);
}

.comment-modal-header {
  display: flex;
  align-items: center;
  justify-content: center;
  position: relative;
  padding: 16px;
  border-bottom: 1px solid #f1f5f9;
}

.comment-modal-header h3 {
  font-size: 16px;
  font-weight: 700;
  color: #1e293b;
  margin: 0;
}

.comment-modal-close {
  position: absolute;
  right: 16px;
  top: 50%;
  transform: translateY(-50%);
  background: #f1f5f9;
  border: none;
  width: 32px;
  height: 32px;
  border-radius: 50%;
  cursor: pointer;
  font-size: 14px;
  color: #475569;
}

.comment-modal-close:hover {
  background: #e2e8f0;
}

.comment-modal-body {
  overflow-y: auto;
  padding: 16px 20px;
  flex: 1;
  display: flex;
  flex-direction: column;
  gap: 14px;
}

.comment-modal-post-preview {
  border-bottom: 1px solid #f1f5f9;
  padding-bottom: 14px;
  display: flex;
  flex-direction: column;
  gap: 10px;
}

.cmp-author-row {
  display: flex;
  align-items: center;
  gap: 10px;
}

.cmp-avatar {
  width: 40px;
  height: 40px;
  border-radius: 50%;
  object-fit: cover;
}

.cmp-name {
  font-size: 14px;
  font-weight: 700;
  color: #1e293b;
}

.cmp-time {
  font-size: 12px;
  color: #94a3b8;
}

.cmp-text {
  font-size: 14px;
  color: #334155;
  margin: 0;
}

.cmp-image {
  width: 100%;
  max-height: 320px;
  object-fit: cover;
  border-radius: 12px;
}

.cmp-stats {
  display: flex;
  gap: 20px;
  font-size: 14px;
  font-weight: 600;
  color: #64748b;
}

.cmp-stat-item {
  display: flex;
  align-items: center;
  gap: 6px;
  background: transparent;
  border: none;
  font-size: 14px;
  font-weight: 600;
  color: #64748b;
  cursor: pointer;
  padding: 4px;
  transition: color 0.2s;
}

.cmp-stat-item:hover:not(:disabled) {
  color: #0066ff;
}

.cmp-stat-item:disabled {
  cursor: default;
  opacity: 0.85;
}

.comment-modal-input-row {
  display: flex;
  align-items: center;
  gap: 10px;
  padding: 14px 20px;
  border-top: 1px solid #f1f5f9;
}

.comment-modal-input-row input {
  flex: 1;
  border: 1px solid #e2e8f0;
  background: #f8fafc;
  border-radius: 20px;
  padding: 8px 14px;
  font-size: 13px;
  outline: none;
}



/* Comment section */
.comments-section {
  border-top: 1px solid #f1f5f9;
  padding-top: 16px;
  display: flex;
  flex-direction: column;
  gap: 14px;
}

.comment-input-row {
  display: flex;
  align-items: center;
  gap: 10px;
}

.comment-avatar {
  width: 32px;
  height: 32px;
  border-radius: 50%;
  object-fit: cover;
  flex-shrink: 0;
}

.comment-input-row input {
  flex: 1;
  border: 1px solid #e2e8f0;
  background: #f8fafc;
  border-radius: 20px;
  padding: 8px 14px;
  font-size: 13px;
  outline: none;
}

.comment-send-btn {
  background: #0066ff;
  color: #ffffff;
  border: none;
  padding: 8px 14px;
  border-radius: 16px;
  font-size: 12px;
  font-weight: 600;
  cursor: pointer;
}

.comment-cancel-btn {
  background: #f1f5f9;
  color: #64748b;
  border: none;
  padding: 8px 12px;
  border-radius: 16px;
  font-size: 12px;
  cursor: pointer;
}

.comments-loading,
.comments-empty {
  text-align: center;
  color: #94a3b8;
  font-size: 13px;
  padding: 12px;
}

.comments-list {
  display: flex;
  flex-direction: column;
  gap: 12px;
}

.comment-item {
  display: flex;
  gap: 10px;
}

.comment-body {
  flex: 1;
}

.comment-bubble {
  background: #f8fafc;
  border-radius: 14px;
  padding: 8px 14px;
  display: inline-block;
}

.comment-author {
  font-size: 13px;
  font-weight: 700;
  color: #1e293b;
  display: block;
}

.comment-text {
  font-size: 13px;
  color: #334155;
  margin: 2px 0 0 0;
}

.comment-meta {
  display: flex;
  align-items: center;
  gap: 10px;
  margin-top: 4px;
  padding-left: 14px;
}

.comment-time {
  font-size: 11px;
  color: #94a3b8;
}

.comment-reply-btn {
  background: transparent;
  border: none;
  outline: none;
  box-shadow: none;
  appearance: none;
  -webkit-appearance: none;
  font-size: 11px;
  font-weight: 600;
  color: #64748b;
  cursor: pointer;
  padding: 0;
  margin: 0;
}

.comment-reply-btn:hover {
  color: #0066ff;
}

.comment-delete-btn {
  background: none;
  border: none;
  font-size: 11px;
  font-weight: 600;
  color: #94a3b8;
  cursor: pointer;
  padding: 0;
}

.comment-delete-btn:hover {
  color: #e11d48;
}

.comment-delete-btn:disabled {
  opacity: 0.6;
  cursor: not-allowed;
}

.reply-input-row {
  display: flex;
  align-items: center;
  gap: 8px;
  margin-top: 8px;
}

.replies-list {
  display: flex;
  flex-direction: column;
  gap: 10px;
  margin-top: 10px;
  padding-left: 20px;
  border-left: 2px solid #f1f5f9;
}

.reply-avatar {
  width: 26px;
  height: 26px;
}

/*comment and reply */
.comment-like-btn {
  background: none;
  border: none;
  cursor: pointer;
  padding: 0;
  display: inline-flex;
  align-items: center;
  transition: transform 0.15s ease;
}

.comment-like-btn svg {
  width: 14px;
  height: 14px;
  color: #94a3b8;
}

.comment-like-btn.liked svg {
  color: #ef4444;
}

.comment-like-btn:hover {
  transform: scale(1.15);
}

/* ➕ Reply mention tag (ខៀវ) */
.reply-input-box {
  flex: 1;
  display: flex;
  align-items: center;
  gap: 6px;
  border: 1px solid #e2e8f0;
  background: #f8fafc;
  border-radius: 20px;
  padding: 6px 6px 6px 14px;
}

.mention-tag {
  color: #2563eb;
  font-weight: 700;
  font-size: 13px;
  white-space: nowrap;
  flex-shrink: 0;
}

.reply-input-box input {
  flex: 1;
  border: none;
  background: transparent;
  outline: none;
  font-size: 13px;
  padding: 4px 0;
}
.mention-tag-inline {
  color: #2563eb;
  font-weight: 700;
  margin-right: 4px;
}

/* Photo Preview Modal */
.media-item {
  cursor: pointer;
}

.photo-preview-overlay {
  position: fixed;
  inset: 0;
  background: rgba(0, 0, 0, 0.9);
  z-index: 1000;
  display: flex;
  align-items: center;
  justify-content: center;
  outline: none;
}

.preview-image-wrapper {
  width: 90vw;
  height: 90vh;
  display: flex;
  align-items: center;
  justify-content: center;
}

.preview-image {
  width: 100%;
  height: 100%;
  object-fit: contain;
  border-radius: 8px;
}

.preview-close-btn {
  position: absolute;
  top: 20px;
  right: 24px;
  background: rgba(255, 255, 255, 0.15);
  border: none;
  color: #ffffff;
  font-size: 20px;
  width: 40px;
  height: 40px;
  border-radius: 50%;
  cursor: pointer;
  display: flex;
  align-items: center;
  justify-content: center;
  transition: background 0.2s;
}

.preview-close-btn:hover {
  background: rgba(255, 255, 255, 0.3);
}

.preview-nav-btn {
  position: absolute;
  top: 50%;
  transform: translateY(-50%);
  background: rgba(255, 255, 255, 0.15);
  border: none;
  color: #ffffff;
  font-size: 32px;
  width: 48px;
  height: 48px;
  border-radius: 50%;
  cursor: pointer;
  display: flex;
  align-items: center;
  justify-content: center;
  transition: background 0.2s;
}

.preview-nav-btn:hover {
  background: rgba(255, 255, 255, 0.3);
}

.preview-nav-left {
  left: 24px;
}

.preview-nav-right {
  right: 24px;
}

.preview-counter {
  position: absolute;
  bottom: 24px;
  left: 50%;
  transform: translateX(-50%);
  color: #ffffff;
  font-size: 14px;
  font-weight: 600;
  background: rgba(0, 0, 0, 0.4);
  padding: 4px 14px;
  border-radius: 16px;
}


.shared-post-preview {
  border: 1px solid #e2e8f0;
  border-radius: 14px;
  padding: 12px;
  margin-top: 6px;
}

.shared-post-preview {
  border: 1px solid #e2e8f0;
  border-radius: 14px;
  padding: 12px;
  margin-top: 6px;
}

.shared-quote-preview {
  border: 1px solid #dbeafe;
  background: linear-gradient(135deg, #eff6ff 0%, #f8fafc 100%);
  border-radius: 16px;
  padding: 20px;
  margin-top: 6px;
  position: relative;
}

.shared-article-preview {
  border: 1px solid #e2e8f0;
  border-radius: 16px;
  overflow: hidden;
  margin-top: 6px;
  cursor: pointer;
  transition: box-shadow 0.15s ease;
}

.shared-article-preview:hover {
  box-shadow: 0 4px 16px rgba(15, 23, 42, 0.08);
}

.shared-article-cover {
  width: 100%;
  height: 200px;
  object-fit: cover;
  display: block;
}

.shared-article-body {
  padding: 14px 16px;
}

.shared-article-title {
  font-size: 16px;
  font-weight: 700;
  color: #0f172a;
  margin: 0 0 6px 0;
}

.shared-article-desc {
  font-size: 13px;
  color: #64748b;
  margin: 0 0 12px 0;
  display: -webkit-box;
  /* -webkit-line-clamp: 2; */
  -webkit-box-orient: vertical;
  overflow: hidden;
}

.shared-article-footer {
  display: flex;
  align-items: center;
  gap: 8px;
}

.shared-article-avatar {
  width: 24px;
  height: 24px;
  border-radius: 50%;
  object-fit: cover;
}

.shared-article-author {
  font-size: 12px;
  font-weight: 700;
  color: #334155;
}

.quote-mark {
  font-size: 32px;
  color: #93c5fd;
  font-weight: 800;
  line-height: 1;
  margin-bottom: 6px;
}

.shared-quote-content {
  font-size: 16px;
  font-weight: 600;
  color: #1e293b;
  line-height: 1.5;
  margin: 0 0 14px 0;
}

.shared-quote-footer {
  display: flex;
  align-items: center;
  gap: 8px;
}

.shared-quote-avatar {
  width: 26px;
  height: 26px;
  border-radius: 50%;
  object-fit: cover;
}

.shared-quote-author {
  font-size: 13px;
  font-weight: 700;
  color: #334155;
}

.shared-quote-category {
  margin-left: auto;
  font-size: 11px;
  font-weight: 700;
  color: #2563eb;
  background: #dbeafe;
  padding: 3px 10px;
  border-radius: 999px;
}

.shared-header {
  display: flex;
  align-items: center;
  gap: 8px;
}

.shared-avatar {
  width: 28px;
  height: 28px;
  border-radius: 50%;
  object-fit: cover;
}

.shared-meta {
  display: flex;
  flex-direction: column;
}

.shared-name {
  font-size: 13px;
  font-weight: 700;
  color: #1e293b;
}

.shared-time {
  font-size: 11px;
  color: #94a3b8;
}

.shared-content {
  font-size: 13px;
  color: #334155;
  margin: 8px 0 0 0;
}

.shared-image {
  width: 100%;
  aspect-ratio: 16 / 10;
  object-fit: cover;
  border-radius: 10px;
  margin-top: 8px;
  display: block;
}
/*seeles seemore */
.see-more-btn {
  background: none;
  border: none;
  padding: 0;
  color: #64748b;
  font-size: 14px;
  font-weight: 700;
  cursor: pointer;
  align-self: flex-start;
}

.see-more-btn:hover {
  text-decoration: underline;
  color: #0066ff;
}

/*delete psot */
.post-menu-wrapper {
  position: relative;
}

.post-menu-btn {
  background: transparent;
  border: none;
  color: #64748b;
  cursor: pointer;
  padding: 6px;
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  transition: background 0.2s;
}

.post-menu-btn:hover {
  background: #f1f5f9;
}
.post-menu-dropdown {
  position: absolute;
  right: 0;
  top: 40px;
  background: #ffffff;
  border: 1px solid #edf2f7;
  border-radius: 16px;
  box-shadow: 0 12px 28px rgba(0, 0, 0, 0.15);
  min-width: 180px;
  z-index: 30;
  overflow: hidden;
  padding: 6px;
  display: flex;
  flex-direction: column;
  gap: 2px;
}

.post-menu-item {
  display: flex;
  align-items: center;
  gap: 10px;
  width: 100%;
  padding: 10px 12px;
  border: none;
  background: none;
  text-align: left;
  font-size: 14px;
  font-weight: 600;
  cursor: pointer;
  border-radius: 10px;
  transition: background 0.15s ease;
}

.post-menu-item svg {
  width: 15px;
  height: 15px;
  flex-shrink: 0;
  padding: 7px;
  box-sizing: content-box;
  border-radius: 50%;
  stroke-width: 2.2;
}

.post-menu-item.edit svg {
  background: #eff6ff;
  color: #0066ff;
}

.post-menu-item.delete svg {
  background: #fef2f2;
  color: #e11d48;
}

.post-menu-item.edit:hover {
  background: #eff6ff;
}

.post-menu-item.delete:hover {
  background: #fef2f2;
}

.post-menu-item.edit {
  color: #0066ff;
}

.post-menu-item.delete {
  color: #e11d48;
}

.post-menu-item:disabled {
  opacity: 0.6;
  cursor: not-allowed;
}

:global(.kf-swal-popup) {
  border-radius: 24px !important;
  padding: 32px 28px !important;
  font-family: inherit;
}

:global(.kf-swal-actions) {
  gap: 10px;
  margin-top: 20px !important;
}

:global(.kf-swal-confirm) {
  background: #e11d48 !important;
  color: #ffffff !important;
  border: none !important;
  padding: 10px 24px !important;
  border-radius: 20px !important;
  font-size: 14px !important;
  font-weight: 600 !important;
  cursor: pointer !important;
}

:global(.kf-swal-confirm:hover) {
  background: #be123c !important;
}

:global(.kf-swal-cancel) {
  background: #f1f5f9 !important;
  color: #475569 !important;
  border: none !important;
  padding: 10px 24px !important;
  border-radius: 20px !important;
  font-size: 14px !important;
  font-weight: 600 !important;
  cursor: pointer !important;
}

:global(.kf-swal-cancel:hover) {
  background: #e2e8f0 !important;
}

.author-name-link {
  text-decoration: none;
  color: inherit;
}

.author-name-link:hover .author-name {
  text-decoration: underline;
}


</style>
 