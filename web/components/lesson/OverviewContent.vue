<script setup>
const props = defineProps({
  course: { type: Object, required: true }
})
</script>

<template>
  <div class="overview">
    <div class="overview-header">
      <div class="header-icon">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="20" height="20">
          <path d="M12 2l3.09 6.26L22 9.27l-5 4.87L18.18 21 12 17.77 5.82 21 7 14.14 2 9.27l6.91-1.01L12 2z" />
        </svg>
      </div>
      <span>Reference course</span>
    </div>

    <div class="stat-cards">
      <div class="stat-card gold">
        <span class="stat-value">★ {{ course.rating }}</span>
        <span class="stat-label">Rating</span>
      </div>
      <div class="stat-card blue">
        <span class="stat-value">{{ course.reviews }}</span>
        <span class="stat-label">Students</span>
      </div>
      <div class="stat-card green">
        <span class="stat-value">{{ course.totalHours || '29' }}h</span>
        <span class="stat-label">All Time</span>
      </div>
    </div>

    <div class="meta-row">
      <div class="meta-item">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="15" height="15"><circle cx="12" cy="12" r="10" /><polyline points="12 6 12 12 16 14" /></svg>
        <span>Last Update {{ course.lastUpdate || '22 January 2026' }}</span>
      </div>
      <div class="meta-item">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="15" height="15"><circle cx="12" cy="12" r="10" /><line x1="2" y1="12" x2="22" y2="12" /><path d="M12 2a15.3 15.3 0 0 1 0 20 15.3 15.3 0 0 1 0-20z" /></svg>
        <span>{{ course.languages || 'English, Khmer...' }}</span>
      </div>
    </div>

    <div class="section-title">
      <span class="title-bar"></span>
      By the numbers
    </div>
    <div class="numbers-grid">
      <div class="number-card">
        <span class="number-label">Skill level</span>
        <span class="number-value">{{ course.skillLevel || 'All Levels' }}</span>
      </div>
      <div class="number-card">
        <span class="number-label">Lectures</span>
        <span class="number-value">{{ course.lectures || course.lessons }}</span>
      </div>
      <div class="number-card">
        <span class="number-label">Students</span>
        <span class="number-value">{{ course.studentsCount || '124335' }}</span>
      </div>
      <div class="number-card">
        <span class="number-label">Videos</span>
        <span class="number-value">{{ course.videosTotal || '28 total hours' }}</span>
      </div>
      <div class="number-card">
        <span class="number-label">Languages</span>
        <span class="number-value">{{ course.languageMain || 'English' }}</span>
      </div>
      <div class="number-card">
        <span class="number-label">Captions</span>
        <span class="number-value">{{ course.captions || 'Yes' }}</span>
      </div>
    </div>

    <div class="section-title">
      <span class="title-bar"></span>
      Certificates
    </div>
    <div class="soft-box">{{ course.certificateDetail || 'Get a certificate of completion once you finish all lessons in this course. Share it on LinkedIn or add it to your resume.' }}</div>
    <div class="cert-badge">
      <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="16" height="16"><circle cx="12" cy="8" r="6" /><path d="M15.5 13.5L17 22l-5-3-5 3 1.5-8.5" /></svg>
      {{ course.certificateName || 'Certificate' }}
    </div>

    <div class="section-title">
      <span class="title-bar"></span>
      Features
    </div>
    <div class="soft-box">{{ course.features || 'Available device' }}</div>

    <div class="section-title">
      <span class="title-bar"></span>
      Description
    </div>
    <div class="soft-box description">{{ course.description }}</div>
  </div>
</template>
<style scoped>
.overview {
  display: flex;
  flex-direction: column;
  gap: 18px;
}

.overview-header {
  display: flex;
  align-items: center;
  gap: 10px;
  background: linear-gradient(135deg, #2563eb, #4f46e5);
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
  background: rgba(255, 255, 255, 0.18);
  border-radius: 8px;
}

/* ---- Stat cards ---- */
.stat-cards {
  display: grid;
  grid-template-columns: repeat(3, 1fr);
  gap: 10px;
}

.stat-card {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 4px;
  padding: 14px 8px;
  border-radius: 12px;
  background: #f8fafc;
}

.stat-value {
  font-size: 17px;
  font-weight: 800;
}

.stat-label {
  font-size: 11px;
  color: #94a3b8;
  font-weight: 600;
}

.stat-card.gold .stat-value { color: #b45309; }
.stat-card.blue .stat-value { color: #2563eb; }
.stat-card.green .stat-value { color: #16a34a; }

/* ---- Meta row ---- */
.meta-row {
  display: flex;
  flex-direction: column;
  gap: 8px;
}

.meta-item {
  display: flex;
  align-items: center;
  gap: 10px;
  font-size: 13px;
  color: #334155;
  background: #f8fafc;
  padding: 12px 14px;
  border-radius: 10px;
  border-left: 3px solid #2563eb;
}

/* ---- Section title ---- */
.section-title {
  display: flex;
  align-items: center;
  gap: 8px;
  font-weight: 800;
  font-size: 14px;
  color: #0f172a;
  margin-top: 4px;
}

.title-bar {
  width: 4px;
  height: 16px;
  background: #2563eb;
  border-radius: 4px;
}

/* ---- Numbers grid ---- */
.numbers-grid {
  display: grid;
  grid-template-columns: repeat(2, 1fr);
  gap: 10px;
}

.number-card {
  display: flex;
  flex-direction: column;
  gap: 4px;
  background: #f8fafc;
  padding: 12px 14px;
  border-radius: 10px;
}

.number-label {
  font-size: 11px;
  color: #94a3b8;
  font-weight: 700;
  text-transform: uppercase;
  letter-spacing: 0.3px;
}

.number-value {
  font-size: 14px;
  font-weight: 700;
  color: #0f172a;
}

/* ---- Boxes ---- */
.soft-box {
  background: #f8fafc;
  border-radius: 10px;
  padding: 14px;
  font-size: 13px;
  color: #334155;
  line-height: 1.6;
}

.soft-box.description {
  min-height: 60px;
}

.cert-badge {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 8px;
  background: linear-gradient(135deg, #fef3c7, #fde68a);
  color: #92400e;
  font-weight: 800;
  font-size: 13.5px;
  padding: 14px;
  border-radius: 10px;
}
</style>