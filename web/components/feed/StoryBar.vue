<script setup>
import { ref, onMounted, onUnmounted, computed, watch } from 'vue'
import Swal from 'sweetalert2'
import { Vue3Lottie } from 'vue3-lottie'

const { user, fetchCurrentUser, avatarUrl } = useCurrentUser()
const { storyGroups, loading, posting, fetchStories, postStory, deleteStory, toggleLike: toggleLikeApi } = useStory()

const fileInput = ref(null)

// ➕Viewed story trackinge
const VIEWED_STORAGE_KEY = 'viewed-story-ids'

function loadViewedIds() {
  try {
    return new Set(JSON.parse(localStorage.getItem(VIEWED_STORAGE_KEY) || '[]'))
  } catch {
    return new Set()
  }
}

const viewedStoryIds = ref(loadViewedIds())

function markStoryViewed(storyId) {
  if (viewedStoryIds.value.has(storyId)) return
  viewedStoryIds.value.add(storyId)
  viewedStoryIds.value = new Set(viewedStoryIds.value)
  localStorage.setItem(VIEWED_STORAGE_KEY, JSON.stringify([...viewedStoryIds.value]))
}

function isGroupViewed(group) {
  return group.stories.every(s => viewedStoryIds.value.has(s.id))
}


function triggerFileInput() {
  fileInput.value?.click()
}

async function handleFileSelected(e) {
  const file = e.target.files?.[0]
  if (!file) return

  try {
    await postStory(file)
  } catch (err) {
    alert('Failed to post story. Please try again.')
  } finally {
    e.target.value = ''
  }
}


// Story viewer state
const showViewer = ref(false)
const activeGroupIndex = ref(0)
const activeStoryIndex = ref(0)

const STORY_DURATION = 5000   // ➕ 5 seconds per image story
let storyTimer = null

//  Play/Pause control for video stories
const videoRef = ref(null)
const isPaused = ref(false)

function togglePause() {
  isPaused.value = !isPaused.value
  if (isPaused.value) {
    clearStoryTimer()
    videoRef.value?.pause()
  } else {
    startStoryTimer()
    videoRef.value?.play()
  }
}

function clearStoryTimer() {
  if (storyTimer) {
    clearTimeout(storyTimer)
    storyTimer = null
  }
}

function startStoryTimer() {
  clearStoryTimer()

  const currentStory = storyGroups.value[activeGroupIndex.value]?.stories[activeStoryIndex.value]
  if (!currentStory) return

  //  Video stories advance on their own via @ended, so skip the timer for those
  if (currentStory.mediaType === 'video') return

  storyTimer = setTimeout(() => {
    nextStory()
  }, STORY_DURATION)
}

function openViewer(groupIndex) {
  activeGroupIndex.value = groupIndex
  activeStoryIndex.value = 0
  showViewer.value = true
  startStoryTimer()  
}

function closeViewer() {
  clearStoryTimer()
  showViewer.value = false
  showMoreMenu.value = false
}

onUnmounted(() => {
  clearStoryTimer()
})

function nextStory() {
  const group = storyGroups.value[activeGroupIndex.value]
  if (activeStoryIndex.value < group.stories.length - 1) {
    activeStoryIndex.value += 1
  } else if (activeGroupIndex.value < storyGroups.value.length - 1) {
    activeGroupIndex.value += 1
    activeStoryIndex.value = 0
  } else {
    closeViewer()
    return   
  }
  startStoryTimer()   
}

function prevStory() {
  if (activeStoryIndex.value > 0) {
    activeStoryIndex.value -= 1
  } else if (activeGroupIndex.value > 0) {
    activeGroupIndex.value -= 1
    activeStoryIndex.value = storyGroups.value[activeGroupIndex.value].stories.length - 1
  }
  startStoryTimer()   // restart timer
}

watch([activeGroupIndex, activeStoryIndex], () => {
  isPaused.value = false

  // Mark the currently visible story as viewed
  const story = storyGroups.value[activeGroupIndex.value]?.stories[activeStoryIndex.value]
  if (story) markStoryViewed(story.id)
}, { immediate: true })


function storyTimeAgo(dateStr) {
  const diff = (Date.now() - new Date(dateStr).getTime()) / 1000
  if (diff < 3600) return `${Math.max(1, Math.floor(diff / 60))}m`
  if (diff < 86400) return `${Math.floor(diff / 3600)}h`
  return `${Math.floor(diff / 86400)}d`
}

onMounted(() => {
  fetchCurrentUser()
  fetchStories()
})

const commentDraft = ref('')
//reaction story — reads live data straight from storyGroups (populated from backend)
const currentStory = computed(() => {
  return storyGroups.value[activeGroupIndex.value]?.stories[activeStoryIndex.value] || null
})

const currentReaction = computed(() => {
  return currentStory.value
    ? { liked: currentStory.value.liked, likeCount: currentStory.value.likeCount }
    : { liked: false, likeCount: 0 }
})
const floatingHearts = ref([])
let heartIdCounter = 0

function spawnFloatingHeart() {
  const id = heartIdCounter++
  const drift = (Math.random() - 0.5) * 40
  floatingHearts.value.push({ id, drift })
  setTimeout(() => {
    floatingHearts.value = floatingHearts.value.filter(h => h.id !== id)
  }, 1000)
}

async function toggleLike() {
  if (!currentStory.value) return
  const wasLiked = currentStory.value.liked
  if (!wasLiked) {
    spawnFloatingHeart()
  }
  try {
    await toggleLikeApi(currentStory.value.id)
  } catch (err) {
    console.error('Like failed:', err)
  }
}

//  Quick emoji reactions 
const quickEmojis = [
  { emoji: '🎁', lottieSrc: '/animations/gift.json' },
  { emoji: '😂', lottieSrc: '/animations/haha.json' },
  { emoji: '😡', lottieSrc: '/animations/angry.json' }
]

const floatingEmojis = ref([])
let emojiIdCounter = 0

function spawnFloatingEmoji(emoji) {
  const id = emojiIdCounter++
  const drift = (Math.random() - 0.5) * 40
  floatingEmojis.value.push({ id, emoji, drift })
  setTimeout(() => {
    floatingEmojis.value = floatingEmojis.value.filter(e => e.id !== id)
  }, 1000)
}

function sendQuickReaction(emoji) {
  spawnFloatingEmoji(emoji)
  commentDraft.value = emoji
  submitStoryComment()
}
function pickReaction(emoji) {
  sendQuickReaction(emoji)
}

const shareCopied = ref(false)
async function shareStory() {
  try {
    const url = `${window.location.origin}${window.location.pathname}?story=${currentStory.value?.id}`
    await navigator.clipboard.writeText(url)
    shareCopied.value = true
    setTimeout(() => { shareCopied.value = false }, 1500)
  } catch (err) {
    console.error('Copy failed:', err)
  }
}
 
// Delete story
const showMoreMenu = ref(false)
const deleting = ref(false)

function toggleMoreMenu() {
  showMoreMenu.value = !showMoreMenu.value
}

function closeMoreMenu() {
  showMoreMenu.value = false
}

// only the story owner can delete it
const isOwnStory = computed(() => {
  const group = storyGroups.value[activeGroupIndex.value]
  return !!(group && user.value && group.userId === user.value.id)
})

async function confirmDeleteStory() {
  const group = storyGroups.value[activeGroupIndex.value]
  const story = group?.stories[activeStoryIndex.value]
  if (!story) return

  closeMoreMenu()

  //  pause auto-advance timer while the confirm dialog is open
  clearStoryTimer()

  const result = await Swal.fire({
    title: 'Delete this story?',
    text: 'This action cannot be undone.',
    icon: 'warning',
    showCancelButton: true,
    confirmButtonText: 'Delete',
    cancelButtonText: 'Cancel',
    confirmButtonColor: '#ff453a',
    cancelButtonColor: '#3a3a3c',
    background: '#1c1c1e',
    color: '#ffffff',
    reverseButtons: true
  })

  if (!result.isConfirmed) {
    startStoryTimer()   // resume the paused timer if user cancels
    return
  }

  deleting.value = true

  const wasLastStoryInGroup = activeStoryIndex.value === group.stories.length - 1
  const wasLastGroup = activeGroupIndex.value === storyGroups.value.length - 1

  try {
    await deleteStory(story.id)  

    if (storyGroups.value.length === 0) {
      closeViewer()
      return
    }

    if (wasLastStoryInGroup) {
      if (wasLastGroup) {
        activeGroupIndex.value = Math.min(activeGroupIndex.value, storyGroups.value.length - 1)
        const newGroup = storyGroups.value[activeGroupIndex.value]
        activeStoryIndex.value = newGroup ? Math.max(0, newGroup.stories.length - 1) : 0
      } else {
        const stillExists = storyGroups.value[activeGroupIndex.value]?.userId === group.userId
        if (!stillExists) {
          activeGroupIndex.value = Math.min(activeGroupIndex.value, storyGroups.value.length - 1)
          activeStoryIndex.value = 0
        } else {
          activeStoryIndex.value = Math.max(0, storyGroups.value[activeGroupIndex.value].stories.length - 1)
        }
      }
    }

    startStoryTimer()

    Swal.fire({
      title: 'Deleted!',
      text: 'Your story has been deleted.',
      icon: 'success',
      background: '#1c1c1e',
      color: '#ffffff',
      timer: 1200,
      showConfirmButton: false
    })
  } catch (err) {
    Swal.fire({
      title: 'Failed',
      text: 'Could not delete story. Please try again.',
      icon: 'error',
      background: '#1c1c1e',
      color: '#ffffff'
    })
    startStoryTimer()
  } finally {
    deleting.value = false
  }
}

//reaction story
function submitStoryComment() {
  if (!commentDraft.value.trim()) return
  console.log('Story comment (UI only, not sent to backend yet):', commentDraft.value)
  commentDraft.value = ''
}
</script>

<template>
  <div class="story-card">
    <!-- my story -->
    <div class="story-item" @click="triggerFileInput">
      <div class="avatar-ring my-story-ring">
        <img :src="avatarUrl()" alt="Your Story" class="avatar" />
        <span class="plus-badge">{{ posting ? '…' : '+' }}</span>
      </div>
      <span class="username">Your Story</span>
    </div>

    <input
      ref="fileInput"
      type="file"
      accept="image/jpeg,image/png,image/webp,video/mp4,video/webm,video/quicktime"
      style="display: none"
      @change="handleFileSelected"
    />

    <div v-if="loading" class="story-item">
      <div class="avatar-ring">
        <div class="avatar-skeleton"></div>
      </div>
      <span class="username">Loading...</span>
    </div>

   <div
      v-for="(group, index) in storyGroups"
      :key="group.userId"
      class="story-item"
      @click="openViewer(index)"
    >
      <div
        class="avatar-ring"
        :class="isGroupViewed(group) ? 'viewed-ring' : 'active-ring'"
      >
        <img :src="group.avatar" :alt="group.userName" class="avatar" />
      </div>
      <span class="username">{{ group.userName }}</span>
    </div>
  </div>


  <!--  Story Viewer — redesigned to match reference -->
  <Teleport to="body">
    <div v-if="showViewer" class="story-viewer-overlay">

      <!-- Close button (top-right of whole screen) -->
      <button class="viewer-close-btn" @click="closeViewer">✕</button>

      <!-- Nav arrows — outside the card -->
      <button
        v-if="activeStoryIndex > 0 || activeGroupIndex > 0"
        class="viewer-nav-btn viewer-nav-left"
        @click="prevStory"
      >‹</button>

      <button class="viewer-nav-btn viewer-nav-right" @click="nextStory">›</button>


      <div class="story-card-frame">
   
        <!-- Progress bar -->  
        <div class="viewer-progress-bar">
          <div
            v-for="(s, i) in storyGroups[activeGroupIndex]?.stories"
            :key="`${activeGroupIndex}-${activeStoryIndex}-${i}`"
            class="progress-segment"
          >
          
            <div
              v-if="i < activeStoryIndex"
              class="progress-fill filled"
            ></div>

            <div
              v-else-if="i === activeStoryIndex"
              class="progress-fill playing"
              :class="{ paused: isPaused }"
              :style="{ '--story-duration': STORY_DURATION + 'ms' }"
            ></div>

            <!-- not yet watched: empty -->
            <div v-else class="progress-fill"></div>
          </div>
        </div>

        <!-- Header overlay -->
        <div class="viewer-header">
          <div class="viewer-header-left">
            <img :src="storyGroups[activeGroupIndex]?.avatar" class="viewer-avatar" />
            <span class="viewer-username">{{ storyGroups[activeGroupIndex]?.userName }}</span>
            <span class="viewer-time">{{ storyTimeAgo(storyGroups[activeGroupIndex]?.stories[activeStoryIndex]?.createdAt) }}</span>

            <span class="viewer-globe-badge" aria-label="Public">
              <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8">
                <circle cx="12" cy="12" r="9.2"></circle>
                <path d="M2.8 12h18.4M12 2.8a15 15 0 0 1 0 18.4M12 2.8a15 15 0 0 0 0 18.4"></path>
              </svg>
            </span>

          </div>

          <div class="viewer-header-right">
            <button
              class="viewer-pause-btn"
              @click="togglePause"
              :aria-label="isPaused ? 'Play' : 'Pause'"
            >
              <svg v-if="isPaused" viewBox="0 0 24 24" fill="currentColor"><path d="M8 5v14l11-7z"/></svg>
              <svg v-else viewBox="0 0 24 24" fill="currentColor"><path d="M6 4h4v16H6zM14 4h4v16h-4z"/></svg>
            </button>

            <div class="viewer-more-wrapper">
              <button class="viewer-more-btn" @click="toggleMoreMenu">⋮</button>

              <div v-if="showMoreMenu" class="viewer-more-menu">
                <button
                  v-if="isOwnStory"
                  class="viewer-more-menu-item delete"
                  :disabled="deleting"
                  @click="confirmDeleteStory"
                >
                  {{ deleting ? 'Deleting...' : '🗑️ Delete' }}
                </button>
                <button class="viewer-more-menu-item" @click="closeMoreMenu">Cancel</button>
              </div>
            </div>
          </div>
        </div>

        <video
          v-if="storyGroups[activeGroupIndex]?.stories[activeStoryIndex]?.mediaType === 'video'"
          ref="videoRef"
          :key="storyGroups[activeGroupIndex]?.stories[activeStoryIndex]?.id"
          :src="storyGroups[activeGroupIndex]?.stories[activeStoryIndex]?.imageUrl"
          class="viewer-media"
          autoplay
          playsinline
          @ended="nextStory"
        />

        <img
          v-else
          :src="storyGroups[activeGroupIndex]?.stories[activeStoryIndex]?.imageUrl"
          class="viewer-media"
        />

        <!-- Bottom message input overlay -->
        <div class="viewer-bottom-bar">
          <div class="viewer-message-input">
            <input
              ref="messageInputRef"
              type="text"
              class="message-input-field"
              placeholder="Send message..."
            v-model="commentDraft"
            @keyup.enter="submitStoryComment"
            />
            <button class="message-send-btn" aria-label="Send reply" @click="submitStoryComment">
              <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="m22 2-7 20-4-9-9-4Z"></path><path d="M22 2 11 13"></path></svg>
            </button>
          </div>
        </div>
      </div>

      <!--  Static reaction icons  -->
      <div class="viewer-actions">
      <div class="viewer-action-item">
          <div class="like-btn-wrapper">
            <button
              class="viewer-action-btn"
              :class="{ liked: currentReaction.liked }"
              @click="toggleLike"
            ><svg viewBox="0 0 24 24" :fill="currentReaction.liked ? 'currentColor' : 'none'" stroke="currentColor" stroke-width="2"><path d="M20.8 4.6a5.5 5.5 0 0 0-7.8 0L12 5.7l-1.1-1.1a5.5 5.5 0 0 0-7.8 7.8L12 21l8.8-8.6a5.5 5.5 0 0 0 0-7.8Z"></path></svg></button>

            <!-- Floating hearts -->
            <span
              v-for="h in floatingHearts"
              :key="h.id"
              class="floating-heart"
              :style="{ '--drift': h.drift + 'px' }"
            >
              <svg viewBox="0 0 24 24" fill="#fb7185"><path d="M20.8 4.6a5.5 5.5 0 0 0-7.8 0L12 5.7l-1.1-1.1a5.5 5.5 0 0 0-7.8 7.8L12 21l8.8-8.6a5.5 5.5 0 0 0 0-7.8Z"></path></svg>
            </span>

            <!-- Floating emoji reactions -->
            <span
              v-for="e in floatingEmojis"
              :key="e.id"
              class="floating-emoji-mini"
              :style="{ '--drift': e.drift + 'px' }"
            >{{ e.emoji }}</span>
          </div>
          <span class="viewer-action-count">{{ currentReaction.likeCount }}</span>
        </div>

        <!-- Quick reaction icons  -->
      
        <div class="reaction-strip">
          <button
            v-for="r in quickEmojis"
            :key="r.emoji"
            class="reaction-strip-item"
            :aria-label="`React with ${r.emoji}`"
            @click="pickReaction(r.emoji)"
          >
            <ClientOnly>
            <Vue3Lottie
              :animationLink="r.lottieSrc"
              :width="54"
              :height="54"
              :loop="true"
              :autoplay="true"
            />
          </ClientOnly>
          </button>
        </div>
       
        <div class="viewer-action-item">
          <button class="viewer-action-btn" @click="shareStory" aria-label="Share"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="m22 2-7 20-4-9-9-4Z"></path><path d="M22 2 11 13"></path></svg></button>
          <span class="viewer-action-count">{{ shareCopied ? 'Copied!' : 'Share' }}</span>
        </div>    
      </div>
    </div>
  </Teleport>
</template>

<style scoped>

.story-card {
  width: 100%; 
  box-sizing: border-box;
  background: #ffffff;
  border-radius: 18px;
  padding: 20px 24px;
  display: flex;
  align-items: center;
  gap: 22px;
  overflow-x: auto;
  border: 1px solid #f1f5f9;
}

.story-card::-webkit-scrollbar { display: none; }
.story-card { -ms-overflow-style: none; scrollbar-width: none; }

.story-item {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 8px;
  cursor: pointer;
  flex-shrink: 0;
}

.avatar-ring {
  position: relative;
  width: 68px;
  height: 68px;
  border-radius: 50%;
  padding: 2px;
  display: flex;
  align-items: center;
  justify-content: center;
  box-sizing: border-box;
}

.active-ring { border: 2px solid #2563eb; }   
.viewed-ring { border: 2px solid #cbd5e1; }  
.my-story-ring { border: 2px solid transparent; }


.avatar {
  width: 100%;
  height: 100%;
  border-radius: 50%;
  object-fit: cover;
}

.avatar-skeleton {
  width: 100%;
  height: 100%;
  border-radius: 50%;
  background: #e2e8f0;
  animation: pulse 1.2s ease-in-out infinite;
}

@keyframes pulse {
  0%, 100% { opacity: 0.6; }
  50% { opacity: 1; }
}

.plus-badge {
  position: absolute;
  bottom: 0;
  right: 0;
  width: 20px;
  height: 20px;
  background-color: #2563eb;
  color: #ffffff;
  border: 2px solid #ffffff;
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 13px;
  font-weight: bold;
  z-index: 2;
}

.username {
  font-size: 12px;
  font-weight: 600;
  color: #334155;
  max-width: 68px;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
  text-align: center;
}

/*  Story Viewer  */
.story-viewer-overlay {
  position: fixed;
  inset: 0;
  background: rgba(0, 0, 0, 0.95);
  z-index: 1000;
  display: flex;
  align-items: center;
  justify-content: center;
}

/* Fixed-size card */
.story-card-frame {
  position: relative;
  width: 400px;
  height: 712px;
  max-height: 90vh;
  background: #000000;
  border-radius: 20px;
  overflow: hidden;
  box-shadow: 0 20px 60px rgba(0, 0, 0, 0.5);
}

.viewer-media {
  width: 100%;
  height: 100%;
  object-fit: contain;   
  background: #000000;
  display: block;
}

/* Progress bar */
.viewer-progress-bar {
  position: absolute;
  top: 12px;
  left: 12px;
  right: 12px;
  display: flex;
  gap: 4px;
  z-index: 5;
}

.progress-segment {
  flex: 1;
  height: 3px;
  border-radius: 2px;
  background: rgba(255, 255, 255, 0.35);
  overflow: hidden;
}

.progress-fill {
  height: 100%;
  width: 100%;
  background: #ffffff;
  border-radius: 2px;
  transform: scaleX(0);
  transform-origin: left;
}

.progress-fill.filled {
  transform: scaleX(1);
}

.progress-fill.playing {
  animation: storyProgress var(--story-duration, 5000ms) linear forwards;
}

@keyframes storyProgress {
  from { transform: scaleX(0); }
  to { transform: scaleX(1); }
}

.viewer-header-left {
  display: flex;
  align-items: center;
  gap: 8px;
}

.viewer-avatar {
  width: 34px;
  height: 34px;
  border-radius: 50%;
  object-fit: cover;
  border: 1.5px solid rgba(255,255,255,0.6);
}

.viewer-username {
  color: #ffffff;
  font-size: 14px;
  font-weight: 700;
}

.viewer-time {
  color: rgba(255,255,255,0.75);
  font-size: 12px;
  background: rgba(255,255,255,0.15);
  padding: 2px 8px;
  border-radius: 10px;
}

.viewer-globe-badge {
  width: 20px;
  height: 20px;
  border-radius: 50%;
  background: rgba(30, 30, 30, 0.85);
  display: flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
}

.viewer-globe-badge svg {
  width: 12px;
  height: 12px;
  color: #ffffff;
}
.viewer-more-btn {
  background: none;
  border: none;
  color: #ffffff;
  font-size: 20px;
  cursor: pointer;
  padding: 4px 8px;
}

/* Bottom message bar */
.viewer-bottom-bar {
  position: absolute;
  bottom: 0;
  left: 0;
  right: 0;
  padding: 40px 14px 16px;
  background: linear-gradient(to top, rgba(0,0,0,0.55), transparent);
  z-index: 5;
}

.viewer-message-input {
  background: rgba(255,255,255,0.15);
  border: 1px solid rgba(255,255,255,0.3);
  border-radius: 24px;
  padding: 6px 8px 6px 16px;
  display: flex;
  align-items: center;
  justify-content: space-between;

}

.message-input-field {
  flex: 1;
  background: none;
  border: none;
  outline: none;
  color: #ffffff;
  font-size: 14px;
}

.message-input-field::placeholder {
  color: rgba(255,255,255,0.75);
}

.emoji-icon-btn {
  background: none;
  border: none;
  font-size: 18px;
  cursor: pointer;
  padding: 4px 6px;
}

/* Close button */
.viewer-close-btn {
  position: absolute;
  top: 24px;
  right: 24px;
  background: rgba(255, 255, 255, 0.12);
  border: none;
  color: #ffffff;
  font-size: 18px;
  width: 40px;
  height: 40px;
  border-radius: 50%;
  cursor: pointer;
  z-index: 20;
}

/* Nav arrows  */
.viewer-nav-btn {
  position: absolute;
  top: 50%;
  transform: translateY(-50%);
  background: rgba(255, 255, 255, 0.12);
  border: none;
  color: #ffffff;
  font-size: 26px;
  width: 48px;
  height: 48px;
  border-radius: 50%;
  cursor: pointer;
  z-index: 20;
}

.viewer-nav-left { left: 60px; }
.viewer-nav-right { right: 60px; }

/*  Static reaction icons */
.viewer-actions {
  position: absolute;
  right: calc(50% - 260px);
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 22px;
  z-index: 10;
}

.viewer-action-item {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 6px;
}

.viewer-action-btn {
  width: 48px;
  height: 48px;
  border-radius: 50%;
  background: rgba(255, 255, 255, 0.12);
  border: none;
  color: #ffffff;
  font-size: 20px;
  cursor: pointer;
  display: flex;
  align-items: center;
  justify-content: center;
}

.viewer-action-count {
  color: #ffffff;
  font-size: 12px;
  font-weight: 600;
}

/* Responsive: smaller screens */
@media (max-width: 900px) {
  .story-card-frame {
    width: 92vw;
    height: 80vh;
  }
  .viewer-actions {
    right: 16px;
  }
  .viewer-nav-left { left: 16px; }
  .viewer-nav-right { right: 16px; }
}

.viewer-action-btn.liked {
  animation: likePop 0.3s ease;
}

@keyframes likePop {
  0% { transform: scale(1); }
  40% { transform: scale(1.3); }
  100% { transform: scale(1); }
}

/*delete story */
.viewer-header-right {
  display: flex;
  align-items: center;
  gap: 4px;
}

.viewer-more-wrapper {
  position: relative;
}
.viewer-more-menu {
  position: absolute;
  top: 32px;
  right: 0;
  background: #1c1c1e;
  border-radius: 12px;
  overflow: hidden;
  min-width: 140px;
  box-shadow: 0 8px 24px rgba(0,0,0,0.4);
  z-index: 30;
}

.viewer-more-menu-item {
  display: block;
  width: 100%;
  padding: 12px 16px;
  background: none;
  border: none;
  color: #ffffff;
  font-size: 14px;
  text-align: left;
  cursor: pointer;
}

.viewer-more-menu-item:hover {
  background: rgba(255,255,255,0.08);
}

.viewer-more-menu-item.delete {
  color: #ff453a;
}

.viewer-more-menu-item:disabled {
  opacity: 0.5;
  cursor: not-allowed;
}

/* Clean controls; the original media stays fully visible without cropping. */
.story-viewer-overlay {
  background: rgba(8, 11, 18, 0.92);
  backdrop-filter: blur(10px);
}

.story-card-frame {
  border: 1px solid rgba(255, 255, 255, 0.12);
  box-shadow: 0 20px 56px rgba(0, 0, 0, 0.42);
}

.viewer-media-backdrop {
  position: absolute;
  inset: -24px;
  background-position: center;
  background-size: cover;
  opacity: 0.78;
  z-index: 0;
  display: none;
}

.viewer-media { position: relative; z-index: 1; background: transparent; }
.viewer-progress-bar { top: 14px; left: 16px; right: 16px; gap: 5px; }
.progress-segment { height: 4px; }

.viewer-header {
  position: absolute;
  top: 20px;            
  left: 16px;
  right: 16px;
  display: flex;
  align-items: center;
  justify-content: space-between;
  z-index: 5;
  padding: 6px 2px 20px;  
  background: linear-gradient(to bottom, rgba(0, 0, 0, 0.54), transparent);
}
.viewer-avatar { width: 38px; height: 38px; border: 2px solid rgba(255,255,255,0.88); }
.viewer-username { font-size: 15px; }
.viewer-time { font-size: 11px; font-weight: 700; padding: 4px 8px; border-radius: 999px; background: rgba(15, 23, 42, 0.62); }

.viewer-message-input { background: rgba(15, 23, 42, 0.7); backdrop-filter: blur(12px); }
.message-send-btn { width: 32px; height: 32px; border: 0; border-radius: 50%; background: #3b82f6; color: #fff; display: grid; place-items: center; cursor: pointer; }
.message-send-btn svg { width: 15px; height: 15px; }

.viewer-action-btn { width: 44px; height: 44px; background: rgba(255,255,255,0.14); border: 1px solid rgba(255,255,255,0.1); font-size: 0; }
.viewer-action-btn svg { width: 20px; height: 20px; }
.viewer-action-btn.liked { color: #fb7185; }
.viewer-action-btn.saved { color: #fbbf24; }
.viewer-actions { right: calc(50% - 258px); gap: 16px; }
.viewer-action-count { font-size: 11px; }

.viewer-pause-btn {
  background: none;
  border: none;
  color: #ffffff;
  cursor: pointer;
  padding: 4px 6px;
  display: flex;
  align-items: center;
  opacity: 0.9;
}
.viewer-pause-btn svg { width: 18px; height: 18px; }
.viewer-pause-btn:hover { opacity: 1; }

.progress-fill.playing.paused {
  animation-play-state: paused;
}

/*  Floating heart on like */
.like-btn-wrapper {
  position: relative;
}

.floating-heart {
  position: absolute;
  top: 0;
  left: 50%;
  width: 20px;
  height: 20px;
  pointer-events: none;
  transform: translate(-50%, 0) scale(0.6);
  animation: floatUp 1s ease-out forwards;
}

.floating-heart svg {
  width: 100%;
  height: 100%;
  filter: drop-shadow(0 2px 4px rgba(0,0,0,0.3));
}

@keyframes floatUp {
  0% {
    transform: translate(-50%, 0) scale(0.6);
    opacity: 1;
  }
  30% {
    transform: translate(calc(-50% + var(--drift)), -30px) scale(1.2);
    opacity: 1;
  }
  100% {
    transform: translate(calc(-50% + var(--drift)), -90px) scale(0.8);
    opacity: 0;
  }
}
/* Persistent quick-reaction strip  */
.reaction-strip {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 14px;
}
.reaction-strip-item {
  width: 44px;
  height: 44px;
  border-radius: 50%;
  border: 1px solid rgba(255, 255, 255, 0.1);
  background: rgba(255, 255, 255, 0.14);
  display: flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
  transition: transform 0.15s ease;
  overflow: hidden;
}

.reaction-strip-item:hover {
  transform: scale(1.15);
}

.reaction-strip-item :deep(> div) {
  display: flex !important;
  align-items: center !important;
  justify-content: center !important;
  width: 100% !important;
  height: 100% !important;
}

.reaction-strip-item :deep(svg),
.reaction-strip-item :deep(canvas) {
  width: 70% !important;
  height: 70% !important;
  object-fit: contain;
  margin: 0 auto;
}

.reaction-strip-item :deep(svg),
.reaction-strip-item :deep(canvas) {
  width: 70% !important;
  height: 70% !important;
  object-fit: contain;
}

/*  Floating emoji  */
.floating-emoji-mini {
  position: absolute;
  top: 0;
  left: 50%;
  font-size: 18px;
  pointer-events: none;
  transform: translate(-50%, 0) scale(0.6);
  animation: floatUp 1s ease-out forwards;
}

</style>
