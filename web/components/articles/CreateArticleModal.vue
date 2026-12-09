<script setup>
import { ref, watch, nextTick, onMounted } from 'vue'

const props = defineProps({
  modelValue: { type: Boolean, default: false }
})
const emit = defineEmits(['update:modelValue', 'created'])

const { categories, fetchCategories, createArticle } = useArticles()

const title = ref('')
const content = ref('')
const tags = ref('')
const categoryId = ref('')
const coverImage = ref('')      
const coverImageFile = ref(null)  
const submitting = ref(false)
const errorMsg = ref('')

const contentRef = ref(null)
const imageInputRef = ref(null)

onMounted(() => {
  fetchCategories()
})

function resetForm() {
  title.value = ''
  content.value = ''
  tags.value = ''
  categoryId.value = ''
  coverImage.value = ''
  coverImageFile.value = null
  errorMsg.value = ''
}

function closeModal() {
  emit('update:modelValue', false)
}

watch(() => props.modelValue, (val) => {
  if (val) resetForm()
})
function execFormat(command, value = null) {
  contentRef.value?.focus()
  document.execCommand(command, false, value)
  content.value = contentRef.value?.innerHTML || ''
}

function insertLink() {
  const url = window.prompt('Enter URL:')
  if (!url) return
  contentRef.value?.focus()
  document.execCommand('createLink', false, url)
  content.value = contentRef.value?.innerHTML || ''
}

function onContentInput(e) {
  content.value = e.target.innerHTML
}

const toolbarActions = [
  { icon: 'H', label: 'Heading', action: () => execFormat('formatBlock', 'H2') },
  { icon: 'B', label: 'Bold', action: () => execFormat('bold') },
  { icon: 'I', label: 'Italic', action: () => execFormat('italic') },
  { icon: '🔗', label: 'Link', action: () => insertLink() },
  { icon: '🖼', label: 'Image', action: () => triggerImageUpload() },
]

function triggerImageUpload() {
  imageInputRef.value?.click()
}

function handleImageSelected(e) {
  const file = e.target.files?.[0]
  if (!file) return

  coverImageFile.value = file
  coverImage.value = URL.createObjectURL(file)
  e.target.value = ''
}

function removeCoverImage() {
  coverImage.value = ''
  coverImageFile.value = null
}

async function handleSubmit() {
  errorMsg.value = ''

  if (!title.value.trim()) {
    errorMsg.value = 'Please enter a title'
    return
  }
  if (!content.value.trim()) {
    errorMsg.value = 'Please enter the article content'
    return
  }
  if (!categoryId.value) {
    errorMsg.value = 'Please select a category'
    return
  }

  submitting.value = true

  try {
    const created = await createArticle({
      title: title.value.trim(),
      description: content.value.trim().slice(0, 120),
      content: content.value.trim(),
      category_id: categoryId.value,
      tags: tags.value.trim(),
      coverImageFile: coverImageFile.value
    })
    emit('created', created)
  } catch (err) {
    console.error('Create article failed:', err)
    errorMsg.value = err?.data?.message || 'Failed to create article. Please try again.'
  } finally {
    submitting.value = false
  }
}

function saveDraft() {
 
  console.log('Draft saved (UI only):', { title: title.value, content: content.value })
  closeModal()
}
</script>

<template>
  <Teleport to="body">
    <div v-if="modelValue" class="modal-overlay" @click.self="closeModal">
      <div class="editor-card">

        <!-- Header: Title + Draft + Profile -->
        <div class="editor-header">
          <input
            v-model="title"
            type="text"
            placeholder="Enter the title article....."
            class="title-input"
          />
         <div class="header-actions">
            <button type="button" class="draft-btn" @click="saveDraft">Draft </button>
            <button type="button" class="modal-close" @click="closeModal">✕</button>
          </div>
        </div>

        <!-- Toolbar -->
        <div class="editor-toolbar">
          <button
            v-for="t in toolbarActions"
            :key="t.label"
            type="button"
            class="toolbar-btn"
            :title="t.label"
            @mousedown.prevent
            @click="t.action()"
          >{{ t.icon }}</button>

          <input
            ref="imageInputRef"
            type="file"
            accept="image/*"
            style="display: none"
            @change="handleImageSelected"
          />
        </div>

        <p v-if="errorMsg" class="error-msg">{{ errorMsg }}</p>

        <!-- Content area -->
        <div class="editor-body">
          <div v-if="coverImage" class="cover-preview">
            <img :src="coverImage" alt="Cover" />
              <button type="button" class="remove-cover-btn" @click="removeCoverImage">✕</button>
          </div>

         <div
            ref="contentRef"
            class="content-textarea"
            contenteditable="true"
            data-placeholder="Write your article content here... (Click 🖼 above to insert an image)"
            @input="onContentInput"
          ></div>
        </div>
        <div class="tags-row">
          <label class="field-label">Category</label>
          <select v-model="categoryId" class="tags-input">
           <option value="" disabled>-- Select Category --</option>
            <option v-for="c in categories" :key="c.id" :value="c.id">{{ c.name }}</option>
          </select>
        </div>

        <div class="tags-row">
<label class="field-label">Tags (separate with commas ,)</label>
          <input v-model="tags" type="text" placeholder="AI, Tech, Innovation" class="tags-input" />
        </div>

        <!-- Footer: post -->
        <div class="editor-footer">
          <button type="submit" class="btn-post" :disabled="submitting" @click="handleSubmit">
            {{ submitting ? 'Posting...' : 'Post' }}
          </button>
        </div>

      </div>
    </div>
  </Teleport>
</template>

<style scoped>
.modal-overlay {
  position: fixed;
  inset: 0;
  background: rgba(15, 23, 42, 0.55);
  display: flex;
  align-items: center;
  justify-content: center;
  z-index: 1000;
  padding: 20px;
}

.editor-card {
  background: #ffffff;
  border-radius: 20px;
  width: 720px;
  max-width: 96vw;
  max-height: 90vh;
  overflow-y: auto;
  padding: 20px 22px;
  display: flex;
  flex-direction: column;
  gap: 14px;
}

/* Header */
.editor-header {
  display: flex;
  align-items: center;
  gap: 16px;
  padding-bottom: 4px;
}

.title-input {
  flex: 1;
  border: 1px solid #e2e8f0;
  border-radius: 12px;
  padding: 12px 16px;
  font-size: 16px;
  font-weight: 700;
  color: #1e293b;
  outline: none;
}

.title-input:focus {
  border-color: #2563eb;
}

.header-actions {
  display: flex;
  align-items: center;
  gap: 8px;
  flex-shrink: 0;
}

.draft-btn {
  border: 1px solid #cbd5e1;
  background: #ffffff;
  color: #475569;
  font-size: 13px;
  font-weight: 700;
  padding: 10px 14px;
  border-radius: 10px;
  cursor: pointer;
  white-space: nowrap;
}

.draft-btn:hover {
  background: #f8fafc;
}

.profile-circle {
  width: 38px;
  height: 38px;
  border-radius: 50%;
  background: #eff6ff;
  display: flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
}

.modal-close {
  background: #f1f5f9;
  border: none;
  width: 32px;
  height: 32px;
  border-radius: 50%;
  cursor: pointer;
  font-size: 14px;
  color: #64748b;
  flex-shrink: 0;
}

/* Toolbar */
.editor-toolbar {
  display: flex;
  align-items: center;
  gap: 4px;
  border: 1px solid #e2e8f0;
  border-radius: 12px;
  padding: 6px 8px;
  background: #f8fafc;
}

.toolbar-btn {
  width: 34px;
  height: 34px;
  border-radius: 8px;
  border: none;
  background: transparent;
  color: #475569;
  font-size: 14px;
  font-weight: 700;
  cursor: pointer;
  display: flex;
  align-items: center;
  justify-content: center;
  transition: background 0.15s ease, color 0.15s ease;
}

.toolbar-btn:hover {
  background: #ffffff;
  color: #2563eb;
  box-shadow: 0 1px 2px rgba(0, 0, 0, 0.05);
}

.toolbar-btn:active {
  background: #eff6ff;
}


.toolbar-btn:hover {
  background: #eff6ff;
  color: #2563eb;
}

/* Body */
.editor-body {
  border: 1px solid #e2e8f0;
  border-radius: 12px;
  overflow: hidden;
}

.cover-preview {
  position: relative;
  width: 100%;
  max-height: 240px;
  overflow: hidden;
}

.cover-preview img {
  width: 100%;
  display: block;
  object-fit: cover;
  max-height: 240px;
}

.remove-cover-btn {
  position: absolute;
  top: 8px;
  right: 8px;
  background: rgba(15, 23, 42, 0.6);
  color: #ffffff;
  border: none;
  width: 26px;
  height: 26px;
  border-radius: 50%;
  cursor: pointer;
}

.content-textarea {
  width: 100%;
  box-sizing: border-box;
  border: none;
  outline: none;
  padding: 16px;
  font-size: 14px;
  line-height: 1.7;
  font-family: inherit;
  min-height: 200px;
  overflow-y: auto;
}

.content-textarea:empty::before {
  content: attr(data-placeholder);
  color: #94a3b8;
  pointer-events: none;
}

.tags-row {
  display: flex;
  flex-direction: column;
  gap: 6px;
}

.field-label {
  font-size: 12.5px;
  font-weight: 700;
  color: #475569;
}

.tags-input {
  border: 1px solid #e2e8f0;
  border-radius: 10px;
  padding: 11px 14px;
  font-size: 14px;
  outline: none;
  transition: border-color 0.15s ease;
  background: #ffffff;
  color: #1e293b;
}

.tags-input:focus {
  border-color: #2563eb;
  box-shadow: 0 0 0 3px rgba(37, 99, 235, 0.1);
}

select.tags-input {
  cursor: pointer;
  appearance: none;
  background-image: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='16' height='16' viewBox='0 0 24 24' fill='none' stroke='%2364748b' stroke-width='2'%3E%3Cpolyline points='6 9 12 15 18 9'/%3E%3C/svg%3E");
  background-repeat: no-repeat;
  background-position: right 14px center;
  padding-right: 36px;
}

.error-msg {
  background: #fef2f2;
  color: #dc2626;
  padding: 8px 12px;
  border-radius: 8px;
  font-size: 13px;
  margin: 0;
}

/* Footer */
.editor-footer {
  display: flex;
  align-items: center;
  gap: 18px;
  padding-top: 6px;
  border-top: 1px solid #f1f5f9;
}

.visibility-option {
  display: flex;
  align-items: center;
  gap: 6px;
  font-size: 13px;
  font-weight: 600;
  color: #475569;
  cursor: pointer;
}

.btn-post {
  margin-left: auto;
  background: #2563eb;
  color: #ffffff;
  border: none;
  border-radius: 10px;
  padding: 10px 26px;
  font-weight: 700;
  font-size: 14px;
  cursor: pointer;
}

.btn-post:disabled {
  opacity: 0.6;
  cursor: not-allowed;
}

.btn-post:hover:not(:disabled) {
  background: #1d4ed8;
}
</style>