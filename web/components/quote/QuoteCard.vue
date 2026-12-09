<script setup>
import { ref, onMounted, onUnmounted, computed } from 'vue'
import { Vue3Lottie } from 'vue3-lottie'

const props = defineProps({
  quote: { type: Object, required: true }
})

const emit = defineEmits(['removed', 'liked'])

function timeAgo(dateStr) {
  const diff = (Date.now() - new Date(dateStr).getTime()) / 1000
  if (diff < 60) return 'just now'
  if (diff < 3600) return `${Math.floor(diff / 60)} minutes ago`
  if (diff < 86400) return `${Math.floor(diff / 3600)} hours ago`
  return `${Math.floor(diff / 86400)} days ago`
}

function formatViews(n) {
  if (n >= 1000) return `${(n / 1000).toFixed(1)}K`
  return n
}

// ---- Reaction picker ----
const showReactionPicker = ref(false)

const reactions = [
  { key: 'like', label: 'like', color: '#f59e0b', animation: '/animations/like.json' },
  { key: 'love', label: 'Love', color: '#e11d48', animation: '/animations/love.json' },
  { key: 'smile', label: 'smile', color: '#f59e0b', animation: '/animations/smile.json' },
  { key: 'wow',label: 'wow', color: '#f59e0b',  animation: '/animations/wow.json' },
  { key: 'inlove', label: 'inlove', color: '#2563eb', animation: '/animations/inlove.json' },
  { key: 'haha', label: 'haha', color: '#f59e0b', animation: '/animations/haha.json' },
  
]

const currentReaction = computed(() => {
  if (!props.quote.myReaction) return null
  return reactions.find(r => r.key === props.quote.myReaction)
})

const { apiFetch } = useApi()

async function pickReaction(key) {
  const prevReaction = props.quote.myReaction
  const prevLiked = props.quote.liked
  const prevLikes = props.quote.likes

  // Optimistic update
  props.quote.myReaction = key
  props.quote.liked = true
  if (!prevLiked) props.quote.likes += 1
  showReactionPicker.value = false

  try {
    await apiFetch(`/quotes/${props.quote.id}/react`, {
      method: 'POST',
      body: { reaction_type: key }
    })
  } catch (e) {
    // Rollback on failure
    props.quote.myReaction = prevReaction
    props.quote.liked = prevLiked
    props.quote.likes = prevLikes
    console.error('React error:', e)
  }
}

async function toggleLike() {
  if (props.quote.liked) {
    const prevLikes = props.quote.likes
    props.quote.liked = false
    props.quote.myReaction = null
    props.quote.likes -= 1
    try {
      await apiFetch(`/quotes/${props.quote.id}/react`, { method: 'DELETE' })
    } catch (e) {
      props.quote.liked = true
      props.quote.likes = prevLikes
      console.error('Unreact error:', e)
    }
  } else {
    pickReaction('like')
  }
}

let pressTimer = null
let hoverTimer = null
let hideTimer = null

function startPress() {
  pressTimer = setTimeout(() => {
    showReactionPicker.value = true
  }, 400)
}
function cancelPress() {
  clearTimeout(pressTimer)
}

function startHover() {
  clearTimeout(hideTimer)
  hoverTimer = setTimeout(() => {
    showReactionPicker.value = true
  }, 300)
}

function cancelHover() {
  clearTimeout(hoverTimer)
  // delay hiding a bit so user can move mouse into the picker
  hideTimer = setTimeout(() => {
    showReactionPicker.value = false
  }, 250)
}

function keepPickerOpen() {
  clearTimeout(hideTimer)
}

// ---- Share menu ----
const showShareMenu = ref(false)
function toggleShareMenu() {
  showShareMenu.value = !showShareMenu.value
  showOptionsMenu.value = false
}

const shareLoading = ref(false)

async function shareToFeed() {
  showShareMenu.value = false
  if (shareLoading.value) return
  shareLoading.value = true
  try {
    await apiFetch(`/posts/share-quote/${props.quote.id}`, { method: 'POST' })
    alert('Shared to your feed!')
  } catch (e) {
    console.error('Share to feed error:', e)
    alert('Failed to share. Please try again.')
  } finally {
    shareLoading.value = false
  }
}

function sendAsMessage() {
  console.log('send as message', props.quote.id)
  showShareMenu.value = false
}
function shareTelegram() {
  window.open(`https://t.me/share/url?text=${encodeURIComponent(props.quote.text)}`, '_blank')
  showShareMenu.value = false
}
function shareWhatsapp() {
  window.open(`https://wa.me/?text=${encodeURIComponent(props.quote.text)}`, '_blank')
  showShareMenu.value = false
}
function copyLink() {
  navigator.clipboard.writeText(`${window.location.origin}/quote/${props.quote.id}`)
  showShareMenu.value = false
}

// ---- Options menu (⋯) ----
const showOptionsMenu = ref(false)
function toggleOptionsMenu() {
  showOptionsMenu.value = !showOptionsMenu.value
  showShareMenu.value = false
}

function notInterested() {
  showOptionsMenu.value = false
  emit('removed', props.quote.id)
}
function blockUser() {
  showOptionsMenu.value = false
  emit('removed', props.quote.id)
}
function reportQuote() {
  showOptionsMenu.value = false
  console.log('reported', props.quote.id)
}

// ---- Close menus on outside click ----
const cardRef = ref(null)
function handleOutsideClick(e) {
  if (cardRef.value && !cardRef.value.contains(e.target)) {
    showShareMenu.value = false
    showOptionsMenu.value = false
    showReactionPicker.value = false
  }
}


onMounted(() => {
  document.addEventListener('click', handleOutsideClick)
  incrementView()
})
onUnmounted(() => document.removeEventListener('click', handleOutsideClick))

async function incrementView() {
  const viewedKey = 'viewed_quotes'
  const VIEW_EXPIRY_MS = 24 * 60 * 60 * 1000 

  try {
    const stored = JSON.parse(localStorage.getItem(viewedKey) || '{}')
    const lastViewedAt = stored[props.quote.id]
    const now = Date.now()

    if (lastViewedAt && now - lastViewedAt < VIEW_EXPIRY_MS) {
      return
    }

    await apiFetch(`/quotes/${props.quote.id}/view`, { method: 'POST' })
    props.quote.views += 1

    stored[props.quote.id] = now
    localStorage.setItem(viewedKey, JSON.stringify(stored))
  } catch (e) {
    console.error('Increment view error:', e)
  }
}

/*hover profile */
const showProfilePopup = ref(false)
let profileHoverTimer = null
let profileHideTimer = null

function openProfilePopup() {
  clearTimeout(profileHideTimer)
  profileHoverTimer = setTimeout(() => {
    showProfilePopup.value = true
  }, 300)
}

function closeProfilePopup() {
  clearTimeout(profileHoverTimer)
  profileHideTimer = setTimeout(() => {
    showProfilePopup.value = false
  }, 200)
}

function keepProfilePopupOpen() {
  clearTimeout(profileHideTimer)
}

function goToProfile() {
  showProfilePopup.value = false
  navigateTo(`/profile/${props.quote.userId}`)
}

async function handleFollow() {
  try {
    await apiFetch(`/users/${props.quote.userId}/follow`, { method: 'POST' })
    props.quote.isFollowing = true
  } catch (e) {
    console.error('Follow error:', e)
  }
}
/*end hover profile*/

</script>

<template>
  <div class="quote-card" ref="cardRef">

    <div class="quote-card-top">
      <h3 class="quote-title">{{ quote.title }}</h3>

      <div class="options-wrapper">
        <button class="icon-btn-sm" @click.stop="toggleOptionsMenu">
          <svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
            <circle cx="12" cy="5" r="1"/><circle cx="12" cy="12" r="1"/><circle cx="12" cy="19" r="1"/>
          </svg>
        </button>

        <div v-if="showOptionsMenu" class="options-dropdown">
          <button class="option-item" @click.stop="notInterested">
            <span class="opt-icon">😐</span> Not interested
          </button>
          <button class="option-item" @click.stop="blockUser">
            <span class="opt-icon">🚫</span> Blocked user
          </button>
          <button class="option-item danger" @click.stop="reportQuote">
            <span class="opt-icon">⚠️</span> Report
          </button>
        </div>
      </div>
    </div>

    <div class="quote-text-wrapper">
        <svg class="quote-mark quote-mark-open" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor">
            <path d="M9.983 3v7.391c0 5.704-3.731 9.57-8.983 10.609l-.995-2.151c2.432-.917 3.995-3.638 3.995-5.849h-4v-10h9.983zm14.017 0v7.391c0 5.704-3.748 9.571-9 10.609l-.996-2.151c2.433-.917 3.996-3.638 3.996-5.849h-4v-10h10z"/>
        </svg>
        <p class="quote-text">{{ quote.text }}</p>
        
        </div>

    <div class="quote-card-footer">
     <div class="quote-user profile-hover-wrapper" @mouseenter="openProfilePopup" @mouseleave="closeProfilePopup">
        <div class="avatar-ring-sm">
            <img :src="quote.avatar" alt="avatar" class="quote-avatar" />
        </div>
        <div>
            <div class="quote-username">{{ quote.authorName }}</div>
            <div class="quote-meta">{{ formatViews(quote.views) }} views · {{ timeAgo(quote.createdAtRaw) }}</div>
        </div>

        <!-- Profile hover card -->
        <div
            v-if="showProfilePopup"
            class="profile-popup"
            @mouseenter="keepProfilePopupOpen"
            @mouseleave="closeProfilePopup"
        >
            <div class="profile-popup-avatar">
            <img :src="quote.avatar" alt="avatar" />
            </div>
            <div class="profile-popup-name">{{ quote.authorName }}</div>
            <div class="profile-popup-handle">@{{ quote.authorUsername || quote.authorName.toLowerCase().replace(/\s+/g, '') }}</div>

            <div class="profile-popup-actions">
            <button
                class="profile-popup-follow"
                :class="{ following: quote.isFollowing }"
                @click.stop="handleFollow"
            >
                {{ quote.isFollowing ? 'Following' : 'Follow' }}
            </button>
            <button class="profile-popup-view" @click.stop="goToProfile">View Profile</button>
            </div>
        </div>
        </div>

      <div class="quote-actions">

        <!-- Like button with reaction picker -->
        <div class="like-wrapper">

          <div v-if="showReactionPicker" class="reaction-picker" @mouseenter="keepPickerOpen" @mouseleave="cancelHover">
            <button v-for="r in reactions" :key="r.key" class="reaction-btn" @click.stop="pickReaction(r.key)">
                <ClientOnly>
                <Vue3Lottie
                    :animationLink="r.animation"
                    :width="28"
                    :height="28"
                    :loop="true"
                    :autoplay="true"
                />
                </ClientOnly>
            </button>
          </div>

           <button
                class="quote-action-btn like-btn"
                :class="{ liked: quote.liked }"
                :style="currentReaction ? { color: currentReaction.color, background: `${currentReaction.color}15`, borderColor: `${currentReaction.color}40` } : {}"
                @click.stop="toggleLike"
                @mouseenter="startHover"
                @mouseleave="cancelHover"
                @touchstart="startPress"
                @touchend="cancelPress"
            >
           <span v-if="quote.myReaction && quote.myReaction !== 'like'" class="mini-reaction">
            <ClientOnly>
                <Vue3Lottie
                :animationLink="currentReaction?.animation"
                :width="16"
                :height="16"
                :loop="true"
                :autoplay="true"
                />
            </ClientOnly>
            </span>
            <svg v-else xmlns="http://www.w3.org/2000/svg" width="16" height="16" viewBox="0 0 24 24" :fill="quote.liked ? '#2563eb' : 'none'" stroke="currentColor" stroke-width="2">
            <path d="M7 10v12"/><path d="M15 5.88 14 10h5.83a2 2 0 0 1 1.92 2.56l-2.33 8A2 2 0 0 1 17.5 22H4a2 2 0 0 1-2-2v-8a2 2 0 0 1 2-2h2.76a2 2 0 0 0 1.79-1.11L12 2a3.13 3.13 0 0 1 3 3.88Z"/>
            </svg>
            <span class="like-label">{{ currentReaction ? currentReaction.label : 'Like' }}</span>
          </button>
        </div>

        <!-- Share button with share menu -->
        <div class="share-wrapper">
          <button class="quote-action-btn" @click.stop="toggleShareMenu">
            <svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
              <path d="M4 12v8a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2v-8"/>
              <polyline points="16 6 12 2 8 6"/>
              <line x1="12" y1="2" x2="12" y2="15"/>
            </svg>
          </button>

          <div v-if="showShareMenu" class="share-dropdown">
            <button class="share-item" @click.stop="shareToFeed">
              <span class="share-icon feed">📤</span> Share to feed
            </button>
            <button class="share-item" @click.stop="sendAsMessage">
              <span class="share-icon msg">💬</span> Send as a message
            </button>
            <button class="share-item" @click.stop="shareTelegram">
            <span class="share-icon telegram-icon">
                <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" width="18" height="18">
                <circle cx="12" cy="12" r="12" fill="#29A9EA"/>
                <path fill="#fff" d="M17.72 6.83c.24-.99-.35-1.38-1.02-1.14L4.86 10.2c-.87.34-.86.83-.16 1.05l2.98.93 6.9-4.35c.32-.21.61-.09.37.12l-5.58 5.04-.21 2.98c.3 0 .43-.14.6-.3l1.44-1.39 2.99 2.2c.55.31.94.15 1.08-.5l1.95-9.15z"/>
                </svg>
            </span> Telegram
            </button>
            <button class="share-item" @click.stop="shareWhatsapp">
              <span class="share-icon whatsapp">📱</span> Whatsapp
            </button>
            <button class="share-item" @click.stop="copyLink">
              <span class="share-icon copy">🔗</span> Copy link
            </button>
          </div>
        </div>

      </div>
    </div>

  </div>
</template>

<style scoped>

/*profile hover*/
.profile-hover-wrapper {
  position: relative;
  cursor: pointer;
}

.profile-popup {
  position: absolute;
  top: 100%;
  left: 0;

  background: #ffffff;
  border: 1px solid #f1f5f9;
  border-radius: 16px;
  box-shadow: 0 12px 32px rgba(15, 23, 42, 0.15);
  padding: 16px;
  width: 220px;
  z-index: 100;
}

.profile-popup-avatar {
  width: 56px;
  height: 56px;
  border-radius: 50%;
  overflow: hidden;
  margin-bottom: 10px;
  border: 2px solid #2563eb;
}

.profile-popup-avatar img {
  width: 100%;
  height: 100%;
  object-fit: cover;
}

.profile-popup-name {
  font-size: 15px;
  font-weight: 800;
  color: #0f172a;
}

.profile-popup-handle {
  font-size: 13px;
  color: #94a3b8;
  margin-bottom: 14px;
}

.profile-popup-actions {
  display: flex;
  gap: 8px;
}

.profile-popup-follow {
  flex: 1;
  background: #2563eb;
  color: #ffffff;
  border: none;
  border-radius: 10px;
  padding: 8px 0;
  font-size: 13px;
  font-weight: 700;
  cursor: pointer;
}

.profile-popup-follow.following {
  background: #f1f5f9;
  color: #64748b;
}

.profile-popup-view {
  flex: 1;
  background: #f1f5f9;
  color: #334155;
  border: none;
  border-radius: 10px;
  padding: 8px 0;
  font-size: 13px;
  font-weight: 700;
  cursor: pointer;
}
/*end profile hover */

.quote-text-wrapper {
  position: relative;
  padding: 4px 6px 8px 6px;
  margin-bottom: 14px;
}

.quote-mark {
  width: 18px;
  height: 18px;
  color: #93c5fd;
  opacity: 0.9;
  flex-shrink: 0;
}

.quote-mark-open {
  margin-bottom: 2px;
}

.quote-mark-close {
  margin-top: 4px;
  margin-left: auto;
  display: block;
  transform: scaleX(-1) scaleY(-1);
}

.quote-text {
  font-size: 14.5px;
  color: #475569;
  line-height: 1.7;
  margin: 0;
  font-style: normal;
}

.quote-card {
  background: #ffffff;
  border: 1px solid #f1f5f9;
  border-radius: 18px;
  padding: 20px;
  position: relative;
}

.quote-card-top {
  display: flex;
  align-items: flex-start;
  justify-content: space-between;
  margin-bottom: 8px;
}

.quote-title {
  font-size: 16px;
  font-weight: 700;
  color: #0f172a;
  margin: 0;
}

.quote-text {
  font-size: 14px;
  color: #475569;
  line-height: 1.6;
  margin: 0 0 16px 0;
}

.quote-card-footer {
  display: flex;
  align-items: center;
  justify-content: space-between;
  border-top: 1px solid #f1f5f9;
  padding-top: 14px;
}

.quote-user {
  display: flex;
  align-items: center;
  gap: 10px;
}

.quote-avatar {
  width: 36px;
  height: 36px;
  border-radius: 50%;
  object-fit: cover;
}

.quote-username {
  font-size: 13px;
  font-weight: 700;
  color: #0f172a;
}

.quote-meta {
  font-size: 12px;
  color: #94a3b8;
}

.quote-actions {
  display: flex;
  align-items: center;
  gap: 10px;
}

.quote-action-btn {
  display: flex;
  align-items: center;
  gap: 6px;
  background: #f8fafc;
  border: none;
  border-radius: 10px;
  padding: 8px 14px;
  font-size: 13px;
  font-weight: 600;
  color: #64748b;
  cursor: pointer;
  transition: background 0.15s ease;
}

.quote-action-btn:hover {
  background: #f1f5f9;
}

.like-btn.liked {
  color: #2563eb;
  background: #eff6ff;
}

.like-label {
  font-weight: 700;
}

/* icon-only button (⋯) */
.icon-btn-sm {
  background: none;
  border: none;
  cursor: pointer;
  color: #94a3b8;
  padding: 4px;
  border-radius: 8px;
}
.icon-btn-sm:hover {
  background: #f1f5f9;
}

/* Options dropdown */
.options-wrapper {
  position: relative;
}

.options-dropdown {
  position: absolute;
  right: 0;
  top: 32px;
  background: #ffffff;
  border: 1px solid #f1f5f9;
  border-radius: 12px;
  box-shadow: 0 8px 20px rgba(0,0,0,0.1);
  min-width: 180px;
  z-index: 50;
  overflow: hidden;
}

.option-item {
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
.option-item:hover {
  background: #f8fafc;
}
.option-item.danger {
  color: #e11d48;
}

.opt-icon {
  font-size: 14px;
}

/* Like + reaction picker */
.like-wrapper {
  position: relative;
}

.reaction-picker {
  position: absolute;
  bottom: 42px;
  left: -80px;
  background: #ffffff;
  border: 1px solid #f1f5f9;
  border-radius: 30px;
  box-shadow: 0 8px 20px rgba(0,0,0,0.12);
  padding: 6px 8px;
  display: flex;
  gap: 4px;
  z-index: 50;
}

.reaction-btn {
  background: none;
  border: none;
  cursor: pointer;
  transition: transform 0.15s ease;
  padding: 4px;
  width: 32px;
  height: 32px;
  display: flex;
  align-items: center;
  justify-content: center;
}
.reaction-btn:hover {
  transform: scale(1.3);
}

.mini-reaction {
  width: 16px;
  height: 16px;
  display: inline-flex;
  align-items: center;
  justify-content: center;
}

/* Share dropdown */
.share-wrapper {
  position: relative;
}

.share-dropdown {
  position: absolute;
  right: 0;
  bottom: 42px;
  background: #ffffff;
  border: 1px solid #f1f5f9;
  border-radius: 12px;
  box-shadow: 0 8px 20px rgba(0,0,0,0.12);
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

.share-icon {
  font-size: 12px;
  display: flex;
  align-items: center;
  justify-content: center;
}

</style>