<script setup>
import { ref } from 'vue'

const activeContentTab = ref('course') 

const props = defineProps({
  sections: { type: Array, default: () => [] }
}) 


function toggleSection(section) {
  section.open = !section.open
}

/* AI Assistant chat   */
const chatMessage = ref('')
const chatHistory = ref([])

function sendMessage() {
  const text = chatMessage.value.trim()
  if (!text) return
  chatHistory.value.push({ role: 'user', text })
  chatMessage.value = ''
  // TODO: replace with real AI call
  chatHistory.value.push({ role: 'ai', text: 'This is a placeholder response.' })
}
</script>

<template>
  <div class="lesson-content">
    <!-- Content Course / AI Assistant tabs -->
    <div class="content-tab-row">
      <button class="content-tab-btn" :class="{ active: activeContentTab === 'course' }" @click="activeContentTab = 'course'">
        Content Course
      </button>
      <button class="content-tab-btn" :class="{ active: activeContentTab === 'ai' }" @click="activeContentTab = 'ai'">
        AI Assistant
      </button>
    </div>

    <!-- Sections accordion -->
    <div v-if="activeContentTab === 'course'" class="section-list">
      <div v-for="section in props.sections" :key="section.id" class="section-card">
        <button class="section-header" @click="toggleSection(section)">
          <div class="section-header-left">
            <span class="section-badge">{{ section.title }}</span>
            <span class="section-name">{{ section.name }}</span>
          </div>
          <div class="section-header-right">
            <span class="section-meta">{{ section.completed }}/{{ section.total }} · {{ section.duration }}</span>
            <svg class="chevron" :class="{ open: section.open }" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="16" height="16">
              <polyline points="6 9 12 15 18 9" />
            </svg>
          </div>
        </button>
        <div v-if="section.open" class="section-body">
            <p v-if="!section.lessons || section.lessons.length === 0" class="section-placeholder">
                Lesson list for this section goes here.
            </p>
            <div v-else class="lesson-row" v-for="lesson in section.lessons" :key="lesson.id">
                <button class="lesson-play-btn" aria-label="Play lesson">
                <svg viewBox="0 0 24 24" fill="currentColor" width="12" height="12">
                    <polygon points="5 3 19 12 5 21 5 3" />
                </svg>
                </button>
                <span class="lesson-id">{{ lesson.id }}</span>
                <span class="lesson-name">{{ lesson.name }}</span>
                <span class="lesson-duration">{{ lesson.duration }}</span>
            </div>
        </div>
      </div>
    </div>

    <!-- AI Assistant chat -->
    <div v-else class="ai-assistant">
      <div class="chat-history">
        <p v-if="chatHistory.length === 0" class="chat-empty">Ask anything about this lesson.</p>
        <div v-for="(msg, i) in chatHistory" :key="i" class="chat-msg" :class="msg.role">
          {{ msg.text }}
        </div>
      </div>
      <div class="chat-input-row">
        <input
          v-model="chatMessage"
          type="text"
          placeholder="input text ask ai....."
          @keyup.enter="sendMessage"
        />
        <button class="chat-send-btn" @click="sendMessage" aria-label="Send">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="16" height="16">
            <line x1="22" y1="2" x2="11" y2="13" /><polygon points="22 2 15 22 11 13 2 9 22 2" />
          </svg>
        </button>
      </div>
    </div>
  </div>
</template>

<style scoped>

.lesson-row {
  display: flex;
  align-items: center;
  gap: 12px;
  padding: 12px 0;
  border-bottom: 1px solid #f1f5f9;
}

.lesson-row:last-child {
  border-bottom: none;
}

.lesson-play-btn {
  width: 30px;
  height: 30px;
  border-radius: 50%;
  background: #dbeafe;
  color: #2563eb;
  border: none;
  display: flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
  flex-shrink: 0;
}

.lesson-id {
  font-size: 12.5px;
  font-weight: 700;
  color: #94a3b8;
  width: 26px;
  flex-shrink: 0;
}

.lesson-name {
  font-size: 13.5px;
  color: #0f172a;
  flex: 1;
}

.lesson-duration {
  font-size: 12.5px;
  color: #94a3b8;
  flex-shrink: 0;
}


.lesson-content {
  display: flex;
  flex-direction: column;
  gap: 16px;
}

/* ---- Content tabs ---- */
.content-tab-row {
  display: flex;
  gap: 8px;
}

.content-tab-btn {
  background: #f1f5f9;
  border: none;
  color: #475569;
  font-size: 13px;
  font-weight: 700;
  padding: 10px 20px;
  border-radius: 10px;
  cursor: pointer;
}

.content-tab-btn.active {
  background: #2563eb;
  color: #ffffff;
}

/* ---- Sections ---- */
.section-list {
  display: flex;
  flex-direction: column;
  gap: 12px;
}

.section-card {
  background: #ffffff;
  border: 1px solid #f1f5f9;
  border-radius: 14px;
  overflow: hidden;
}

.section-header {
  width: 100%;
  display: flex;
  align-items: center;
  justify-content: space-between;
  background: none;
  border: none;
  padding: 14px 16px;
  cursor: pointer;
  text-align: left;
}

.section-header-left {
  display: flex;
  align-items: center;
  gap: 10px;
}

.section-badge {
  background: #dbeafe;
  color: #2563eb;
  font-size: 12px;
  font-weight: 800;
  width: 26px;
  height: 26px;
  border-radius: 8px;
  display: flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
}

.section-name {
  font-size: 13.5px;
  font-weight: 700;
  color: #0f172a;
}

.section-header-right {
  display: flex;
  align-items: center;
  gap: 10px;
}

.section-meta {
  font-size: 12px;
  color: #94a3b8;
  white-space: nowrap;
}

.chevron {
  color: #64748b;
  transition: transform 0.2s;
  flex-shrink: 0;
}

.chevron.open {
  transform: rotate(180deg);
}

.section-body {
  padding: 0 16px 14px;
  border-top: 1px solid #f1f5f9;
}

.section-placeholder {
  font-size: 12.5px;
  color: #94a3b8;
  padding-top: 12px;
  margin: 0;
}

/* ---- AI Assistant ---- */
.ai-assistant {
  display: flex;
  flex-direction: column;
  gap: 14px;
  min-height: 280px;
}

.chat-history {
  flex: 1;
  display: flex;
  flex-direction: column;
  gap: 8px;
}

.chat-empty {
  color: #94a3b8;
  font-size: 12.5px;
  margin: 0;
}

.chat-msg {
  max-width: 75%;
  padding: 10px 14px;
  border-radius: 12px;
  font-size: 13px;
  line-height: 1.5;
}

.chat-msg.user {
  align-self: flex-end;
  background: #2563eb;
  color: #ffffff;
}

.chat-msg.ai {
  align-self: flex-start;
  background: #f1f5f9;
  color: #0f172a;
}

.chat-input-row {
  display: flex;
  align-items: center;
  gap: 10px;
  border: 1px solid #f1f5f9;
  border-radius: 14px;
  padding: 10px 14px;
}

.chat-input-row input {
  flex: 1;
  border: none;
  outline: none;
  background: transparent;
  font-size: 13.5px;
  color: #0f172a;
}

.chat-send-btn {
  width: 34px;
  height: 34px;
  border-radius: 50%;
  background: #dbeafe;
  color: #2563eb;
  border: none;
  display: flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
  flex-shrink: 0;
}
</style>