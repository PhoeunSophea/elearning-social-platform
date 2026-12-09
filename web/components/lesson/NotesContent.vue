<script setup>
import { ref, computed } from 'vue'

const props = defineProps({
  course: { type: Object, required: true }
})

const filterLecture = ref('All lectures')
const sortBy = ref('Sort by recent')

/* Mock notes data — later replace with real API per course */
const notes = ref([
  { id: 1, timestamp: '00:12:50', text: 'ចាំណាំ: ត្រូវពិនិត្យមើល contrast ពណ៌ម្តងទៀត មុននឹងបញ្ចប់ section នេះ។', lecture: 'Lecture 1: Introduction to UX/UI', createdAt: '2 hours ago' },
])

const showModal = ref(false)
const noteTimestamp = ref('00:50:00')
const noteText = ref('')

function openCreateNote() {
  noteText.value = ''
  showModal.value = true
}

function cancelNote() {
  showModal.value = false
}

function saveNote() {
  if (!noteText.value.trim()) return
  notes.value.unshift({
    id: Date.now(),
    timestamp: noteTimestamp.value,
    text: noteText.value.trim(),
    lecture: 'Current lecture',
    createdAt: 'just now',
  })
  showModal.value = false
}
</script>

<template>
  <div class="notes">
    <button class="create-note-btn" @click="openCreateNote">
      <span>Create note : {{ noteTimestamp }}</span>
      <span class="plus-icon">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="16" height="16">
          <line x1="12" y1="5" x2="12" y2="19" /><line x1="5" y1="12" x2="19" y2="12" />
        </svg>
      </span>
    </button>

    <div class="filter-row">
      <select v-model="filterLecture" class="filter-select">
        <option>All lectures</option>
      </select>
      <select v-model="sortBy" class="filter-select">
        <option>Sort by recent</option>
        <option>Sort by oldest</option>
      </select>
    </div>

    <div class="note-list">
      <div v-for="note in notes" :key="note.id" class="note-card">
        <div class="note-header">
          <span class="note-timestamp">{{ note.timestamp }}</span>
          <span class="note-meta">{{ note.lecture }} · {{ note.createdAt }}</span>
        </div>
        <p class="note-text">{{ note.text }}</p>
      </div>

      <p v-if="notes.length === 0" class="empty-state">
        No notes yet. Click "Create note" to add your first one.
      </p>
    </div>

    <!-- Modal -->
    <div v-if="showModal" class="modal-overlay" @click.self="cancelNote">
      <div class="modal-box">
        <div class="modal-timestamp">{{ noteTimestamp }}</div>
        <div class="modal-toolbar">
          <button type="button" title="Bold"><b>B</b></button>
          <button type="button" title="Italic"><i>I</i></button>
          <button type="button" title="Quote">"</button>
          <button type="button" title="Link">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="14" height="14"><path d="M10 13a5 5 0 0 0 7.54.54l3-3a5 5 0 0 0-7.07-7.07l-1.72 1.71"/><path d="M14 11a5 5 0 0 0-7.54-.54l-3 3a5 5 0 0 0 7.07 7.07l1.71-1.71"/></svg>
          </button>
          <button type="button" title="List">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="14" height="14"><line x1="8" y1="6" x2="21" y2="6"/><line x1="8" y1="12" x2="21" y2="12"/><line x1="8" y1="18" x2="21" y2="18"/><line x1="3" y1="6" x2="3.01" y2="6"/><line x1="3" y1="12" x2="3.01" y2="12"/><line x1="3" y1="18" x2="3.01" y2="18"/></svg>
          </button>
          <button type="button" title="Table">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="14" height="14"><rect x="3" y="3" width="18" height="18" rx="2"/><line x1="3" y1="9" x2="21" y2="9"/><line x1="3" y1="15" x2="21" y2="15"/><line x1="12" y1="3" x2="12" y2="21"/></svg>
          </button>
        </div>
        <textarea
          v-model="noteText"
          class="modal-textarea"
          placeholder="Write your note here..."
        ></textarea>
        <div class="modal-actions">
          <button class="btn-cancel" @click="cancelNote">Cancel</button>
          <button class="btn-save" @click="saveNote">Save</button>
        </div>
      </div>
    </div>
  </div>
</template>

<style scoped>
.notes {
  display: flex;
  flex-direction: column;
  gap: 14px;
}

/* ---- Create note button ---- */
.create-note-btn {
  display: flex;
  align-items: center;
  justify-content: space-between;
  background: #f8fafc;
  border: 1px dashed #cbd5e1;
  border-radius: 12px;
  padding: 14px 16px;
  color: #94a3b8;
  font-size: 13.5px;
  cursor: pointer;
  width: 100%;
  text-align: left;
}

.create-note-btn:hover {
  background: #f1f5f9;
}

.plus-icon {
  width: 26px;
  height: 26px;
  border-radius: 50%;
  background: #dbeafe;
  color: #2563eb;
  display: flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
}

/* ---- Filters ---- */
.filter-row {
  display: flex;
  gap: 10px;
}

.filter-select {
  border: 1px solid #f1f5f9;
  background: #f8fafc;
  border-radius: 8px;
  padding: 8px 12px;
  font-size: 12.5px;
  color: #0f172a;
  cursor: pointer;
}

/* ---- Note list ---- */
.note-list {
  display: flex;
  flex-direction: column;
  gap: 10px;
}

.note-card {
  background: #f8fafc;
  border-radius: 12px;
  padding: 14px;
}

.note-header {
  display: flex;
  align-items: center;
  gap: 10px;
  margin-bottom: 6px;
}

.note-timestamp {
  background: #dbeafe;
  color: #2563eb;
  font-size: 11.5px;
  font-weight: 700;
  padding: 3px 8px;
  border-radius: 6px;
}

.note-meta {
  font-size: 11.5px;
  color: #94a3b8;
}

.note-text {
  font-size: 13.5px;
  color: #334155;
  line-height: 1.6;
  margin: 0;
}

.empty-state {
  text-align: center;
  color: #94a3b8;
  font-size: 13px;
  padding: 20px 0;
}

/* ---- Modal ---- */
.modal-overlay {
  position: fixed;
  inset: 0;
  background: rgba(15, 23, 42, 0.5);
  display: flex;
  align-items: center;
  justify-content: center;
  z-index: 50;
}

.modal-box {
  background: #ffffff;
  border-radius: 16px;
  padding: 16px;
  width: 90%;
  max-width: 480px;
  display: flex;
  flex-direction: column;
  gap: 10px;
}

.modal-timestamp {
  align-self: flex-start;
  background: #f1f5f9;
  color: #334155;
  font-size: 12px;
  font-weight: 700;
  padding: 6px 12px;
  border-radius: 8px;
}

.modal-toolbar {
  display: flex;
  gap: 6px;
  border: 1px solid #f1f5f9;
  border-radius: 8px 8px 0 0;
  padding: 8px;
  background: #f8fafc;
}

.modal-toolbar button {
  width: 28px;
  height: 28px;
  border: none;
  background: none;
  color: #475569;
  border-radius: 6px;
  cursor: pointer;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 13px;
}

.modal-toolbar button:hover {
  background: #e2e8f0;
}

.modal-textarea {
  border: 1px solid #f1f5f9;
  border-top: none;
  border-radius: 0 0 8px 8px;
  padding: 12px;
  font-size: 13.5px;
  color: #0f172a;
  min-height: 180px;
  resize: vertical;
  outline: none;
  font-family: inherit;
}

.modal-actions {
  display: flex;
  justify-content: flex-end;
  gap: 10px;
}

.btn-cancel,
.btn-save {
  padding: 10px 20px;
  border-radius: 10px;
  font-size: 13.5px;
  font-weight: 700;
  cursor: pointer;
  border: none;
}

.btn-cancel {
  background: #f1f5f9;
  color: #475569;
}

.btn-save {
  background: #2563eb;
  color: #ffffff;
}
</style>