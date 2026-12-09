<script setup>
import { ref, computed, nextTick, onMounted, onUnmounted } from 'vue'
import { Vue3Lottie } from 'vue3-lottie'

const { apiFetch } = useApi()
const config = useRuntimeConfig()
const emit = defineEmits(['posted'])

const postContent = ref('')
const selectedHashtag = ref('Hashtag pin')
const selectedGroup = ref('Group Choose')
const isGroupDropdownOpen = ref(false)
const textareaRef = ref(null)
const emojiWrapperRef = ref(null)
const linkWrapperRef = ref(null)
const topicWrapperRef = ref(null)
const mentionWrapperRef = ref(null)

// @mention autocomplete state
const showMentionDropdown = ref(false)
const mentionResults = ref([])
const mentionLoading = ref(false)
const mentionStartIndex = ref(0)
let mentionDebounceTimer = null

//  Upload state
const selectedFiles = ref([])
const previewUrls = ref([])
const fileInputRef = ref(null)
const posting = ref(false)
const errorMessage = ref('')

//  Video state
const selectedVideo = ref(null)
const videoPreviewUrl = ref(null)


const groupList = [
  { id: 1, name: 'Frontend Devs', image: '/images/frontend.png' },
  { id: 2, name: 'Vue.js Learners', image: '/images/vue.png' },
  { id: 3, name: 'Go Fiber Backend', image: '/images/go.png' }
]

const highlightedContent = computed(() => {
  if (!postContent.value) return ''
  return postContent.value
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/(#[^\s#]+)/g, '<span style="color: #0066ff; font-weight: 600;">$1</span>')
    .replace(/(@[^\s@]+)/g, '<span style="color: #0066ff; font-weight: 600;">$1</span>')
    .replace(/\n/g, '<br>')
})

const resizeTextarea = () => {
  const textarea = textareaRef.value
  if (textarea) {
    textarea.style.height = 'auto'
    textarea.style.height = textarea.scrollHeight + 'px'
  }
}

function buildAvatarUrl(path) {
  if (!path) return 'https://i.pravatar.cc/150'
  return `${config.public.apiBase}${path}`
}

// Detect "@word" right before the cursor and trigger the mention dropdown
function checkForMention() {
  const textarea = textareaRef.value
  if (!textarea) return

  const cursorPos = textarea.selectionStart
  const textBeforeCursor = postContent.value.slice(0, cursorPos)
  const match = textBeforeCursor.match(/(?:^|\s)@([\p{L}\p{N}_]*)$/u)

  if (match) {
    mentionStartIndex.value = cursorPos - match[1].length - 1 // index of '@'
    showMentionDropdown.value = true
    fetchMentionSuggestions(match[1])
  } else {
    showMentionDropdown.value = false
  }
}
function fetchMentionSuggestions(query) {
  clearTimeout(mentionDebounceTimer)
  mentionDebounceTimer = setTimeout(async () => {
    mentionLoading.value = true
    try {
      const [followingRes, globalRes] = await Promise.all([
        apiFetch(`/users/following?q=${encodeURIComponent(query)}&limit=5`),
        apiFetch(`/users/?q=${encodeURIComponent(query)}&paging_options[perpage]=8`)
      ])

      const followingUsers = followingRes.data || []
      const globalUsers = globalRes.data.users || []

      const followingIds = new Set(followingUsers.map(u => u.id))
      const globalOnly = globalUsers.filter(u => !followingIds.has(u.id))

      mentionResults.value = [...followingUsers, ...globalOnly].slice(0, 8)
    } catch (e) {
      console.error('Search users error:', e)
      mentionResults.value = []
    } finally {
      mentionLoading.value = false
    }
  }, 250)
}

function onTextareaInput() {
  resizeTextarea()
  checkForMention()
}

function selectMention(user) {
  const textarea = textareaRef.value
  const cursorPos = textarea ? textarea.selectionStart : postContent.value.length
  const before = postContent.value.slice(0, mentionStartIndex.value)
  const after = postContent.value.slice(cursorPos)
  const insertText = '@' + user.user_name + ' '

  postContent.value = before + insertText + after
  showMentionDropdown.value = false

  nextTick(() => {
    const pos = before.length + insertText.length
    textarea.focus()
    textarea.setSelectionRange(pos, pos)
    resizeTextarea()
  })
}

const toggleGroupDropdown = () => {
  isGroupDropdownOpen.value = !isGroupDropdownOpen.value
}

const selectGroup = (groupName) => {
  selectedGroup.value = groupName
  isGroupDropdownOpen.value = false
}

// Picture button open file picker
function triggerFilePicker() {
  removeVideo()   
  fileInputRef.value?.click()
}
//  choose iamge/video
function handleFileChange(e) {
  const files = Array.from(e.target.files)
  if (files.length === 0) return

  const videoFile = files.find(f => f.type.startsWith('video/'))

  if (videoFile) {
    selectedFiles.value = []
    previewUrls.value = []
    selectedVideo.value = videoFile
    videoPreviewUrl.value = URL.createObjectURL(videoFile)
  } else {
    removeVideo()
    selectedFiles.value.push(...files)
    files.forEach(file => {
      previewUrls.value.push(URL.createObjectURL(file))
    })
  }

  e.target.value = ''
}

function removeImage(index) {
  selectedFiles.value.splice(index, 1)
  previewUrls.value.splice(index, 1)
}

//  Video functions

function removeVideo() {
  selectedVideo.value = null
  videoPreviewUrl.value = null
}

//  Insert text at cursor position in textarea
function insertAtCursor(insertText) {
  const textarea = textareaRef.value
  if (!textarea) {
    postContent.value += insertText
    return
  }
  const start = textarea.selectionStart
  const end = textarea.selectionEnd
  const before = postContent.value.slice(0, start)
  const after = postContent.value.slice(end)
  postContent.value = before + insertText + after

  nextTick(() => {
    const pos = start + insertText.length
    textarea.focus()
    textarea.setSelectionRange(pos, pos)
    resizeTextarea()
  })
}

function closeAllPopovers() {
  showEmojiPicker.value = false
  showLinkPopover.value = false
  showTopicPopover.value = false
}

function handleDocumentClick(e) {
  if (showEmojiPicker.value && emojiWrapperRef.value && !emojiWrapperRef.value.contains(e.target)) {
    showEmojiPicker.value = false
  }
  if (showLinkPopover.value && linkWrapperRef.value && !linkWrapperRef.value.contains(e.target)) {
    showLinkPopover.value = false
  }
  if (showTopicPopover.value && topicWrapperRef.value && !topicWrapperRef.value.contains(e.target)) {
    showTopicPopover.value = false
  }
  if (showMentionDropdown.value && mentionWrapperRef.value && !mentionWrapperRef.value.contains(e.target)) {
    showMentionDropdown.value = false
  }
}

onMounted(() => {
  document.addEventListener('mousedown', handleDocumentClick)
})

onUnmounted(() => {
  document.removeEventListener('mousedown', handleDocumentClick)
})

//  Emoji
const showEmojiPicker = ref(false)
const activeEmojiTab = ref('sticker')   

const emojiList = ['😀', '😂', '😍', '👍', '🎉', '🔥', '😢', '😡', '🙏', '❤️', '😅', '🤔', '👏', '😎', '🥳', '😴']


const { stickerList } = useStickers()

const selectedStickers = ref([])   // 

function toggleEmojiPicker() {
  const next = !showEmojiPicker.value
  closeAllPopovers()
  showEmojiPicker.value = next
}

function selectEmoji(emoji) {
  insertAtCursor(emoji)
  showEmojiPicker.value = false
}

function selectSticker(sticker) {
  const exists = selectedStickers.value.some(s => s.id === sticker.id)
  if (!exists) {
    selectedStickers.value.push({ id: sticker.id, animation: sticker.animation })
  }
}

function removeSticker(id) {
  selectedStickers.value = selectedStickers.value.filter(s => s.id !== id)
}

// ➕ Link
const showLinkPopover = ref(false)
const linkInput = ref('')

function toggleLinkPopover() {
  const next = !showLinkPopover.value
  closeAllPopovers()
  showLinkPopover.value = next
}

function confirmLink() {
  const url = linkInput.value.trim()
  if (!url) return
  insertAtCursor(url + ' ')
  linkInput.value = ''
  showLinkPopover.value = false
}

// ➕ Topic (reuses selectedHashtag pin)
const showTopicPopover = ref(false)
const topicList = ['Technology', 'Travel', 'Food', 'Sports', 'Music', 'News']

function toggleTopicPopover() {
  const next = !showTopicPopover.value
  closeAllPopovers()
  showTopicPopover.value = next
}

function selectTopic(topic) {
  selectedHashtag.value = topic
  showTopicPopover.value = false
}

//  Code block
const showCodePanel = ref(false)
const codeContent = ref('')
const codeTextareaRef = ref(null)

function toggleCodePanel() {
  showCodePanel.value = !showCodePanel.value
  closeAllPopovers()
  if (showCodePanel.value) {
    nextTick(() => codeTextareaRef.value?.focus())
  }
}

function closeCodePanel() {
  showCodePanel.value = false
  codeContent.value = ''
}


const handlePost = async () => {
  const hasCode = codeContent.value.trim().length > 0
  const hasStickers = selectedStickers.value.length > 0
  const hasVideo = !!selectedVideo.value
  if (!postContent.value.trim() && selectedFiles.value.length === 0 && !hasCode && !hasStickers && !hasVideo) return
  posting.value = true
  errorMessage.value = ''

  try {
    // merge code block into the final content before sending
    const finalContent = hasCode
      ? `${postContent.value}\n\n\`\`\`\n${codeContent.value}\n\`\`\``
      : postContent.value

    const formData = new FormData()
    formData.append('content', finalContent)
    selectedFiles.value.forEach(file => {
      formData.append('images', file)
    })
    selectedStickers.value.forEach(s => {
      formData.append('sticker_ids', s.id)
    })
    if (selectedVideo.value) {
      formData.append('video', selectedVideo.value)   
    }

    const res = await apiFetch('/posts/', {
      method: 'POST',
      body: formData
    })

    emit('posted', res.data)

    postContent.value = ''
    selectedHashtag.value = 'Hashtag pin'
    selectedGroup.value = 'Group Choose'
   selectedFiles.value = []
    previewUrls.value = []
    codeContent.value = ''
    showCodePanel.value = false
    selectedStickers.value = []
    selectedVideo.value = null      
    videoPreviewUrl.value = null    

    nextTick(() => {
      resizeTextarea()
    })
  } catch (e) {
    errorMessage.value = e?.data?.message || 'Failed to create post'
    console.error('Create post error:', e)
  } finally {
    posting.value = false
  }
}
</script>

<template>
  <div class="create-post-card">

    <div class="editor-container">
      <div class="hashtag-pin">
        <span class="hash-symbol">#</span> {{ selectedHashtag }}
      </div>

     <div class="input-area" ref="mentionWrapperRef">
        <div class="backdrop" v-html="highlightedContent"></div>
        <textarea
          ref="textareaRef"
          v-model="postContent"
          @input="onTextareaInput"
          @keyup="checkForMention"
          @click="checkForMention"
          placeholder="What do you want to talk about?"
          rows="2"
        ></textarea>

        <!-- @mention autocomplete dropdown -->
        <div v-if="showMentionDropdown" class="mention-dropdown">
          <div v-if="mentionLoading" class="mention-empty">Searching...</div>
          <div v-else-if="mentionResults.length === 0" class="mention-empty">No users found</div>
          <button
            v-else
            v-for="u in mentionResults"
            :key="u.id"
            type="button"
            class="mention-item"
            @click="selectMention(u)"
          >
            <img :src="buildAvatarUrl(u.avatar_url)" alt="" class="mention-avatar" />
            <div class="mention-info">
              <strong>{{ u.first_name }} {{ u.last_name }}</strong>
              <span>@{{ u.user_name }}</span>
            </div>
          </button>
        </div>
      </div>

      <!-- Image preview grid -->
      <div v-if="previewUrls.length" class="image-preview-grid">
        <div v-for="(url, i) in previewUrls" :key="i" class="preview-item">
          <img :src="url" alt="Preview" />
          <button type="button" class="remove-preview-btn" @click="removeImage(i)">×</button>
        </div>
      </div>

      <!--  Video preview -->
      <div v-if="videoPreviewUrl" class="video-preview-wrapper">
        <video :src="videoPreviewUrl" controls class="video-preview"></video>
        <button type="button" class="remove-preview-btn" @click="removeVideo">×</button>
      </div>

      <!-- Selected sticker preview chips -->
      <div v-if="selectedStickers.length" class="sticker-preview-grid">
        <div v-for="s in selectedStickers" :key="s.id" class="sticker-preview-item">
          <ClientOnly>
            <Vue3Lottie
              :animationLink="s.animation"
              :width="48"
              :height="48"
              :loop="true"
              :autoplay="true"
            />
          </ClientOnly>
          <button type="button" class="remove-preview-btn" @click="removeSticker(s.id)">×</button>
        </div>
      </div>

      <!--  Code panel -->
      <div v-if="showCodePanel" class="code-panel">
        <div class="code-panel-header">
          <span class="code-panel-title">
            <svg xmlns="http://www.w3.org/2000/svg" width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="m18 16 4-4-4-4"/><path d="m6 8-4 4 4 4"/><path d="m14.5 4-5 16"/></svg>
            Code
          </span>
          <button type="button" class="code-panel-close" @click="closeCodePanel">✕</button>
        </div>
        <textarea
          ref="codeTextareaRef"
          v-model="codeContent"
          class="code-panel-textarea"
          placeholder="paste or write code..."
          rows="6"
          spellcheck="false"
        ></textarea>
      </div>

      <div class="group-dropdown-wrapper">
        <button type="button" class="group-choose-badge" @click="toggleGroupDropdown">
          <span class="group-icon">
            <svg xmlns="http://www.w3.org/2000/svg" width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" class="lucide lucide-image"><rect width="18" height="18" x="3" y="3" rx="2" ry="2"/><circle cx="9" cy="9" r="2"/><path d="m21 15-3.086-3.086a2 2 0 0 0-2.828 0L6 21"/></svg>
          </span>
          <span class="group-text">{{ selectedGroup }}</span>
          <span class="chevron-icon" :class="{ 'open': isGroupDropdownOpen }">▼</span>
        </button>

        <div v-if="isGroupDropdownOpen" class="group-dropdown-menu">
          <div
            v-for="group in groupList"
            :key="group.id"
            class="group-item"
            @click="selectGroup(group.name)"
          >
            <span class="group-item-icon">
              <img :src="group.image" alt="group" class="group-avatar" />
            </span>
            <span class="group-item-name">{{ group.name }}</span>
          </div>
        </div>
      </div>
    </div>

    <p v-if="errorMessage" class="error-msg">{{ errorMessage }}</p>

    <div class="card-footer">
      <div class="action-list">

        <!-- Emoji and Sticker -->
        <div class="action-wrapper" ref="emojiWrapperRef">
          <button type="button" class="action-btn" @click="toggleEmojiPicker">
            <span class="icon">
              <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" class="lucide lucide-smile"><circle cx="12" cy="12" r="10"/><path d="M8 14s1.5 2 4 2 4-2 4-2"/><line x1="9" x2="9.01" y1="9" y2="9"/><line x1="15" x2="15.01" y1="9" y2="9"/></svg>
            </span> Emoji
          </button>

          <div v-if="showEmojiPicker" class="popover sticker-emoji-popover">

            <!-- Tabs -->
            <div class="picker-tabs">
             <button
                type="button"
                class="picker-tab"
                :class="{ active: activeEmojiTab === 'sticker' }"
                @click="activeEmojiTab = 'sticker'"
              >
                <ClientOnly>
                  <Vue3Lottie
                    animationLink="/animations/paper.json"
                    :width="50"
                    :height="38"
                    :loop="true"
                    :autoplay="true"
                  />
                </ClientOnly>
              </button>
              <button
                type="button"
                class="picker-tab"
                :class="{ active: activeEmojiTab === 'emoji' }"
                @click="activeEmojiTab = 'emoji'"
              >
                <ClientOnly>
                  <Vue3Lottie
                    animationLink="/animations/smile.json"
                    :width="50"
                    :height="28"
                    :loop="true"
                    :autoplay="true"
                  />
                </ClientOnly>
              </button>
            </div>

            <!-- Sticker grid -->
            <div v-if="activeEmojiTab === 'sticker'" class="sticker-grid">
              <button
                v-for="s in stickerList"
                :key="s.id"
                type="button"
                class="sticker-item"
                :title="s.name"
                @click="selectSticker(s)"
              >
                <ClientOnly>
                  <Vue3Lottie
                    :animationLink="s.animation"
                    :width="36"
                    :height="36"
                    :loop="true"
                    :autoplay="true"
                  />
                </ClientOnly>
              </button>
            </div>

            <!-- Emoji grid -->
            <div v-else class="emoji-popover">
              <button
                v-for="e in emojiList"
                :key="e"
                type="button"
                class="emoji-item"
                @click="selectEmoji(e)"
              >{{ e }}</button>
            </div>

          </div>
        </div>

       <!-- Picture/Video -->

        <button type="button" class="action-btn" @click="triggerFilePicker">
          <span class="icon">
            <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" class="lucide lucide-image-plus"><path d="M16 5h6"/><path d="M19 2v6"/><path d="M21 11.5V19a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h7.5"/><path d="m21 15-3.086-3.086a2 2 0 0 0-2.828 0L6 21"/><circle cx="9" cy="9" r="2"/></svg>
          </span> Media
        </button>

        <input
          ref="fileInputRef"
          type="file"
          accept="image/*,video/*"
          multiple
          style="display: none"
          @change="handleFileChange"
        />

        <!-- Link -->
        <div class="action-wrapper" ref="linkWrapperRef">
          <button type="button" class="action-btn" @click="toggleLinkPopover">
            <span class="icon">
              <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" class="lucide lucide-link"><path d="M10 13a5 5 0 0 0 7.54.54l3-3a5 5 0 0 0-7.07-7.07l-1.72 1.71"/><path d="M14 11a5 5 0 0 0-7.54-.54l-3 3a5 5 0 0 0 7.07 7.07l1.71-1.71"/></svg>
            </span> Link
          </button>

          <div v-if="showLinkPopover" class="popover link-popover">
            <input
              v-model="linkInput"
              type="text"
              placeholder="Paste a URL..."
              @keyup.enter="confirmLink"
            />
            <button type="button" class="popover-confirm-btn" @click="confirmLink">Add</button>
          </div>
        </div>

        <!-- Topic -->
        <div class="action-wrapper" ref="topicWrapperRef">
          <button type="button" class="action-btn" @click="toggleTopicPopover">
            <span class="icon">
              <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" class="lucide lucide-hash"><line x1="4" x2="20" y1="9" y2="9"/><line x1="4" x2="20" y1="15" y2="15"/><line x1="10" x2="8" y1="3" y2="21"/><line x1="16" x2="14" y1="3" y2="21"/></svg>
            </span> Topic
          </button>

          <div v-if="showTopicPopover" class="popover topic-popover">
            <div
              v-for="t in topicList"
              :key="t"
              class="topic-item"
              @click="selectTopic(t)"
            >
              # {{ t }}
            </div>
          </div>
        </div>

        <!-- Code -->
        <button
          type="button"
          class="action-btn"
          :class="{ active: showCodePanel }"
          @click="toggleCodePanel"
        >
          <span class="icon">
            <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" class="lucide lucide-code-xml"><path d="m18 16 4-4-4-4"/><path d="m6 8-4 4 4 4"/><path d="m14.5 4-5 16"/></svg>
          </span> Code
        </button>

      </div>

      <button type="button" class="btn-post" :disabled="posting" @click="handlePost">
        {{ posting ? 'Posting...' : 'Post' }}
        <span class="send-icon">
          <svg xmlns="http://www.w3.org/2000/svg" width="14" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" class="lucide lucide-send"><path d="M14.536 21.686a.5.5 0 0 0 .937-.024l6.5-19a.496.496 0 0 0-.635-.635l-19 6.5a.5.5 0 0 0-.024.937l7.93 3.18a2 2 0 0 1 1.112 1.11z"/><path d="m21.854 2.147-10.94 10.939"/></svg>
        </span>
      </button>
    </div>

  </div>
</template>

<style scoped>
.create-post-card {
  background: #ffffff;
  border-radius: 18px;
  padding: 20px;
  border: 1px solid #f1f5f9;
  display: flex;
  flex-direction: column;
  gap: 16px;
}

.editor-container {
  background-color: #f8fafc;
  border-radius: 14px;
  padding: 16px;
  display: flex;
  flex-direction: column;
  gap: 12px;
}

.hashtag-pin {
  display: inline-flex;
  align-items: center;
  gap: 4px;
  background: #0066ff;
  color: #ffffff;
  border: none;
  padding: 6px 12px;
  border-radius: 8px;
  font-size: 13px;
  font-weight: 600;
  width: fit-content;
}

.hash-symbol {
  color: #ffffff;
}

.input-area {
  position: relative;
  width: 100%;
}

.input-area textarea,
.input-area .backdrop {
  width: 100%;
  border: none;
  background-color: transparent;
  padding: 0;
  font-size: 14px;
  font-family: inherit;
  line-height: 1.5;
  box-sizing: border-box;
  white-space: pre-wrap;
  word-break: break-word;
}

.input-area textarea {
  position: relative;
  z-index: 2;
  resize: none;
  outline: none;
  color: transparent;
  caret-color: #1e293b;
  overflow: hidden;
  min-height: 44px;
}

.input-area .backdrop {
  position: absolute;
  top: 0;
  left: 0;
  z-index: 1;
  pointer-events: none;
  color: #1e293b;
}

.input-area textarea::placeholder {
  color: #94a3b8;
}

/*  Image preview grid */
.image-preview-grid {
  display: flex;
  flex-wrap: wrap;
  gap: 8px;
}

/*  Code panel */
.code-panel {
  background: #f1f5f9;
  border: 1px solid #e2e8f0;
  border-radius: 12px;
  overflow: hidden;
}

.code-panel-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 10px 14px;
  background: #e2e8f0;
  border-bottom: 1px solid #cbd5e1;
}

.code-panel-title {
  display: inline-flex;
  align-items: center;
  gap: 6px;
  font-size: 13px;
  font-weight: 700;
  color: #334155;
}

.code-panel-close {
  background: none;
  border: none;
  color: #64748b;
  font-size: 15px;
  cursor: pointer;
  line-height: 1;
  padding: 2px 4px;
  border-radius: 4px;
  transition: background 0.15s ease, color 0.15s ease;
}

.code-panel-close:hover {
  background: #cbd5e1;
  color: #1e293b;
}

.code-panel-textarea {
  width: 100%;
  border: none;
  outline: none;
  background: #f8fafc;
  padding: 14px;
  font-family: 'Courier New', ui-monospace, monospace;
  font-size: 13px;
  line-height: 1.6;
  color: #1e293b;
  resize: vertical;
  box-sizing: border-box;
  min-height: 100px;
}

.code-panel-textarea::placeholder {
  color: #94a3b8;
}

/* Active state for Code button */
.action-btn.active {
  background: #0066ff;
  border-color: #0066ff;
  color: #ffffff;
}

.preview-item {
  position: relative;
  width: 80px;
  height: 80px;
  border-radius: 10px;
  overflow: hidden;
}

.preview-item img {
  width: 100%;
  height: 100%;
  object-fit: cover;
}

/*viedo  */
.video-preview-wrapper {
  position: relative;
  width: 200px;
  border-radius: 12px;
  overflow: hidden;
}

.video-preview {
  width: 100%;
  max-height: 200px;
  display: block;
  background: #000;
}

.remove-preview-btn {
  position: absolute;
  top: 4px;
  right: 4px;
  width: 20px;
  height: 20px;
  border-radius: 50%;
  background: rgba(0, 0, 0, 0.6);
  color: #ffffff;
  border: none;
  cursor: pointer;
  font-size: 13px;
  line-height: 1;
}

.error-msg {
  color: #ef4444;
  font-size: 13px;
  margin: 0;
}

.group-dropdown-wrapper {
  position: relative;
  width: fit-content;
}

.group-choose-badge {
  display: inline-flex;
  align-items: center;
  gap: 8px;
  background: #0066ff;
  color: #ffffff;
  border: none;
  padding: 6px 12px;
  border-radius: 8px;
  font-size: 13px;
  font-weight: 600;
  cursor: pointer;
  transition: background 0.2s ease;
}

.group-choose-badge:hover {
  background: #0052cc;
}

.group-icon {
  display: inline-flex;
  align-items: center;
  color: #ffffff;
}

.group-icon svg {
  width: 14px;
  height: 14px;
  stroke: #ffffff;
}

.group-avatar {
  width: 24px;
  height: 24px;
  border-radius: 50%;
  object-fit: cover;
}

.chevron-icon {
  font-size: 10px;
  color: #ffffff;
  transition: transform 0.2s ease;
  margin-left: 2px;
}

.chevron-icon.open {
  transform: rotate(180deg);
}

.group-dropdown-menu {
  position: absolute;
  top: calc(100% + 6px);
  left: 0;
  background: #ffffff;
  border: 1px solid #e2e8f0;
  border-radius: 10px;
  box-shadow: 0 10px 15px -3px rgba(0, 0, 0, 0.1);
  width: 220px;
  z-index: 10;
  overflow: hidden;
  display: flex;
  flex-direction: column;
}

.action-wrapper {
  position: relative;
}

.popover {
  position: absolute;
  bottom: calc(100% + 8px);
  left: 0;
  background: #ffffff;
  border: 1px solid #e2e8f0;
  border-radius: 12px;
  box-shadow: 0 10px 15px -3px rgba(0, 0, 0, 0.1);
  z-index: 20;
}

/* Emoji popover */
.emoji-popover {
  display: grid;
  grid-template-columns: repeat(4, 1fr);
  gap: 4px;
  padding: 10px;
  width: 100%;
  box-sizing: border-box;
}

.emoji-item {
  background: none;
  border: none;
  font-size: 20px;
  padding: 6px;
  border-radius: 8px;
  cursor: pointer;
  transition: background 0.15s ease;
}

.emoji-item:hover {
  background: #f1f5f9;
}

/* Link popover */
.link-popover {
  display: flex;
  align-items: center;
  gap: 6px;
  padding: 10px;
  width: 260px;
}

.link-popover input {
  flex: 1;
  border: 1px solid #e2e8f0;
  border-radius: 8px;
  padding: 6px 10px;
  font-size: 13px;
  outline: none;
}

.popover-confirm-btn {
  background: #0066ff;
  color: #ffffff;
  border: none;
  padding: 6px 12px;
  border-radius: 8px;
  font-size: 12px;
  font-weight: 600;
  cursor: pointer;
  white-space: nowrap;
}

/* Topic popover */
.topic-popover {
  display: flex;
  flex-direction: column;
  width: 180px;
  overflow: hidden;
}

.topic-item {
  padding: 10px 14px;
  font-size: 13px;
  font-weight: 500;
  color: #334155;
  cursor: pointer;
  transition: background 0.15s ease;
}

.topic-item:hover {
  background: #f1f5f9;
  color: #0066ff;
}

.group-item {
  display: flex;
  align-items: center;
  gap: 10px;
  padding: 10px 14px;
  font-size: 13px;
  font-weight: 500;
  color: #334155;
  cursor: pointer;
  transition: background 0.15s ease;
}

.group-item:hover {
  background: #f1f5f9;
  color: #0066ff;
}

.group-item-icon {
  font-size: 16px;
}

.card-footer {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 12px;
  flex-wrap: wrap;
}

.action-list {
  display: flex;
  align-items: center;
  gap: 8px;
  flex-wrap: wrap;
  margin-left: 15px;
}

.action-btn {
  display: inline-flex;
  align-items: center;
  gap: 6px;
  background: #ffffff;
  border: 1px solid rgb(23, 133, 229);
  padding: 8px 14px;
  border-radius: 15px;
  font-size: 13px;
  font-weight: 500;
  cursor: pointer;
  transition: all 0.2s ease;
}

.action-btn:hover {
  background: #eff6ff;
  border-color: #0052cc;
  color: #0052cc;
}

.icon {
  display: inline-flex;
  align-items: center;
  justify-content: center;
}

.icon svg {
  width: 16px;
  height: 16px;
}

.btn-post {
  display: inline-flex;
  align-items: center;
  gap: 8px;
  background: #0066ff;
  color: #ffffff;
  border: none;
  padding: 10px 22px;
  border-radius: 10px;
  font-weight: 600;
  font-size: 14px;
  cursor: pointer;
  transition: background 0.2s ease;
}

.btn-post:hover {
  background: #0052cc;
}

.btn-post:disabled {
  opacity: 0.6;
  cursor: not-allowed;
}

.send-icon {
  display: inline-flex;
  align-items: center;
  transform: translateY(1px);
}

.send-icon svg {
  width: 14px;
  height: 14px;
  stroke: #ffffff;
}

/*style emoji and sticker */
/* ➕ Sticker/Emoji tabbed popover */
.sticker-emoji-popover {
  width: 260px;
  overflow: hidden;
  padding: 0;
}

.picker-tabs {
  display: flex;
  border-bottom: 1px solid #e2e8f0;
}

.picker-tab {
  flex: 1;
  background: none;
  border: none;
  font-size: 20px;
  padding: 10px 0;
  cursor: pointer;
  border-bottom: 2px solid transparent;
  transition: border-color 0.15s ease, background 0.15s ease;
}

.picker-tab:hover {
  background: #f8fafc;
}

.picker-tab.active {
  border-bottom-color: #0066ff;
}

.sticker-grid {
  display: grid;
  grid-template-columns: repeat(4, 1fr);
  gap: 4px;
  padding: 10px;
  max-height: 240px;
  overflow-y: auto;
}

.sticker-item {
  background: #fdf2f2;
  border: none;
  border-radius: 10px;
  padding: 6px;
  cursor: pointer;
  display: flex;
  align-items: center;
  justify-content: center;
  transition: background 0.15s ease, transform 0.15s ease;
}

.sticker-item:hover {
  background: #fde8e8;
  transform: scale(1.05);
}

/* ➕ Selected sticker preview chips (above Group Choose) */
.sticker-preview-grid {
  display: flex;
  flex-wrap: wrap;
  gap: 8px;
}

.sticker-preview-item {
  position: relative;
  width: 64px;
  height: 64px;
  border-radius: 12px;
  background: #f8fafc;
  border: 1px solid #e2e8f0;
  display: flex;
  align-items: center;
  justify-content: center;
}

/* ➕ @mention autocomplete dropdown */
.mention-dropdown {
  position: absolute;
  top: calc(100% + 4px);
  left: 0;
  width: 260px;
  max-height: 240px;
  overflow-y: auto;
  background: #ffffff;
  border: 1px solid #e2e8f0;
  border-radius: 12px;
  box-shadow: 0 10px 15px -3px rgba(0, 0, 0, 0.1);
  z-index: 30;
  display: flex;
  flex-direction: column;
}

.mention-item {
  display: flex;
  align-items: center;
  gap: 10px;
  padding: 10px 14px;
  border: none;
  background: none;
  text-align: left;
  cursor: pointer;
  transition: background 0.15s ease;
}

.mention-item:hover {
  background: #f1f5f9;
}

.mention-avatar {
  width: 32px;
  height: 32px;
  border-radius: 50%;
  object-fit: cover;
  flex-shrink: 0;
}

.mention-info {
  display: flex;
  flex-direction: column;
  min-width: 0;
}

.mention-info strong {
  font-size: 13px;
  color: #1e293b;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.mention-info span {
  font-size: 12px;
  color: #94a3b8;
}

.mention-empty {
  padding: 14px;
  font-size: 13px;
  color: #94a3b8;
  text-align: center;
}
</style>