<script setup>
import { ref, computed, onMounted, onUnmounted } from 'vue'
import { Vue3Lottie } from 'vue3-lottie'

const emit = defineEmits(['close', 'posted'])

onMounted(() => {
  document.body.style.overflow = 'hidden'
})

onUnmounted(() => {
  document.body.style.overflow = ''
})

const title = ref('')
const content = ref('')
const visibility = ref('public') 
const category = ref('Motivation')
const posting = ref(false)

const categoryOptions = [
  { name: 'Motivation', animation: '/animations/motivation.json' },
  { name: 'Life', emoji: '🌿' },
  { name: 'Success', emoji: '🏆' },
  { name: 'Love', emoji: '❤️' },
  { name: 'Inspiration', emoji: '💡' },
  { name: 'Wisdom', emoji: '📖' },
]

const charCount = computed(() => content.value.length)
const maxChars = 500

function handleOverlayClick() {
  emit('close')
}

function saveDraft() {
  console.log('draft saved', { title: title.value, content: content.value })
  // TODO: save to localStorage or backend draft endpoint
}

function handlePost() {
  if (!title.value.trim() || !content.value.trim()) return
  posting.value = true

  emit('posted', {
    title: title.value.trim(),
    content: content.value.trim(),
    visibility: visibility.value,
    category: category.value
  })

  title.value = ''
  content.value = ''
  posting.value = false
}

</script>

<template>
  <div class="modal-overlay" @click.self="handleOverlayClick">
    <div class="modal-box">

      <!-- Header -->
      <div class="modal-header">
        <input
          v-model="title"
          type="text"
          class="title-input"
          placeholder="Input quote name"
        />

        <div class="header-actions">
            <button class="close-btn" @click="emit('close')">
                <svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                <line x1="18" y1="6" x2="6" y2="18"/><line x1="6" y1="6" x2="18" y2="18"/>
                </svg>
            </button>
        </div>
      </div>

      <!-- Toolbar -->
     <div class="editor-toolbar">
        <div class="tb-group">
            <button class="tb-btn" title="Heading"><b>H</b></button>
            <button class="tb-btn" title="Bold"><b>B</b></button>
            <button class="tb-btn" title="Italic"><i>I</i></button>
            <button class="tb-btn" title="Strikethrough"><s>S</s></button>
        </div>
        <span class="tb-divider"></span>
        <div class="tb-group">
            <button class="tb-btn" title="Link">🔗</button>
            <button class="tb-btn" title="Image">🖼️</button>
            <button class="tb-btn" title="Code">{ }</button>
        </div>
        <span class="tb-divider"></span>
        <div class="tb-group">
            <button class="tb-btn" title="Bullet list">☰</button>
            <button class="tb-btn" title="Numbered list">≡</button>
            <button class="tb-btn" title="Checklist">☑</button>
            <button class="tb-btn" title="Table">⊞</button>
        </div>
        <span class="tb-spacer"></span>
        <span class="char-count">{{ charCount }}/{{ maxChars }}</span>
    </div>

      <!-- Editor body -->
      <textarea
        v-model="content"
        class="editor-body"
        :maxlength="maxChars"
        placeholder="Write your quote here..."
      ></textarea>

        <!-- Category picker -->
        <div class="category-picker">
        <span class="category-picker-label">Category:</span>
        <div class="category-picker-options">
           <button
                v-for="opt in categoryOptions"
                :key="opt.name"
                class="category-pill"
                :class="{ active: category === opt.name }"
                @click="category = opt.name"
                >
                <span v-if="opt.animation" class="pill-lottie">
                    <ClientOnly>
                    <Vue3Lottie
                        :animationLink="opt.animation"
                        :width="18"
                        :height="18"
                        :loop="true"
                        :autoplay="true"
                    />
                    </ClientOnly>
                </span>
                <span v-else>{{ opt.emoji }}</span>
                {{ opt.name }}
                </button>
        </div>
        </div>

      <!-- Footer -->
      <div class="modal-footer">
        <div class="visibility-toggle">
          <button
            class="vis-option"
            :class="{ active: visibility === 'public' }"
            @click="visibility = 'public'"
          >
            <span class="radio-dot" :class="{ filled: visibility === 'public' }"></span>
            Public
          </button>
          <button
            class="vis-option"
            :class="{ active: visibility === 'private' }"
            @click="visibility = 'private'"
          >
            <span class="radio-dot" :class="{ filled: visibility === 'private' }"></span>
            Private
          </button>
        </div>

        <button
          class="post-btn"
          :disabled="!title.trim() || !content.trim() || posting"
          @click="handlePost"
        >
          Post
        </button>
      </div>

    </div>
  </div>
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
  overflow-y: auto;
}

.modal-box {
  max-height: 90vh;
  display: flex;
  flex-direction: column;
}

.editor-body {
  flex: 1;
  overflow-y: auto;
}
.modal-box {
  background: #ffffff;
  border-radius: 24px;
  width: 100%;
  max-width: 620px;
  overflow: hidden;
  box-shadow: 0 25px 60px rgba(15, 23, 42, 0.3);
}

.modal-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 22px 24px;
  background: linear-gradient(135deg, #eff6ff, #ffffff);
  border-bottom: 1px solid #eef2f7;
  gap: 12px;
}

.title-input {
  flex: 1;
  border: none;
  outline: none;
  background: transparent;
  font-size: 18px;
  font-weight: 800;
  color: #0f172a;
}

.title-input::placeholder {
  color: #94a3b8;
  font-weight: 600;
}

.header-actions {
  display: flex;
  align-items: center;
  gap: 10px;
}

.draft-btn {
  background: #ffffff;
  color: #2563eb;
  border: 1.5px solid #dbeafe;
  border-radius: 10px;
  padding: 8px 16px;
  font-size: 13px;
  font-weight: 700;
  cursor: pointer;
  white-space: nowrap;
  transition: background 0.15s ease;
}

.draft-btn:hover {
  background: #eff6ff;
}

.close-btn {
  background: #f1f5f9;
  border: none;
  border-radius: 50%;
  width: 34px;
  height: 34px;
  display: flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
  color: #64748b;
  flex-shrink: 0;
  transition: background 0.15s ease;
}

.close-btn:hover {
  background: #e2e8f0;
  color: #0f172a;
}

/* Toolbar */
.editor-toolbar {
  display: flex;
  align-items: center;
  gap: 4px;
  padding: 12px 24px;
  background: #f8fafc;
  border-bottom: 1px solid #eef2f7;
  flex-wrap: wrap;
}

.tb-btn {
  background: transparent;
  border: none;
  cursor: pointer;
  font-size: 13px;
  color: #64748b;
  width: 32px;
  height: 32px;
  display: flex;
  align-items: center;
  justify-content: center;
  border-radius: 8px;
  transition: all 0.15s ease;
}
.tb-btn:hover {
  background: #e2e8f0;
  color: #0f172a;
}
.tb-btn.is-active {
  background: #dbeafe;
  color: #2563eb;
}

.tb-divider {
  width: 1px;
  height: 20px;
  background: #e2e8f0;
  margin: 0 8px;
}

.tb-spacer {
  flex: 1;
}

.tb-group {
  display: flex;
  align-items: center;
  gap: 2px;
  background: #ffffff;
  border: 1px solid #eef2f7;
  border-radius: 10px;
  padding: 3px;
}

.char-count {
  font-size: 12px;
  color: #94a3b8;
  font-weight: 700;
  background: #ffffff;
  border: 1px solid #e2e8f0;
  padding: 4px 10px;
  border-radius: 20px;
}

/* Editor body */
.editor-body {
  width: 100%;
  min-height: 200px;
  border: none;
  outline: none;
  resize: none;
  padding: 24px;
  font-size: 15px;
  color: #0f172a;
  font-family: inherit;
  box-sizing: border-box;
  line-height: 1.7;
}

.editor-body::placeholder {
  color: #cbd5e1;
}

/* Footer */
.modal-footer {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 18px 24px;
  background: #f8fafc;
  border-top: 1px solid #eef2f7;
}

.visibility-toggle {
  display: flex;
  gap: 20px;
}

.vis-option {
  display: flex;
  align-items: center;
  gap: 8px;
  background: none;
  border: none;
  cursor: pointer;
  font-size: 14px;
  font-weight: 700;
  color: #94a3b8;
  transition: color 0.15s ease;
}

.vis-option.active {
  color: #0f172a;
}

.radio-dot {
  width: 18px;
  height: 18px;
  border-radius: 50%;
  border: 2px solid #cbd5e1;
  display: inline-block;
  transition: border-color 0.15s ease;
}

.radio-dot.filled {
  border-color: #2563eb;
  background: radial-gradient(circle, #2563eb 40%, transparent 45%);
}

.post-btn {
  background: linear-gradient(135deg, #2563eb, #1d4ed8);
  color: #ffffff;
  border: none;
  border-radius: 12px;
  padding: 11px 32px;
  font-size: 14px;
  font-weight: 700;
  cursor: pointer;
  box-shadow: 0 4px 12px rgba(37, 99, 235, 0.3);
  transition: transform 0.15s ease, box-shadow 0.15s ease;
}

.post-btn:disabled {
  background: #cbd5e1;
  box-shadow: none;
  cursor: not-allowed;
}

.post-btn:not(:disabled):hover {
  transform: translateY(-1px);
  box-shadow: 0 6px 16px rgba(37, 99, 235, 0.4);
}

.pill-lottie {
  width: 18px;
  height: 18px;
  display: flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
}

.category-picker {
  padding: 14px 24px;
  border-top: 1px solid #eef2f7;
  background: #f8fafc;
}

.category-picker-label {
  font-size: 12px;
  font-weight: 700;
  color: #64748b;
  display: block;
  margin-bottom: 10px;
}

.category-picker-options {
  display: flex;
  flex-wrap: wrap;
  gap: 8px;
}

.category-pill {
  display: flex;
  align-items: center;
  gap: 6px;
  background: #ffffff;
  border: 1.5px solid #e2e8f0;
  border-radius: 20px;
  padding: 6px 14px;
  font-size: 13px;
  font-weight: 600;
  color: #64748b;
  cursor: pointer;
  transition: all 0.15s ease;
}

.category-pill:hover {
  border-color: #93c5fd;
  color: #2563eb;
}

.category-pill.active {
  background: #2563eb;
  border-color: #2563eb;
  color: #ffffff;
}
</style>