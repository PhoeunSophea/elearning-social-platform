<script setup>
import { ref, computed } from 'vue'
import Swal from 'sweetalert2'

const props = defineProps({
  post: {
    type: Object,
    required: true
  },
  visible: {
    type: Boolean,
    default: false
  }
})

const emit = defineEmits(['close', 'updated'])

const { apiFetch } = useApi()
const config = useRuntimeConfig()

// Strip the apiBase prefix so we send the same relative path the DB stores
function toRelativePath(url) {
  if (!url) return url
  const base = config.public.apiBase || ''
  return base && url.startsWith(base) ? url.slice(base.length) : url
}

/* Caption */
const content = ref(props.post.content || '')

/* Existing images (kept unless removed) */
const existingImages = ref([...(props.post.images || [])])

function removeExistingImage(index) {
  existingImages.value.splice(index, 1)
}

/* Newly added images */
const newImageFiles = ref([])
const newImagePreviews = ref([])
const imageInputRef = ref(null)

function triggerImageInput() {
  imageInputRef.value?.click()
}

function onImageFilesSelected(e) {
  const files = Array.from(e.target.files || [])
  files.forEach(file => {
    newImageFiles.value.push(file)
    newImagePreviews.value.push(URL.createObjectURL(file))
  })
  e.target.value = ''
}

function removeNewImage(index) {
  URL.revokeObjectURL(newImagePreviews.value[index])
  newImagePreviews.value.splice(index, 1)
  newImageFiles.value.splice(index, 1)
}

/* Video */
const currentVideoUrl = ref(props.post.video || null)
const removeVideoFlag = ref(false)
const newVideoFile = ref(null)
const newVideoPreview = ref(null)
const videoInputRef = ref(null)

function triggerVideoInput() {
  videoInputRef.value?.click()
}

function onVideoFileSelected(e) {
  const file = e.target.files?.[0]
  if (!file) return
  if (newVideoPreview.value) URL.revokeObjectURL(newVideoPreview.value)
  newVideoFile.value = file
  newVideoPreview.value = URL.createObjectURL(file)
  removeVideoFlag.value = false
  e.target.value = ''
}

function removeVideo() {
  if (newVideoFile.value) {
    URL.revokeObjectURL(newVideoPreview.value)
    newVideoFile.value = null
    newVideoPreview.value = null
  } else if (currentVideoUrl.value) {
    removeVideoFlag.value = true
    currentVideoUrl.value = null
  }
}

const hasAnyMedia = computed(() =>
  existingImages.value.length > 0 ||
  newImagePreviews.value.length > 0 ||
  currentVideoUrl.value ||
  newVideoPreview.value
)

/* Submit */
const isSaving = ref(false)

async function saveChanges() {
  if (isSaving.value) return
  isSaving.value = true

  try {
    const formData = new FormData()
    formData.append('content', content.value)

    existingImages.value.forEach(url => {
      formData.append('keep_images', toRelativePath(url))
    })

    newImageFiles.value.forEach(file => {
      formData.append('images', file)
    })

    if (newVideoFile.value) {
      formData.append('video', newVideoFile.value)
    }

    if (removeVideoFlag.value) {
      formData.append('remove_video', 'true')
    }

    const res = await apiFetch(`/posts/${props.post.id}`, {
      method: 'PUT',
      body: formData
    })

    emit('updated', res.data)
    emit('close')

    Swal.fire({
      html: `
        <div style="display:flex;flex-direction:column;align-items:center;gap:6px;">
          <div style="width:56px;height:56px;border-radius:50%;background:#eff6ff;display:flex;align-items:center;justify-content:center;margin-bottom:4px;">
            <svg xmlns="http://www.w3.org/2000/svg" width="26" height="26" viewBox="0 0 24 24" fill="none" stroke="#0066ff" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
              <polyline points="20 6 9 17 4 12"/>
            </svg>
          </div>
          <span style="font-size:15px;font-weight:600;color:#1e293b;">Post updated successfully</span>
        </div>
      `,
      showConfirmButton: false,
      timer: 1500,
      customClass: { popup: 'kf-swal-popup' }
    })
  } catch (e) {
    console.error('Update post error:', e)
    Swal.fire({
      html: `
        <div style="display:flex;flex-direction:column;align-items:center;gap:6px;">
          <span style="font-size:15px;font-weight:600;color:#e11d48;">Failed to update post</span>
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
    isSaving.value = false
  }
}

function closeModal() {
  newImagePreviews.value.forEach(url => URL.revokeObjectURL(url))
  if (newVideoPreview.value) URL.revokeObjectURL(newVideoPreview.value)
  emit('close')
}
</script>

<template>
  <Teleport to="body">
    <div v-if="visible" class="edit-modal-overlay" @click.self="closeModal">
      <div class="edit-modal">

        <div class="edit-modal-header">
          <h3>Edit Post</h3>
          <button class="edit-close-btn" @click="closeModal">✕</button>
        </div>

        <div class="edit-modal-body">
          <textarea
            v-model="content"
            class="edit-textarea"
            placeholder="What's on your mind?"
            rows="4"
          ></textarea>

          <!-- Existing images -->
          <div v-if="existingImages.length" class="edit-media-grid">
            <div v-for="(img, i) in existingImages" :key="'ex-' + i" class="edit-media-item">
              <img :src="img" alt="Post image" />
              <button class="edit-media-remove" @click="removeExistingImage(i)">✕</button>
            </div>
          </div>

          <!-- Newly added images -->
          <div v-if="newImagePreviews.length" class="edit-media-grid">
            <div v-for="(img, i) in newImagePreviews" :key="'new-' + i" class="edit-media-item">
              <img :src="img" alt="New image" />
              <span class="edit-media-badge">New</span>
              <button class="edit-media-remove" @click="removeNewImage(i)">✕</button>
            </div>
          </div>

          <!-- Video -->
          <div v-if="currentVideoUrl || newVideoPreview" class="edit-video-wrapper">
            <video :src="newVideoPreview || currentVideoUrl" controls class="edit-video-preview"></video>
            <span v-if="newVideoPreview" class="edit-media-badge">New</span>
            <button class="edit-media-remove" @click="removeVideo">✕</button>
          </div>

          <div v-if="!hasAnyMedia" class="edit-media-empty">No photos or video</div>

          <!-- Add buttons -->
          <div class="edit-add-actions">
            <button type="button" class="edit-add-btn" @click="triggerImageInput">
              <svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                <rect x="3" y="3" width="18" height="18" rx="2"/><circle cx="9" cy="9" r="2"/><path d="m21 15-3.086-3.086a2 2 0 0 0-2.828 0L6 21"/>
              </svg>
              Add Photo
            </button>
            <button
              type="button"
              class="edit-add-btn"
              :disabled="!!(currentVideoUrl || newVideoPreview)"
              @click="triggerVideoInput"
            >
              <svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                <path d="m22 8-6 4 6 4V8Z"/><rect x="2" y="6" width="14" height="12" rx="2"/>
              </svg>
              Add Video
            </button>
          </div>

          <input ref="imageInputRef" type="file" accept="image/*" multiple hidden @change="onImageFilesSelected" />
          <input ref="videoInputRef" type="file" accept="video/*" hidden @change="onVideoFileSelected" />
        </div>

        <div class="edit-modal-footer">
          <button class="edit-cancel-btn" @click="closeModal">Cancel</button>
          <button class="edit-save-btn" :disabled="isSaving" @click="saveChanges">
            {{ isSaving ? 'Saving...' : 'Save Changes' }}
          </button>
        </div>

      </div>
    </div>
  </Teleport>
</template>

<style scoped>
.edit-modal-overlay {
  position: fixed;
  inset: 0;
  background: rgba(0, 0, 0, 0.5);
  z-index: 1000;
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 20px;
}

.edit-modal {
  background: #ffffff;
  border-radius: 20px;
  width: 100%;
  max-width: 520px;
  max-height: 88vh;
  display: flex;
  flex-direction: column;
  overflow: hidden;
}

.edit-modal-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 18px 20px;
  border-bottom: 1px solid #f1f5f9;
}

.edit-modal-header h3 {
  margin: 0;
  font-size: 16px;
  font-weight: 700;
  color: #1e293b;
}

.edit-close-btn {
  background: #f1f5f9;
  border: none;
  width: 32px;
  height: 32px;
  border-radius: 50%;
  cursor: pointer;
  color: #64748b;
  font-size: 14px;
}

.edit-modal-body {
  padding: 18px 20px;
  overflow-y: auto;
  display: flex;
  flex-direction: column;
  gap: 14px;
}

.edit-textarea {
  width: 100%;
  border: 1px solid #e2e8f0;
  background: #f8fafc;
  border-radius: 14px;
  padding: 12px 14px;
  font-size: 14px;
  font-family: inherit;
  color: #334155;
  resize: vertical;
  outline: none;
  box-sizing: border-box;
}

.edit-textarea:focus {
  border-color: #0066ff;
}

.edit-media-grid {
  display: grid;
  grid-template-columns: repeat(3, 1fr);
  gap: 8px;
}

.edit-media-item {
  position: relative;
  aspect-ratio: 1 / 1;
  border-radius: 10px;
  overflow: hidden;
}

.edit-media-item img {
  width: 100%;
  height: 100%;
  object-fit: cover;
  display: block;
}

.edit-video-wrapper {
  position: relative;
  border-radius: 10px;
  overflow: hidden;
  background: #000;
}

.edit-video-preview {
  width: 100%;
  max-height: 260px;
  display: block;
}

.edit-media-remove {
  position: absolute;
  top: 6px;
  right: 6px;
  width: 24px;
  height: 24px;
  border-radius: 50%;
  border: none;
  background: rgba(0, 0, 0, 0.6);
  color: #ffffff;
  font-size: 12px;
  cursor: pointer;
  display: flex;
  align-items: center;
  justify-content: center;
}

.edit-media-badge {
  position: absolute;
  bottom: 6px;
  left: 6px;
  background: #0066ff;
  color: #ffffff;
  font-size: 10px;
  font-weight: 700;
  padding: 2px 8px;
  border-radius: 10px;
}

.edit-media-empty {
  text-align: center;
  color: #94a3b8;
  font-size: 13px;
  padding: 10px 0;
}

.edit-add-actions {
  display: flex;
  gap: 10px;
}

.edit-add-btn {
  flex: 1;
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 6px;
  background: #f1f5f9;
  border: none;
  border-radius: 12px;
  padding: 10px 0;
  font-size: 13px;
  font-weight: 600;
  color: #334155;
  cursor: pointer;
}

.edit-add-btn:hover {
  background: #e2e8f0;
}

.edit-add-btn:disabled {
  opacity: 0.5;
  cursor: not-allowed;
}

.edit-modal-footer {
  display: flex;
  justify-content: flex-end;
  gap: 10px;
  padding: 16px 20px;
  border-top: 1px solid #f1f5f9;
}

.edit-cancel-btn {
  background: #f1f5f9;
  color: #475569;
  border: none;
  padding: 10px 20px;
  border-radius: 20px;
  font-size: 13px;
  font-weight: 600;
  cursor: pointer;
}

.edit-save-btn {
  background: #0066ff;
  color: #ffffff;
  border: none;
  padding: 10px 22px;
  border-radius: 20px;
  font-size: 13px;
  font-weight: 600;
  cursor: pointer;
}

.edit-save-btn:disabled {
  opacity: 0.6;
  cursor: not-allowed;
}
</style>