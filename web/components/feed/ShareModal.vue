<script setup>
import { ref, computed, watch } from 'vue'

const props = defineProps({
  post: { type: Object, required: true },
  visible: { type: Boolean, default: false }
})
const emit = defineEmits(['close', 'shared'])

const { apiFetch } = useApi()
const { user: currentUser, avatarUrl: myAvatarUrl } = useCurrentUser()

const noteText = ref('')
const isSharing = ref(false)
const errorMsg = ref('')

const MAX_LEN = 120
const remaining = computed(() => MAX_LEN - noteText.value.length)

/* Privacy selector */
const privacyOptions = [
  { value: 'public', label: 'Public', icon: 'globe' },
  { value: 'friends', label: 'Friends', icon: 'users' },
  { value: 'only_me', label: 'Only me', icon: 'lock' }
]
const showPrivacyMenu = ref(false)
const selectedPrivacy = ref('public')

function selectPrivacy(value) {
  selectedPrivacy.value = value
  showPrivacyMenu.value = false
}

const selectedPrivacyLabel = computed(() => {
  return privacyOptions.find(p => p.value === selectedPrivacy.value)?.label || 'Public'
})

/* Reset state whenever modal opens */
watch(() => props.visible, (val) => {
  if (val) {
    noteText.value = ''
    errorMsg.value = ''
    showPrivacyMenu.value = false
  }
})

async function doShare() {
  if (isSharing.value) return
  errorMsg.value = ''
  isSharing.value = true
  try {
    await apiFetch(`/posts/${props.post.id}/share`, {
      method: 'POST',
      body: { content: noteText.value, privacy: selectedPrivacy.value }
    })
    emit('shared', { note: noteText.value })   
    close()
  } catch (e) {
    console.error('Share error:', e)
    errorMsg.value = 'Something went wrong. Please try again.'
  } finally {
    isSharing.value = false
  }
}

function close() {
  noteText.value = ''
  errorMsg.value = ''
  showPrivacyMenu.value = false
  emit('close')
}
</script>

<template>
  <div v-if="visible" class="share-popover">
    <div class="share-header">
      <h3>Share to your timeline</h3>
      <button class="close-btn" @click="close">✕</button>
    </div>

    <!-- Who is sharing -->
    <div class="sharer-row">
      <img :src="myAvatarUrl ? myAvatarUrl() : 'https://i.pravatar.cc/150'" alt="You" class="sharer-avatar" />
      <div class="sharer-meta">
        <span class="sharer-name">{{ currentUser?.first_name || currentUser?.name || 'You' }}</span>

        <div class="privacy-selector">
          <button class="privacy-btn" @click="showPrivacyMenu = !showPrivacyMenu">
            {{ selectedPrivacyLabel }}
            <span class="chevron">▾</span>
          </button>

          <div v-if="showPrivacyMenu" class="privacy-menu">
            <button
              v-for="opt in privacyOptions"
              :key="opt.value"
              class="privacy-option"
              :class="{ active: selectedPrivacy === opt.value }"
              @click="selectPrivacy(opt.value)"
            >
              {{ opt.label }}
            </button>
          </div>
        </div>
      </div>
    </div>

    <textarea
      v-model="noteText"
      class="note-input"
      placeholder="Say something about this..."
      :maxlength="MAX_LEN"
      rows="2"
    />
    <div class="char-counter" :class="{ warn: remaining <= 10 }">{{ remaining }}</div>

    <!-- Original post preview -->
    <div class="post-preview">
      <img :src="post.avatar" alt="" class="preview-avatar" />
      <div class="preview-meta">
        <span class="preview-name">{{ post.authorName }}</span>
        <span class="preview-time">{{ post.createdAt }}</span>
        <p class="preview-content">{{ post.content }}</p>
      </div>
      <img
        v-if="post.images && post.images.length > 0"
        :src="post.images[0]"
        alt=""
        class="preview-thumb"
      />
    </div>

    <p v-if="errorMsg" class="error-text">{{ errorMsg }}</p>

    <button class="share-now-btn" :disabled="isSharing" @click="doShare">
      {{ isSharing ? 'Sharing...' : 'Share Now' }}
    </button>
  </div>
</template>

<style scoped>
.share-popover {
  position: absolute;
  top: 100%;
  right: 0;
  margin-top: 8px;
  z-index: 30;
  background: #fff;
  border-radius: 16px;
  padding: 16px;
  width: 320px;
  box-shadow: 0 12px 32px rgba(0, 0, 0, 0.18);
}

.share-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 12px;
}

.share-header h3 {
  font-size: 15px;
  font-weight: 700;
  color: #1e293b;
  margin: 0;
}

.close-btn {
  background: #f1f5f9;
  border: none;
  width: 24px;
  height: 24px;
  border-radius: 50%;
  cursor: pointer;
  font-size: 12px;
  color: #64748b;
}

/* Sharer row */
.sharer-row {
  display: flex;
  align-items: center;
  gap: 10px;
  margin-bottom: 10px;
}

.sharer-avatar {
  width: 36px;
  height: 36px;
  border-radius: 50%;
  object-fit: cover;
  flex-shrink: 0;
}

.sharer-meta {
  display: flex;
  flex-direction: column;
  gap: 3px;
}

.sharer-name {
  font-size: 13px;
  font-weight: 700;
  color: #1e293b;
}

.privacy-selector {
  position: relative;
}

.privacy-btn {
  display: flex;
  align-items: center;
  gap: 4px;
  background: #f1f5f9;
  border: none;
  border-radius: 6px;
  padding: 2px 8px;
  font-size: 11px;
  font-weight: 600;
  color: #475569;
  cursor: pointer;
}

.chevron {
  font-size: 9px;
}

.privacy-menu {
  position: absolute;
  top: 100%;
  left: 0;
  margin-top: 4px;
  background: #fff;
  border-radius: 10px;
  box-shadow: 0 8px 20px rgba(0, 0, 0, 0.15);
  padding: 4px;
  z-index: 40;
  min-width: 110px;
}

.privacy-option {
  display: block;
  width: 100%;
  text-align: left;
  background: none;
  border: none;
  padding: 6px 10px;
  font-size: 12px;
  color: #334155;
  border-radius: 6px;
  cursor: pointer;
}

.privacy-option:hover {
  background: #f1f5f9;
}

.privacy-option.active {
  color: #0066ff;
  font-weight: 700;
}

/* Note input */
.note-input {
  width: 100%;
  border: 1px solid #e2e8f0;
  border-radius: 10px;
  padding: 8px 12px;
  font-size: 12px;
  outline: none;
  resize: none;
  box-sizing: border-box;
  font-family: inherit;
}

.char-counter {
  text-align: right;
  font-size: 10px;
  color: #94a3b8;
  margin-top: 2px;
}

.char-counter.warn {
  color: #ef4444;
}

/* Original post preview */
.post-preview {
  display: flex;
  align-items: center;
  gap: 8px;
  background: #f8fafc;
  border-radius: 10px;
  padding: 10px;
  margin-top: 10px;
}

.preview-avatar {
  width: 30px;
  height: 30px;
  border-radius: 50%;
  object-fit: cover;
  flex-shrink: 0;
}

.preview-meta {
  display: flex;
  flex-direction: column;
  min-width: 0;
  flex: 1;
}

.preview-name {
  font-size: 12px;
  font-weight: 700;
  color: #1e293b;
}

.preview-time {
  font-size: 10px;
  color: #94a3b8;
}

.preview-content {
  font-size: 11px;
  color: #475569;
  margin: 3px 0 0 0;
  overflow: hidden;
  text-overflow: ellipsis;
  display: -webkit-box;
  /* -webkit-line-clamp: 2; */
  -webkit-box-orient: vertical;
}

.preview-thumb {
  width: 44px;
  height: 44px;
  border-radius: 8px;
  object-fit: cover;
  flex-shrink: 0;
}

/* Error */
.error-text {
  color: #ef4444;
  font-size: 11px;
  margin: 8px 0 0 0;
}

.share-now-btn {
  width: 100%;
  margin-top: 10px;
  background: #0066ff;
  color: #fff;
  border: none;
  padding: 10px;
  border-radius: 20px;
  font-size: 13px;
  font-weight: 700;
  cursor: pointer;
}

.share-now-btn:disabled {
  opacity: 0.6;
  cursor: not-allowed;
}
</style>