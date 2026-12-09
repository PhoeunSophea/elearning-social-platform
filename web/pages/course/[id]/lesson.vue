<script setup>
import { ref, computed } from 'vue'
import OverviewContent from '~/components/lesson/OverviewContent.vue'
import QnaContent from '~/components/lesson/QnaContent.vue'
import NotesContent from '~/components/lesson/NotesContent.vue'
import AnnouncementContent from '~/components/lesson/AnnouncementContent.vue'
import ReviewsContent from '~/components/lesson/ReviewsContent.vue'
import LearningToolsContent from '~/components/lesson/LearningToolsContent.vue'

const route = useRoute()
const { getCourseById } = useCourses()

const courseId = computed(() => Number(route.params.id))
const course = getCourseById(courseId.value)

/* ---- Video state (mock, replace with real player logic later) ---- */
const isPlaying = ref(false)
const currentTime = ref('00:12:50')
const duration = ref('1:12:00')
const videoProgress = ref(35)

/* ---- Sidebar tabs ---- */
const sidebarTabs = [
  { key: 'lesson', label: 'Lesson', icon: 'ti-book' },
  { key: 'overview', label: 'Overview', icon: 'ti-notebook' },
  { key: 'qna', label: 'Q&A', icon: 'ti-message-question' },
  { key: 'notes', label: 'Notes', icon: 'ti-notes' },
  { key: 'announcement', label: 'Announcement', icon: 'ti-speakerphone' },
  { key: 'reviews', label: 'Reviews', icon: 'ti-star' },
  { key: 'tools', label: 'Learning tools', icon: 'ti-tools' },
]

const activeSidebarTab = ref('lesson')
</script>

<template>
  <div v-if="course" class="lesson-page">
    <!-- Left: video + content area -->
    <div class="lesson-main">
      <div class="video-wrap">
        <img v-if="course.banner" :src="course.banner" alt="" class="video-poster" />
        <button class="play-btn" @click="isPlaying = !isPlaying" aria-label="Play">
          <svg viewBox="0 0 24 24" fill="currentColor" width="26" height="26"><path d="M8 5v14l11-7z" /></svg>
        </button>

        <div class="video-controls">
          <div class="video-progress">
            <div class="video-progress-fill" :style="{ width: videoProgress + '%' }"></div>
          </div>
          <div class="video-controls-row">
            <div class="video-controls-left">
              <button class="video-icon-btn" aria-label="Play/Pause">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="14" height="14"><rect x="6" y="4" width="4" height="16" /><rect x="14" y="4" width="4" height="16" /></svg>
              </button>
              <button class="video-icon-btn" aria-label="Volume">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="14" height="14"><polygon points="11 5 6 9 2 9 2 15 6 15 11 19 11 5" /><path d="M15.5 8.5a5 5 0 0 1 0 7" /></svg>
              </button>
              <span class="video-time">{{ currentTime }} / {{ duration }}</span>
            </div>
            <div class="video-controls-right">
              <button class="video-icon-btn" aria-label="Captions">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="14" height="14"><rect x="2" y="5" width="20" height="14" rx="2" /><path d="M7 12h.01M12 12h.01" /></svg>
              </button>
              <button class="video-icon-btn" aria-label="Settings">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="14" height="14"><circle cx="12" cy="12" r="3" /><path d="M19.4 15a1.65 1.65 0 0 0 .33 1.82l.06.06a2 2 0 1 1-2.83 2.83l-.06-.06a1.65 1.65 0 0 0-1.82-.33 1.65 1.65 0 0 0-1 1.51V21a2 2 0 0 1-4 0v-.09A1.65 1.65 0 0 0 9 19.4a1.65 1.65 0 0 0-1.82.33l-.06.06a2 2 0 1 1-2.83-2.83l.06-.06a1.65 1.65 0 0 0 .33-1.82 1.65 1.65 0 0 0-1.51-1H3a2 2 0 0 1 0-4h.09A1.65 1.65 0 0 0 4.6 9a1.65 1.65 0 0 0-.33-1.82l-.06-.06a2 2 0 1 1 2.83-2.83l.06.06a1.65 1.65 0 0 0 1.82.33H9a1.65 1.65 0 0 0 1-1.51V3a2 2 0 0 1 4 0v.09a1.65 1.65 0 0 0 1 1.51 1.65 1.65 0 0 0 1.82-.33l.06-.06a2 2 0 1 1 2.83 2.83l-.06.06a1.65 1.65 0 0 0-.33 1.82V9a1.65 1.65 0 0 0 1.51 1H21a2 2 0 0 1 0 4h-.09a1.65 1.65 0 0 0-1.51 1z" /></svg>
              </button>
              <button class="video-icon-btn" aria-label="Fullscreen">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="14" height="14"><path d="M15 3h6v6M9 21H3v-6M21 3l-7 7M3 21l7-7" /></svg>
              </button>
            </div>
          </div>
        </div>
      </div>

      <!-- Content area — swaps per sidebar tab. Each tab's real content comes in a later step. -->
     <div class="content-area">
      <LessonContent v-if="activeSidebarTab === 'lesson'" :sections="course.sections" />
      <OverviewContent v-else-if="activeSidebarTab === 'overview'" :course="course" />
      <QnaContent v-else-if="activeSidebarTab === 'qna'" :course="course" />
      <NotesContent v-else-if="activeSidebarTab === 'notes'" :course="course" />
      <AnnouncementContent v-else-if="activeSidebarTab === 'announcement'" :course="course" />
      <ReviewsContent v-else-if="activeSidebarTab === 'reviews'" :course="course" />
      <LearningToolsContent v-else-if="activeSidebarTab === 'tools'" :course="course" />
      <p v-else class="content-placeholder">{{ sidebarTabs.find(t => t.key === activeSidebarTab)?.label }} content goes here.</p>
    </div>
    </div>

    <!-- Right: sidebar tabs -->
    <div class="lesson-sidebar-card">
      <button
        v-for="tab in sidebarTabs"
        :key="tab.key"
        class="sidebar-tab-btn"
        :class="{ active: activeSidebarTab === tab.key }"
        @click="activeSidebarTab = tab.key"
      >
        <span class="tab-icon">
          <svg v-if="tab.key === 'lesson'" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="18" height="18"><path d="M4 19.5A2.5 2.5 0 0 1 6.5 17H20"/><path d="M6.5 2H20v20H6.5A2.5 2.5 0 0 1 4 19.5v-15A2.5 2.5 0 0 1 6.5 2z"/></svg>
          <svg v-else-if="tab.key === 'overview'" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="18" height="18"><rect x="3" y="3" width="18" height="18" rx="2"/><line x1="8" y1="8" x2="16" y2="8"/><line x1="8" y1="12" x2="16" y2="12"/><line x1="8" y1="16" x2="12" y2="16"/></svg>
          <svg v-else-if="tab.key === 'qna'" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="18" height="18"><path d="M21 15a2 2 0 0 1-2 2H7l-4 4V5a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2z"/><line x1="9" y1="10" x2="15" y2="10"/></svg>
          <svg v-else-if="tab.key === 'notes'" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="18" height="18"><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><polyline points="14 2 14 8 20 8"/><line x1="8" y1="13" x2="16" y2="13"/><line x1="8" y1="17" x2="16" y2="17"/></svg>
          <svg v-else-if="tab.key === 'announcement'" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="18" height="18"><path d="M3 11l18-5v12L3 14v-3z"/><path d="M11 16v3a2 2 0 0 0 2 2h0a2 2 0 0 0 2-2v-4"/></svg>
          <svg v-else-if="tab.key === 'reviews'" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="18" height="18"><polygon points="12 2 15.09 8.26 22 9.27 17 14.14 18.18 21.02 12 17.77 5.82 21.02 7 14.14 2 9.27 8.91 8.26 12 2"/></svg>
          <svg v-else viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="18" height="18"><circle cx="12" cy="12" r="3"/><path d="M19.4 15a1.65 1.65 0 0 0 .33 1.82l.06.06a2 2 0 1 1-2.83 2.83l-.06-.06a1.65 1.65 0 0 0-1.82-.33 1.65 1.65 0 0 0-1 1.51V21a2 2 0 0 1-4 0v-.09A1.65 1.65 0 0 0 9 19.4a1.65 1.65 0 0 0-1.82.33l-.06.06a2 2 0 1 1-2.83-2.83l.06-.06a1.65 1.65 0 0 0 .33-1.82 1.65 1.65 0 0 0-1.51-1H3a2 2 0 0 1 0-4h.09A1.65 1.65 0 0 0 4.6 9a1.65 1.65 0 0 0-.33-1.82l-.06-.06a2 2 0 1 1 2.83-2.83l.06.06a1.65 1.65 0 0 0 1.82.33H9a1.65 1.65 0 0 0 1-1.51V3a2 2 0 0 1 4 0v.09a1.65 1.65 0 0 0 1 1.51 1.65 1.65 0 0 0 1.82-.33l.06-.06a2 2 0 1 1 2.83 2.83l-.06.06a1.65 1.65 0 0 0-.33 1.82V9a1.65 1.65 0 0 0 1.51 1H21a2 2 0 0 1 0 4h-.09a1.65 1.65 0 0 0-1.51 1z"/></svg>
        </span>
        {{ tab.label }}
      </button>
    </div>
  </div>

  <div v-else class="not-found">
    <p>Course not found.</p>
    <NuxtLink to="/my-learning">Back to My Learning</NuxtLink>
  </div>
</template>

<style scoped>
.lesson-page {
  display: grid;
  grid-template-columns: 1fr 260px;
  gap: 20px;
  width: 100%;
  box-sizing: border-box;
}

.lesson-main {
  display: flex;
  flex-direction: column;
  gap: 16px;
}

/* ---- Video ---- */
.video-wrap {
  position: relative;
  background: #0f172a;
  border-radius: 18px;
  overflow: hidden;
  aspect-ratio: 16 / 8;
}

.video-poster {
  width: 100%;
  height: 100%;
  object-fit: cover;
  opacity: 0.6;
}

.play-btn {
  position: absolute;
  top: 50%;
  left: 50%;
  transform: translate(-50%, -50%);
  width: 64px;
  height: 64px;
  border-radius: 50%;
  background: rgba(255, 255, 255, 0.95);
  border: none;
  display: flex;
  align-items: center;
  justify-content: center;
  color: #2563eb;
  cursor: pointer;
}

.video-controls {
  position: absolute;
  left: 0;
  right: 0;
  bottom: 0;
  padding: 10px 16px 14px;
  background: linear-gradient(to top, rgba(0, 0, 0, 0.75), rgba(0, 0, 0, 0));
}

.video-progress {
  height: 4px;
  background: rgba(255, 255, 255, 0.3);
  border-radius: 4px;
  overflow: hidden;
  margin-bottom: 10px;
  cursor: pointer;
}

.video-progress-fill {
  height: 100%;
  background: #2563eb;
}

.video-controls-row {
  display: flex;
  align-items: center;
  justify-content: space-between;
}

.video-controls-left,
.video-controls-right {
  display: flex;
  align-items: center;
  gap: 12px;
}

.video-icon-btn {
  background: none;
  border: none;
  color: #ffffff;
  display: flex;
  align-items: center;
  cursor: pointer;
  padding: 2px;
}

.video-time {
  color: #ffffff;
  font-size: 12px;
  font-weight: 600;
}

/* ---- Content area (placeholder) ---- */
.content-area {
  background: #ffffff;
  border: 1px solid #f1f5f9;
  border-radius: 18px;
  padding: 24px;
  min-height: 320px;
}

.content-placeholder {
  color: #94a3b8;
  font-size: 13px;
  margin: 0;
}

/* ---- Sidebar ---- */
.lesson-sidebar-card {
  background: #ffffff;
  border-radius: 18px;
  padding: 10px;
  display: flex;
  flex-direction: column;
  gap: 4px;
  height: fit-content;
  align-self: start;
  position: sticky;
  /* Keep the card visible below the sticky site navbar while the lesson content scrolls. */
  top: 80px;
}

.sidebar-tab-btn {
  display: flex;
  align-items: center;
  gap: 12px;
  background: none;
  border: none;
  color: #334155;
  font-size: 14px;
  font-weight: 700;
  padding: 14px 16px;
  border-radius: 12px;
  cursor: pointer;
  text-align: left;
  transition: background 0.15s;
}

.sidebar-tab-btn:hover {
  background: #f8fafc;
}

.sidebar-tab-btn.active {
  background: #eef2ff;
  color: #2563eb;
}

.tab-icon {
  display: flex;
  align-items: center;
  flex-shrink: 0;
}

.sidebar-tab-btn i {
  font-size: 16px;
}

/* ---- Not found ---- */
.not-found {
  padding: 40px;
  text-align: center;
  color: #64748b;
}

/* ---- Responsive ---- */
@media (max-width: 900px) {
  .lesson-page { grid-template-columns: 1fr; }
  .lesson-sidebar-card {
    position: static;
  }
}
</style>
