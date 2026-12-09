<script setup>
const props = defineProps({
  course: { type: Object, required: true }
})

/* Mock announcements data — later replace with real API per course */
const announcements = [
  {
    id: 1,
    title: 'Welcome to the course!',
    body: 'សូមស្វាគមន៍មកកាន់ course នេះ! សូមពិនិត្យមើល Overview tab ដើម្បីដឹងពី requirement និង curriculum ទាំងមូល មុននឹងចាប់ផ្តើមរៀន។',
    author: 'Instructor',
    date: '3 days ago',
  },
  {
    id: 2,
    title: 'New lesson added to Section 4',
    body: 'ខ្ញុំបានបន្ថែម lesson ថ្មីមួយក្នុង "Advanced techniques" ស្តីអំពី design tokens។ សូមពិនិត្យ Lesson tab ដើម្បីមើល content ថ្មី។',
    author: 'Instructor',
    date: '1 day ago',
  },
  {
    id: 3,
    title: 'Live Q&A session this weekend',
    body: 'ខ្ញុំនឹងធ្វើ live Q&A session ថ្ងៃសៅរ៍នេះ ម៉ោង 7PM ដើម្បីឆ្លើយសំណួរផ្ទាល់។ Link នឹងផ្ញើនៅក្នុង email របស់អ្នក។',
    author: 'Instructor',
    date: '5 hours ago',
  },
]
</script>

<template>
  <div class="announcement">
    <div class="announcement-header">
      <div class="header-icon">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="18" height="18">
          <path d="M3 11l18-5v12L3 14v-3z" /><path d="M11 16v3a2 2 0 0 0 2 2h0a2 2 0 0 0 2-2v-4" />
        </svg>
      </div>
      <span>All Announcement</span>
    </div>

    <div class="announcement-list">
      <div v-for="(a, i) in announcements" :key="a.id" class="announcement-card" :class="{ 'is-newest': i === 0 }">
        <div class="timeline-dot"></div>
        <div class="card-content">
          <div class="announcement-top">
            <div class="title-row">
              <span class="announcement-title">{{ a.title }}</span>
              <span v-if="i === 0" class="new-badge">NEW</span>
            </div>
            <span class="announcement-date">{{ a.date }}</span>
          </div>
          <p class="announcement-body">{{ a.body }}</p>
          <div class="announcement-footer">
            <span class="author-avatar">I</span>
            <span class="announcement-author">{{ a.author }}</span>
          </div>
        </div>
      </div>

      <p v-if="announcements.length === 0" class="empty-state">
        No announcements yet.
      </p>
    </div>
  </div>
</template>

<style scoped>
.announcement {
  display: flex;
  flex-direction: column;
  gap: 18px;
}

.announcement-header {
  display: flex;
  align-items: center;
  gap: 10px;
  background: linear-gradient(135deg, #f59e0b, #ea580c);
  color: #ffffff;
  font-weight: 700;
  font-size: 14px;
  padding: 14px 18px;
  border-radius: 12px;
}

.header-icon {
  display: flex;
  align-items: center;
  justify-content: center;
  width: 28px;
  height: 28px;
  background: rgba(255, 255, 255, 0.2);
  border-radius: 8px;
}

/* ---- Timeline list ---- */
.announcement-list {
  display: flex;
  flex-direction: column;
  position: relative;
}

.announcement-card {
  display: flex;
  gap: 14px;
  position: relative;
  padding-bottom: 20px;
}

.announcement-card:not(:last-child)::before {
  content: '';
  position: absolute;
  left: 5px;
  top: 14px;
  bottom: 0;
  width: 2px;
  background: #e2e8f0;
}

.timeline-dot {
  width: 12px;
  height: 12px;
  border-radius: 50%;
  background: #cbd5e1;
  margin-top: 6px;
  flex-shrink: 0;
  z-index: 1;
}

.announcement-card.is-newest .timeline-dot {
  background: #f59e0b;
  box-shadow: 0 0 0 4px #fef3c7;
}

.card-content {
  flex: 1;
  background: #f8fafc;
  border-radius: 12px;
  padding: 14px 16px;
  display: flex;
  flex-direction: column;
  gap: 8px;
}

.announcement-card.is-newest .card-content {
  background: #fffbeb;
  border: 1px solid #fde68a;
}

.announcement-top {
  display: flex;
  align-items: flex-start;
  justify-content: space-between;
  gap: 10px;
}

.title-row {
  display: flex;
  align-items: center;
  gap: 8px;
}

.announcement-title {
  font-size: 14px;
  font-weight: 700;
  color: #0f172a;
}

.new-badge {
  background: #f59e0b;
  color: #ffffff;
  font-size: 9.5px;
  font-weight: 800;
  padding: 2px 7px;
  border-radius: 20px;
  letter-spacing: 0.4px;
}

.announcement-date {
  font-size: 11.5px;
  color: #94a3b8;
  white-space: nowrap;
  flex-shrink: 0;
}

.announcement-body {
  font-size: 13px;
  color: #334155;
  line-height: 1.6;
  margin: 0;
}

.announcement-footer {
  display: flex;
  align-items: center;
  gap: 8px;
  margin-top: 2px;
}

.author-avatar {
  width: 22px;
  height: 22px;
  border-radius: 50%;
  background: #2563eb;
  color: #ffffff;
  font-size: 11px;
  font-weight: 700;
  display: flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
}

.announcement-author {
  font-size: 12px;
  color: #475569;
  font-weight: 600;
}

.empty-state {
  text-align: center;
  color: #94a3b8;
  font-size: 13px;
  padding: 20px 0;
}
</style>