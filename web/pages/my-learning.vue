<script setup>
import { ref, computed } from 'vue'
import { Vue3Lottie } from 'vue3-lottie'

const config = useRuntimeConfig()
function fullUrl(path) {
  if (!path) return ''
  return path.startsWith('http') ? path : `${config.public.apiBase}${path}`
}

const quickLinks = [
  { animation: '/animations/category.json', label: 'Categories', sub: '12 Categories', scale: 1.6 },
  { animation: '/animations/progress.json', label: 'Progress', sub: 'Track your learning', scale: 1 },
  { animation: '/animations/person.json', label: 'Instructor', sub: 'Top Instructors', scale: 1 },
]


const user = ref({
  name: 'Learner',
  xpGained: 120,
  weeklyGoal: 75,
})

/* ---- Tabs ---- */
const activeTab = ref('all')
const searchQuery = ref('')

const { allCourses, toggleSave } = useCourses()

const filteredCourses = computed(() => {
  let list = allCourses.value
  if (activeTab.value === 'saved') list = list.filter(c => c.saved)
  if (searchQuery.value.trim()) {
    const q = searchQuery.value.toLowerCase()
    list = list.filter(c => c.title.toLowerCase().includes(q) || c.category.toLowerCase().includes(q))
  }
  return list
})


</script>

<template>
  <div class="learning-page">

    <!-- Hero -->
    <div class="hero-card">
      <img class="hero-illustration" src="/images/banner_learning.png" alt="" />
    
      <div class="hero-left">
        <p class="hero-greeting">Keep going, {{ user.name }}! <span class="rocket">🚀</span></p>
        <h1>You're doing great!</h1>
        <p class="hero-goal"><strong>{{ user.weeklyGoal }}%</strong> of your weekly goal</p>
        <div class="hero-progress">
          <div class="hero-progress-fill" :style="{ width: user.weeklyGoal + '%' }"></div>
        </div>
      </div>
      
    </div>

    <!-- Tabs -->
    <div class="tab-row">
      <button class="tab-btn" :class="{ active: activeTab === 'all' }" @click="activeTab = 'all'">
        <i class="ti ti-layout-grid" aria-hidden="true"></i>
        All Course
      </button>
      <button class="tab-btn" :class="{ active: activeTab === 'saved' }" @click="activeTab = 'saved'">
        <i class="ti ti-bookmark" aria-hidden="true"></i>
        Course Save
      </button>
    </div>

    <!-- Quick links + search -->
    <div class="quicklink-row">
      <div v-for="q in quickLinks" :key="q.label" class="quicklink-card">
        <div class="quicklink-icon">
          <span class="quicklink-icon-scale" :style="{ transform: `scale(${q.scale})` }">
            <ClientOnly>
              <Vue3Lottie
                :animationLink="q.animation"
                :width="28"
                :height="28"
                :loop="true"
                :autoplay="true"
              />
            </ClientOnly>
          </span>
        </div>
        <div>
          <div class="quicklink-label">{{ q.label }}</div>
          <div class="quicklink-sub">{{ q.sub }}</div>
        </div>
      </div>

      <div class="search-box">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="16" height="16">
          <circle cx="11" cy="11" r="8" /><line x1="21" y1="21" x2="16.65" y2="16.65" />
        </svg>
        <input v-model="searchQuery" type="text" placeholder="Search courses..." />
      </div>
    </div>

    <!-- Course grid -->
    <div class="section-header">
      <h2>{{ filteredCourses.length }} Courses</h2>
      <a href="#" class="view-all">View All</a>
    </div>

    <div class="course-grid">
      <NuxtLink
        v-for="course in filteredCourses"
        :key="course.id"
        :to="`/course/${course.id}/lesson`"
        class="course-card"
      >
        <div class="course-banner" :class="course.accent">
          <span v-if="course.isNew" class="badge-new">NEW</span>
          <button class="save-btn" :class="{ saved: course.saved }" @click.stop.prevent="toggleSave(course)">
            <svg viewBox="0 0 24 24" :fill="course.saved ? 'currentColor' : 'none'" stroke="currentColor" stroke-width="2" width="14" height="14">
              <path d="M19 21l-7-5-7 5V5a2 2 0 0 1 2-2h10a2 2 0 0 1 2 2z" />
            </svg>
          </button>
          <img v-if="course.banner" :src="course.banner" :alt="course.title" class="banner-img" />
          <span class="lessons-tag">
            <svg viewBox="0 0 24 24" fill="currentColor" width="10" height="10"><path d="M8 5v14l11-7z" /></svg>
            {{ course.lessons }} Lessons
          </span>
        </div>

        <div class="course-body">
          <span class="category-pill">{{ course.category }}</span>
          <h3 class="course-title">{{ course.title }}</h3>
          <p class="course-desc">{{ course.description }}</p>

          <div class="instructor-row">
            <img :src="course.instructor.avatar" :alt="course.instructor.name" class="instructor-avatar" />
            <span class="instructor-name">{{ course.instructor.name }}</span>
            <span class="dot">·</span>
            <span class="instructor-level">Level {{ course.instructor.level }}</span>
            <span class="rating">
              <svg viewBox="0 0 24 24" fill="#f59e0b" width="11" height="11"><path d="M12 2l3.09 6.26L22 9.27l-5 4.87L18.18 21 12 17.77 5.82 21 7 14.14l-5-4.87 6.91-1.01z"/></svg>
              {{ course.rating }} ({{ course.reviews }})
            </span>
          </div>

          

          <div class="price-row">
            <div class="price-group">
              <span class="price">${{ course.price }}</span>
              <span class="old-price">${{ course.oldPrice }}</span>
              <span class="discount-pill">{{ course.discount }}</span>
            </div>
           <NuxtLink :to="`/course/${course.id}/lesson`" class="go-btn" aria-label="Open course">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="14" height="14">
              <line x1="5" y1="12" x2="19" y2="12" /><polyline points="12 5 19 12 12 19" />
            </svg>
          </NuxtLink>
          </div>
          <div v-if="course.promoNote" class="promo-note">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="12" height="12">
              <circle cx="12" cy="12" r="10" /><polyline points="12 6 12 12 16 14" />
            </svg>
            {{ course.promoNote }}
          </div>
        </div>
      </NuxtLink>
    </div>

  </div>
</template>

<style scoped>
.learning-page {
  width: 100%;
  box-sizing: border-box;
  display: flex;
  flex-direction: column;
  gap: 20px;
}

/* ---- Hero ---- */
.hero-card {
  position: relative;
  display: flex;
  align-items: center;
  background: #dbeafe;
  border-radius: 22px;
  padding: 0;
  overflow: hidden;
  min-height: 290px;
}

.hero-greeting {
  font-size: 15px;
  font-weight: 700;
  color: #0e0f10; 
  margin: 0 0 8px 0;
}

.hero-card h1 {
  font-size: 28px;
  font-weight: 800;
  color: #0f172a;
  margin: 0 0 14px 0;
}

.hero-goal {
  font-size: 13.5px;
  color: #334155;
  margin: 0 0 10px 0;
}

.hero-progress {
  width: 100%;
  max-width: 240px;
  height: 8px;
  background: rgba(255, 255, 255, 0.6);
  border-radius: 6px;
  overflow: hidden;
}

.hero-progress-fill {
  height: 100%;
  background: #1a4cd4;
  border-radius: 6px;
}

.hero-left {
  position: relative;
  z-index: 2;
  max-width: 420px;
  padding: 32px 24px 32px 40px;
}

.hero-illustration {
  position: absolute;
  inset: 0;
  width: 100%;
  height: 100%;
  object-fit: cover;
  object-position: center bottom;
  z-index: 0;
}

/* ---- Tabs ---- */
.tab-row {
  display: flex;
  gap: 8px;
  background: #ffffff;
  border: 1px solid #f1f5f9;
  border-radius: 16px;
  padding: 6px;
  width: fit-content;
}

.tab-btn {
  display: inline-flex;
  align-items: center;
  gap: 8px;
  background: transparent;
  border: none;
  color: #475569;
  font-size: 13.5px;
  font-weight: 700;
  padding: 10px 20px;
  border-radius: 12px;
  cursor: pointer;
}

.tab-btn.active {
  background: #2367ee;
  color: #ffffff;
}

/* ---- Quick links / search ---- */
.quicklink-row {
  display: flex;
  align-items: center;
  gap: 14px;
  flex-wrap: wrap;
  background: #ffffff;
  border: 1px solid #f1f5f9;
  border-radius: 18px;
  padding: 14px;
  box-shadow: 0 2px 8px rgba(15, 23, 42, 0.05);
}
.quicklink-card {
  display: flex;
  align-items: center;
  gap: 10px;
  background: #ffffff;
  border: 1px solid #f1f5f9;
  border-radius: 14px;
  padding: 12px 16px;
  min-width: 170px;

}

.quicklink-icon {
  width: 40px;
  height: 40px;
  display: flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
}


.quicklink-icon-scale {
  display: inline-flex;
  align-items: center;
  justify-content: center;
}

.quicklink-label {
  font-size: 13px;
  font-weight: 700;
  color: #0f172a;
}

.quicklink-sub {
  font-size: 11.5px;
  color: #94a3b8;
}

.search-box {
  flex: 1;
  max-width: 400px;
  min-width: 180px;
  margin-left: auto;
  display: flex;
  align-items: center;
  gap: 10px;
  background: #ffffff;
  border: 1px solid #f1f5f9;
  border-radius: 14px;
  padding: 12px 18px;
  box-shadow: 0 2px 8px rgba(15, 23, 42, 0.05);
}

.search-box svg { color: #94a3b8; flex-shrink: 0; }

.search-box input {
  border: none;
  outline: none;
  background: transparent;
  font-size: 13.5px;
  width: 100%;
  color: #0f172a;
}

/* ---- Section header ---- */
.section-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
}

.section-header h2 {
  font-size: 17px;
  font-weight: 800;
  color: #0f172a;
  margin: 0;
}

.view-all {
  font-size: 12.5px;
  font-weight: 700;
  color: #2563eb;
  text-decoration: none;
}

/* ---- Course grid ---- */
.course-grid {
  display: grid;
  grid-template-columns: repeat(4, 1fr);
  gap: 20px;
}

.course-card {
  display: block;            
  text-decoration: none;      
  color: inherit;              
  background: #ffffff;
  border: 1px solid #f1f5f9;
  border-radius: 18px;
  overflow: hidden;
}

.course-banner {
  position: relative;
  height: 180px;
  display: flex;
  align-items: flex-end;
  padding: 12px;
}

.course-banner.c-purple { 
    background: linear-gradient(135deg, #4c1d95, #7c3aed); 
}
.course-banner.c-blue { 
    background: linear-gradient(135deg, #0f172a, #1d4ed8); 
}
.course-banner.c-coral {
     background: linear-gradient(135deg, #c2410c, #f97316);
}

.banner-img {
  position: absolute;
  inset: 0;
  width: 100%;
  height: 100%;
  object-fit: cover;
}

.badge-new {
  position: absolute;
  top: 12px;
  left: 12px;
  background: rgba(255, 255, 255, 0.95);
  color: #0f172a;
  font-size: 10.5px;
  font-weight: 800;
  padding: 4px 10px;
  border-radius: 999px;
  z-index: 1;
}

.save-btn {
  position: absolute;
  top: 12px;
  right: 12px;
  width: 28px;
  height: 28px;
  border-radius: 9px;
  background: rgba(255, 255, 255, 0.95);
  border: none;
  color: #0f172a;
  display: flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
  z-index: 1;
}

.save-btn.saved { 
    color: #2563eb; 
}

.lessons-tag {
  position: relative;
  z-index: 1;
  display: inline-flex;
  align-items: center;
  gap: 6px;
  color: #ffffff;
  font-size: 12.5px;
  font-weight: 700;
}

.course-body {
  padding: 16px 18px 18px;
}

.category-pill {
  display: inline-block;
  background: #dbeafe;
  color: #2563eb;
  font-size: 11px;
  font-weight: 700;
  padding: 4px 10px;
  border-radius: 999px;
  margin-bottom: 8px;
}

.course-title {
  font-size: 16px;
  font-weight: 800;
  color: #0f172a;
  margin: 0 0 6px 0;
}

.course-desc {
  font-size: 12.5px;
  color: #64748b;
  margin: 0 0 14px 0;
  line-height: 1.5;
}

.instructor-row {
  display: flex;
  align-items: center;
  gap: 6px;
  margin-bottom: 12px;
  font-size: 12px;
  color: #475569;
}

.instructor-avatar {
  width: 20px;
  height: 20px;
  border-radius: 50%;
  object-fit: cover;
}

.instructor-name {
  font-weight: 700;
  color: #0f172a;
}

.dot { color: #cbd5e1; }

.rating {
  margin-left: auto;
  display: flex;
  align-items: center;
  gap: 4px;
  font-weight: 700;
  color: #0f172a;
}

.price-row {
  display: flex;
  align-items: center;
  justify-content: space-between;
}

.price-group {
  display: flex;
  align-items: center;
  gap: 8px;
}

.price {
  font-size: 17px;
  font-weight: 800;
  color: #0f172a;
}

.old-price {
  font-size: 12.5px;
  color: #94a3b8;
  text-decoration: line-through;
}

.discount-pill {
  background: #dbeafe;
  color: #2563eb;
  font-size: 10.5px;
  font-weight: 800;
  padding: 3px 9px;
  border-radius: 999px;
}

.go-btn {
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
.promo-note {
  display: flex;
  align-items: center;
  gap: 6px;
  margin-top: 12px;
  padding: 8px 12px;
  background: #d2e1e4;
  color: #121212;
  font-size: 11.5px;
  font-weight: 600;
  border-radius: 8px;
}

/* ---- Responsive ---- */
@media (max-width: 1024px) {
  .hero-card { min-height: 260px; }
  .hero-left { padding: 24px 20px; max-width: 100%; }

  .quicklink-row { flex-wrap: wrap; }
  .course-grid { grid-template-columns: repeat(2, 1fr); }
}

@media (max-width: 640px) {
  .course-grid { grid-template-columns: 1fr; }
}
</style>