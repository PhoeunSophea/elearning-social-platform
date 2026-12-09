<script setup>
import { ref } from 'vue'
import { Vue3Lottie } from 'vue3-lottie' 
import { useCourseCatalog } from '~/composables/useCourseCatalog'

const searchQuery = ref('')
const selectedCategory = ref('All')

const categories = ['All', 'Web Development', 'UI/UX Design', 'Mobile App', 'Backend', 'Database']

const instructors = ref([
  { id: 1, name: 'Toch Klin', role: 'Full-Stack Web', coursesCount: 11, rating: '4.9', avatar: 'images/klin_teacher.png' },
  { id: 2, name: 'Mr Chea', role: 'Lead UX Designer', coursesCount: 12, rating: '4.8', avatar: 'images/chea_teacher.png' },
  { id: 3, name: 'Sang Visal', role: 'Node.js Microservices', coursesCount: 10, rating: '4.8', avatar: 'images/sal_teacher.png' },
  { id: 4, name: 'Kong Dymond', role: 'Backend Engineering', coursesCount: 9, rating: '4.6', avatar: 'images/dymond_teacher.png' },
])

const { getFeaturedCourses, getBottomCourses } = useCourseCatalog()
const featuredCourses = ref(getFeaturedCourses())
const bottomCourses = ref(getBottomCourses())

</script>

<template>
  <div class="courses-page-web">

    <!--  Top Category & Search Navigation Bar -->
    <div class="top-filter-bar">
      <div class="category-pills">
        <button
          v-for="cat in categories"
          :key="cat"
          :class="['pill-btn', { active: selectedCategory === cat }]"
          @click="selectedCategory = cat"
        >
          {{ cat }}
        </button>
      </div>

      <div class="search-box-web">
        <span class="search-icon">🔍</span>
        <input
          v-model="searchQuery"
          type="text"
          placeholder="Search courses..."
        />
      </div>
    </div>

    <!-- 2. Upgrade Banner Section -->
    <div class="upgrade-banner">
      <div class="banner-content">
        <span class="badge-fire">🔥 FEATURED</span>
        <h2>Upgrade your skills with top courses</h2>
        <p>Explore expert-led courses and take your career to the next level.</p>
        <button class="explore-btn">Explore Now →</button>
      </div>
      <div class="banner-illustration">
        <div class="illus-box">
            <ClientOnly>
            <Vue3Lottie
                animationLink="/animations/study.json"
                :width="200"
                :height="140"
                :loop="true"
                :autoplay="true"
            />
            </ClientOnly>
        </div>
        </div>
    </div>

    <!-- TOP Featured Courses Section -->
    <div class="section-container">
      <div class="section-header">
        <h3>Featured Courses</h3>
        <a href="#" class="view-all-link">View All</a>
      </div>

      <div class="courses-web-grid">
        <NuxtLink
          v-for="course in featuredCourses"
          :key="course.id"
          :to="`/course/${course.id}`"
          class="course-card-web"
        >
          <div class="card-thumb-wrapper">
            <img :src="course.image" :alt="course.title" class="course-thumb" />
            <div class="thumb-overlay-gradient"></div>
            <span v-if="course.badge" class="badge-tag" :class="course.badgeType">{{ course.badge }}</span>
            
            <h4 class="course-title-overlay">{{ course.title }}</h4>
          </div>

          <div class="card-body-web">
            <div class="instructor-mini">
              <img :src="course.instructorAvatar" class="avatar-sm" />
              <span class="ins-name-sm">{{ course.instructor }}</span>
            </div>

            <p class="course-desc-web">{{ course.description }}</p>

            <div class="tags-row">
              <span v-for="tag in course.tags" :key="tag" class="tag-pill">{{ tag }}</span>
            </div>

            <div class="course-meta-web">
              <span class="rating">⭐ {{ course.rating }} ({{ course.reviewsCount }})</span>
              <span class="lessons-count">📚 {{ course.lessons }} Lessons</span>
            </div>

            <div class="card-footer-web">
              <div class="price-box">
                <span class="price-current">${{ course.price }}</span>
                <span v-if="course.oldPrice" class="price-old">${{ course.oldPrice }}</span>
              </div>
              <button class="enroll-btn-web">Enroll Now</button>
            </div>
          </div>
        </NuxtLink>
      </div>
    </div>

    <!-- 4. Featured Instructors Section -->
    <div class="section-container">
      <div class="section-header">
        <h3>Featured Instructors</h3>
        <a href="#" class="view-all-link">View All</a>
      </div>

      <div class="instructors-web-grid">
      
        <div v-for="ins in instructors" :key="ins.id" class="instructor-card-web">
            <div class="ins-top">
                <img :src="ins.avatar" :alt="ins.name" class="ins-avatar-lg" />
                <button class="follow-btn-web">Follow</button>
            </div>

            <h4>{{ ins.name }}</h4>
            <p class="ins-role">{{ ins.role }}</p>

            <div class="ins-stats-row">
                <div class="stat-box">
                <span class="stat-num">{{ ins.coursesCount }}</span>
                <span class="stat-label">Courses</span>
                </div>
                <div class="stat-divider"></div>
                <div class="stat-box">
                <span class="stat-num">⭐ {{ ins.rating }}</span>
                <span class="stat-label">Rating</span>
                </div>
            </div>

            <button class="view-profile-btn">View Profile</button>
            </div>
      </div>
    </div>

    <!-- 5. BOTTOM Popular & Discounted Courses Section -->
    <div class="section-container">
      <div class="section-header">
        <h3>Popular & Discounted Courses</h3>
        <a href="#" class="view-all-link">View All</a>
      </div>

      <div class="courses-web-grid">
        <NuxtLink
          v-for="course in bottomCourses"
          :key="course.id"
          :to="`/course/${course.id}`"
          class="course-card-web"
        >
          <div class="card-thumb-wrapper">
            <img :src="course.image" :alt="course.title" class="course-thumb" />
            <div class="thumb-overlay-gradient"></div>
            <span v-if="course.badge" class="badge-tag" :class="course.badgeType">{{ course.badge }}</span>
          
            <h4 class="course-title-overlay">{{ course.title }}</h4>
          </div>

          <div class="card-body-web">
            <div class="instructor-mini">
              <img :src="course.instructorAvatar" class="avatar-sm" />
              <span class="ins-name-sm">{{ course.instructor }}</span>
            </div>

            <p class="course-desc-web">{{ course.description }}</p>

            <div class="tags-row">
              <span v-for="tag in course.tags" :key="tag" class="tag-pill">{{ tag }}</span>
            </div>

            <div class="course-meta-web">
              <span class="rating">⭐ {{ course.rating }} ({{ course.reviewsCount }})</span>
              <span class="lessons-count">📚 {{ course.lessons }} Lessons</span>
            </div>

            <div class="card-footer-web">
              <div class="price-box">
                <span class="price-current">${{ course.price }}</span>
                <span v-if="course.oldPrice" class="price-old">${{ course.oldPrice }}</span>
              </div>
              <button class="enroll-btn-web">Enroll Now</button>
            </div>
          </div>
        </NuxtLink>
      </div>
    </div>

  </div>
</template>

<style scoped>
.courses-page-web {
  width: 100%;
  font-family: 'Inter', system-ui, -apple-system, sans-serif;
  color: #1e293b;
  box-sizing: border-box;
}

/* Top Filter Bar */
.top-filter-bar {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 16px;
  gap: 16px;
}
.category-pills {
  display: flex;
  gap: 10px;
  overflow-x: auto;
}
.pill-btn {
  padding: 8px 18px;
  border-radius: 24px;
  border: 1px solid #e2e8f0;
  background: #ffffff;
  color: #64748b;
  font-weight: 600;
  font-size: 13px;
  cursor: pointer;
  transition: all 0.2s;
  white-space: nowrap;
}
.pill-btn.active, .pill-btn:hover {
  background: #0066ff;
  color: #fff;
  border-color: #0066ff;
}
.search-box-web {
  position: relative;
  min-width: 280px;
}
.search-box-web input {
  width: 100%;
  padding: 10px 16px 10px 40px;
  border-radius: 20px;
  border: 1px solid #e2e8f0;
  background: #ffffff;
  outline: none;
  font-size: 13px;
}
.search-icon {
  position: absolute;
  left: 14px;
  top: 9px;
  font-size: 13px;
}

/* Upgrade Banner */
.upgrade-banner {
  background: linear-gradient(135deg, #2563eb 0%, #1d4ed8 100%);
  border-radius: 20px;
  padding: 50px 28px;
  color: #fff;
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 20px;
  box-shadow: 0 10px 25px rgba(37, 99, 235, 0.15);
}
.badge-fire {
  background: rgba(255, 255, 255, 0.2);
  padding: 4px 12px;
  border-radius: 20px;
  font-size: 11px;
  font-weight: 700;
  letter-spacing: 0.5px;
}
.banner-content h2 {
  font-size: 26px;
  font-weight: 800;
  margin: 10px 0 6px 0;
}
.banner-content p {
  opacity: 0.9;
  font-size: 14px;
  margin-bottom: 20px;
}
.explore-btn {
  background: #fff;
  color: #1d4ed8;
  border: none;
  padding: 10px 22px;
  border-radius: 12px;
  font-weight: 700;
  cursor: pointer;
  transition: transform 0.2s;
}
.explore-btn:hover {
  transform: translateY(-2px);
}
.banner-illustration .illus-box {
  padding: 18px;
  display: flex;
  align-items: center;
  justify-content: center;
}

/* Section Headers */
.section-container {
  margin-bottom: 24px;
}
.section-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 16px;
}
.section-header h3 {
  font-size: 20px;
  font-weight: 800;
  color: #0f172a;
  margin: 0;
}
.view-all-link {
  color: #0066ff;
  font-size: 13px;
  font-weight: 700;
  text-decoration: none;
}

/* ===== Instructor Cards ===== */
.instructors-web-grid {
  display: grid;
  grid-template-columns: repeat(4, 1fr);
  gap: 14px;
}

.instructor-card-web {
  background: #fff;
  border: 1px solid #f1f5f9;
  border-radius: 20px;
  padding: 20px;
  box-shadow: 0 4px 12px rgba(0,0,0,0.02);
  display: flex;
  flex-direction: column;
}

.ins-top {
  display: flex;
  justify-content: space-between;
  align-items: flex-start;
  margin-bottom: 10px;
}

.ins-avatar-lg {
  width: 56px;
  height: 56px;
  border-radius: 50%;
  object-fit: cover;
  border: 2px solid #eff6ff;
}

.follow-btn-web {
  background: #eff6ff;
  color: #0066ff;
  border: 1px solid #dbeafe;
  padding: 6px 14px;
  border-radius: 16px;
  font-size: 12px;
  font-weight: 700;
  cursor: pointer;
  transition: all 0.2s;
}
.follow-btn-web:hover {
  background: #0066ff;
  color: #fff;
}

.instructor-card-web h4 {
  font-size: 15px;
  font-weight: 700;
  margin: 0 0 2px 0;
  color: #1e293b;
  text-align: left;
}

.ins-role {
  font-size: 12px;
  color: #64748b;
  margin-bottom: 14px;
  text-align: left;
}

.ins-stats-row {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 20px;
  background: #f8fafc;
  border-radius: 12px;
  padding: 10px 0;
  margin-bottom: 14px;
}

.stat-divider {
  width: 1px;
  height: 24px;
  background: #e2e8f0;
}

.stat-box {
  display: flex;
  flex-direction: column;
  align-items: center;
}

.stat-num {
  font-weight: 700;
  font-size: 13px;
  color: #0f172a;
}

.stat-label {
  font-size: 10px;
  color: #64748b;
}

.view-profile-btn {
  width: 100%;
  background: transparent;
  border: 1px solid #e2e8f0;
  color: #1e293b;
  padding: 9px;
  border-radius: 10px;
  font-size: 12px;
  font-weight: 600;
  cursor: pointer;
  transition: all 0.2s;
}
.view-profile-btn:hover {
  background: #0066ff;
  color: #fff;
  border-color: #0066ff;
}

/* ===== Course Cards ===== */
.courses-web-grid {
  display: grid;
  grid-template-columns: repeat(4, 1fr);
  gap: 14px;
}
.course-card-web {
  background: #fff;
  border-radius: 20px;
  border: 1px solid #f1f5f9;
  overflow: hidden;
  box-shadow: 0 4px 15px rgba(0,0,0,0.03);
  display: flex;
  flex-direction: column;
  transition: transform 0.2s, box-shadow 0.2s;
  text-decoration: none;
  color: inherit;
}
.course-card-web,
.course-card-web * {
  text-decoration: none;
}

.course-card-web:hover {
  transform: translateY(-4px);
  box-shadow: 0 10px 25px rgba(0,0,0,0.06);
}
.card-thumb-wrapper {
  position: relative;
  height: 240px;
}
.course-thumb {
  width: 100%;
  height: 100%;
  object-fit: cover;
  object-position: top center;
}

.thumb-overlay-gradient {
  position: absolute;
  inset: 0;
  background: linear-gradient(180deg, rgba(0,0,0,0.1) 0%, rgba(0,0,0,0.65) 100%);
}

.course-title-overlay {
  position: absolute;
  bottom: 10px;
  left: 12px;
  right: 12px;
  color: #ffffff;
  font-size: 15px;
  font-weight: 800;
  margin: 0;
  line-height: 1.2;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
  z-index: 2;
}

.badge-tag {
  position: absolute;
  top: 12px;
  left: 12px;
  color: #fff;
  font-size: 10px;
  font-weight: 700;
  padding: 4px 10px;
  border-radius: 8px;
  z-index: 3;
}
.badge-warning { background: #f59e0b; }
.badge-primary { background: #2563eb; }
.badge-secondary { background: #6366f1; }

.card-body-web {
  padding: 12px;
  display: flex;
  flex-direction: column;
  flex-grow: 1;
}
.instructor-mini {
  display: flex;
  align-items: center;
  gap: 8px;
  margin-bottom: 8px;
}
.avatar-sm {
  width: 22px;
  height: 22px;
  border-radius: 50%;
}
.ins-name-sm {
  font-size: 12px;
  color: #64748b;
  font-weight: 500;
}
.course-desc-web {
  font-size: 12px;
  color: #64748b;
  margin-bottom: 8px;
  display: -webkit-box;
 
  -webkit-box-orient: vertical;
  overflow: hidden;
  height: 17px;
}
.tags-row {
  display: flex;
  gap: 6px;
  margin-bottom: 8px;
}
.tag-pill {
  background: #f1f5f9;
  color: #475569;
  font-size: 10px;
  font-weight: 600;
  padding: 3px 8px;
  border-radius: 6px;
}
.course-meta-web {
  display: flex;
  justify-content: space-between;
  font-size: 11px;
  color: #64748b;
  margin-bottom: 10px;
}
.card-footer-web {
  margin-top: auto;
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding-top: 12px;
  border-top: 1px solid #f8fafc;
}
.price-current {
  font-size: 16px;
  font-weight: 800;
  color: #0066ff;
}
.price-old {
  font-size: 11px;
  color: #94a3b8;
  text-decoration: line-through;
  margin-left: 6px;
}
.enroll-btn-web {
  background: #0066ff;
  color: #fff;
  border: none;
  padding: 8px 14px;
  border-radius: 10px;
  font-size: 12px;
  font-weight: 600;
  cursor: pointer;
}
.enroll-btn-web:hover {
  background: #1d4ed8;
}

@media (max-width: 1024px) {
  .courses-web-grid, .instructors-web-grid {
    grid-template-columns: repeat(2, 1fr);
  }
}
</style>