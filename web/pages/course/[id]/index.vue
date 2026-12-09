<script setup>
import { ref, computed } from 'vue'
import { useCourseCatalog } from '~/composables/useCourseCatalog'

const route = useRoute()
const { getCourseById } = useCourseCatalog()

const course = computed(() => getCourseById(route.params.id))

// Which curriculum sections are expanded — first one open by default.
const openSections = ref({ 0: true })
function toggleSection(i) {
  openSections.value[i] = !openSections.value[i]
}

// Mock reviews shown under the instructor card.
const miniReviews = [
  { name: 'Sok Dara', rating: 5, time: '1 day ago', feedback: 'Great course, very clear explanation.', avatar: '/images/men3.png' },
  { name: 'Chantha Lim', rating: 4, time: '3 days ago', feedback: 'Learned a lot, well structured content.', avatar: '/images/men5.png' },
  { name: 'Vannak', rating: 5, time: '1 week ago', feedback: 'Would recommend to any beginner.', avatar: '/images/women3.png' },
]
const totalLectures = computed(() =>
  course.value?.curriculum?.reduce((sum, s) => sum + s.lecturesCount, 0) ?? 0
)

const showSharePopup = ref(false)
function toggleSharePopup() {
  showSharePopup.value = !showSharePopup.value
}

const { subscribe, isSubscribed } = useSubscriptions()

const showSubscribePopup = ref(false)
const subscribeStep = ref('plan') // 'plan' | 'payment' | 'qr'
const selectedPayment = ref('khqr') // 'khqr' | 'card'

function openSubscribePopup() {
  showSubscribePopup.value = true
  subscribeStep.value = 'plan'
}
function closeSubscribePopup() {
  showSubscribePopup.value = false
}
function goToPayment() {
  subscribeStep.value = 'payment'
}
function backToPlan() {
  subscribeStep.value = 'plan'
}
function goToQr() {
  subscribeStep.value = 'qr'
}

function confirmPayment() {
  subscribe(course.value.id)
  subscribeStep.value = 'success'
}
function goToMyLearning() {
  showSubscribePopup.value = false
  navigateTo('/my-learning')
}

</script>

<template>
  <div v-if="course" class="course-detail-page">
    <div class="detail-grid">
      <!-- LEFT COLUMN -->
      <div class="detail-main">
        <!-- Header -->
        <div class="course-header-card">
          <div class="header-thumb">
            <img :src="course.image" :alt="course.title" />
          </div>

          <div class="header-info">
            <h1 class="course-title">{{ course.title }}</h1>

            <div class="price-row">
              <span class="price-current">${{ course.price }}</span>
              <span v-if="course.oldPrice" class="price-old">${{ course.oldPrice }}</span>
              <span v-if="course.oldPrice" class="price-discount">
                {{ Math.round((1 - course.price / course.oldPrice) * 100) }}% off
              </span>
            </div>

            <div v-if="course.discountEndsIn" class="discount-timer">
              ⏰ {{ course.discountEndsIn }}
            </div>

            <div class="created-by-row">
              <span class="label">Create BY:</span>
              <span class="value">{{ course.instructor }}</span>
            </div>

            <div class="meta-row">
              <span class="meta-item">🗓 Last update {{ course.lastUpdate }}</span>
              <span class="meta-item">🌐 {{ course.language }}</span>
            </div>

            <div class="meta-row">
              <span class="meta-item">⭐ {{ course.rating }} · {{ course.reviewsCount }} Ratings</span>
              <span class="meta-item">👥 {{ course.studentsCount }} students</span>
            </div>
          </div>
        </div>

        <!-- This course includes -->
        <div class="includes-card">
          <h3 class="card-heading">This course includes:</h3>
          <div class="includes-grid">
            <div class="include-item">
              <span class="include-icon">🎬</span>
              <span>{{ course.includes.hoursVideo }} hours on-demand video</span>
            </div>
            <div class="include-item">
              <span class="include-icon">📄</span>
              <span>{{ course.includes.articlesCount }} articles</span>
            </div>
            <div class="include-item">
              <span class="include-icon">📱</span>
              <span>Access on mobile and TV</span>
            </div>
            <div class="include-item">
              <span class="include-icon">💻</span>
              <span>{{ course.includes.codingExercises }} coding exercises</span>
            </div>
            <div class="include-item">
              <span class="include-icon">⬇️</span>
              <span>{{ course.includes.downloadableCount }} downloadable resources</span>
            </div>
            <div class="include-item">
              <span class="include-icon">🏆</span>
              <span v-if="course.includes.hasCertificate">Certificate of completion</span>
              <span v-else>No certificate</span>
            </div>
          </div>
        </div>

        <!-- Course content -->
        <div class="content-card">
          <div class="content-header-row">
            <h3 class="card-heading">Course content</h3>
          </div>
          <div class="content-summary-row">
            <span>{{ course.curriculum.length }} sections</span>
            <span>{{ totalLectures }} lectures</span>
            <a href="#" class="see-more-link">see more</a>
          </div>

          <div class="curriculum-list">
            <div
              v-for="(section, i) in course.curriculum"
              :key="i"
              class="curriculum-section"
            >
              <button class="section-toggle" @click="toggleSection(i)">
                <span class="chevron" :class="{ open: openSections[i] }">▾</span>
                <span class="section-title">{{ section.title }}</span>
                <span class="section-meta">
                  {{ section.lecturesCount }} lectures · {{ section.duration }}
                </span>
              </button>

              <div v-if="openSections[i] && section.lessons?.length" class="lesson-list">
                <div
                  v-for="(lesson, li) in section.lessons"
                  :key="li"
                  class="lesson-row"
                >
                  <span class="lesson-icon">
                    {{ lesson.type === 'quiz' ? '🧩' : '▶️' }}
                  </span>
                  <span class="lesson-name">{{ lesson.title }}</span>
                  <span v-if="lesson.duration" class="lesson-duration">{{ lesson.duration }}</span>
                </div>
              </div>
            </div>
          </div>
        </div>

        <!-- Instructor -->
        <div class="instructor-card">
          <h3 class="card-heading">Instructor</h3>
          <div class="instructor-top">
            <img
                :src="course.instructorAvatar || '/images/klin_teacher.png'"
                class="instructor-avatar"
                @error="$event.target.src = '/images/klin_teacher.png'"
                />
            <div class="instructor-info">
              <p class="instructor-name">{{ course.instructor }}</p>
              <div class="instructor-stats-row">
                <span>⭐ {{ course.rating }} Rating</span>
                <span>💬 {{ course.reviewsCount }} Reviews</span>
                <span>👥 {{ course.studentsCount }} Students</span>
                <span>🎓 8 Courses</span>
              </div>
              <p class="instructor-desc">
                Experienced instructor passionate about teaching {{ course.category }}.
              </p>
              <a href="#" class="see-more-link">see more</a>
            </div>
          </div>

          <div class="reviews-summary-row">
            <span>⭐ {{ course.rating }} course rating</span>
            <span>{{ course.reviewsCount }} ratings</span>
          </div>

          <div class="mini-reviews-grid">
            <div v-for="(r, i) in miniReviews" :key="i" class="mini-review-card">
               <div class="mini-review-top">
                <img :src="r.avatar" class="mini-review-avatar" />
                <div>
                  <p class="mini-review-name">{{ r.name }}</p>
                  <p class="mini-review-time">{{ '★'.repeat(r.rating) }}{{ '☆'.repeat(5 - r.rating) }} · {{ r.time }}</p>
                </div>
              </div>
              <p class="mini-review-feedback">{{ r.feedback }}</p>
            </div>
          </div>
          <a href="#" class="see-more-link centered">see more</a>
        </div>
      </div>

      <!-- RIGHT COLUMN (sidebar) -->
      <div class="detail-sidebar">
        <div class="sidebar-video-card">
          <div class="sidebar-thumb">
            <img :src="course.image" :alt="course.title" />
            <div class="play-overlay">▶</div>
          </div>

         <button
            v-if="!isSubscribed(course.id)"
            class="subscribe-btn"
            @click="openSubscribePopup"
          >
            Start Subscription
          </button>
          <button v-else class="subscribe-btn watch-btn" @click="navigateTo('/my-learning')">
            ▶ Watch Course
          </button>


          <div v-if="course.discountEndsIn" class="sidebar-timer-row">
            <span class="sidebar-timer">⏰ {{ course.discountEndsIn }}</span>

            <div class="share-popup-wrapper">
              <button class="share-trigger-btn" @click="toggleSharePopup">
                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
                  <path d="M18 8C19.6569 8 21 6.65685 21 5C21 3.34315 19.6569 2 18 2C16.3431 2 15 3.34315 15 5C15 5.12548 15.0077 5.24917 15.0227 5.37061L8.08261 9.34062C7.54305 8.52301 6.62471 8 5.5 8C3.84315 8 2.5 9.34315 2.5 11C2.5 12.6569 3.84315 14 5.5 14C6.62471 14 7.54305 13.477 8.08261 12.6594L15.0227 16.6294C15.0077 16.7508 15 16.8745 15 17C15 18.6569 16.3431 20 18 20C19.6569 20 21 18.6569 21 17C21 15.3431 19.6569 14 18 14C16.8753 14 15.957 14.523 15.4174 15.3406L8.47733 11.3706C8.49229 11.2492 8.5 11.1255 8.5 11C8.5 10.8745 8.49229 10.7508 8.47733 10.6294L15.4174 6.65938C15.957 7.477 16.8753 8 18 8Z" fill="currentColor"/>
                </svg>
              </button>

              <div v-if="showSharePopup" class="share-popup-card">
                <p class="share-title">Share to feed</p>
                <button class="share-row-btn">
                  <svg width="18" height="18" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
                    <path d="M21 11.5C21.0034 12.8199 20.6951 14.1219 20.1 15.3C19.3944 16.7118 18.3097 17.8992 16.9674 18.7293C15.6251 19.5594 14.0782 19.9994 12.5 20C11.1801 20.0035 9.87812 19.6951 8.7 19.1L3 21L4.9 15.3C4.30493 14.1219 3.99656 12.8199 4 11.5C4.00061 9.92179 4.44061 8.37488 5.27072 7.03258C6.10083 5.69028 7.28825 4.6056 8.7 3.90003C9.87812 3.30496 11.1801 2.99659 12.5 3.00003H13C15.0843 3.11502 17.053 3.99479 18.5291 5.47089C20.0052 6.94699 20.885 8.91568 21 11V11.5Z" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
                  </svg>
                  Send as a message
                </button>
                <button class="share-row-btn">
                  <svg width="18" height="18" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
                    <path d="M22 2L11 13" stroke="#229ED9" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
                    <path d="M22 2L15 22L11 13L2 9L22 2Z" stroke="#229ED9" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
                  </svg>
                  Telegram
                </button>
                <button class="share-row-btn">
                  <svg width="18" height="18" viewBox="0 0 24 24" fill="#25D366" xmlns="http://www.w3.org/2000/svg">
                    <path d="M12.04 2C6.58 2 2.13 6.45 2.13 11.91C2.13 13.66 2.59 15.36 3.45 16.86L2.05 22L7.3 20.62C8.75 21.41 10.38 21.83 12.04 21.83C17.5 21.83 21.95 17.38 21.95 11.92C21.95 9.27 20.92 6.78 19.05 4.91C17.18 3.03 14.69 2 12.04 2Z"/>
                  </svg>
                  WhatsApp
                </button>
                <button class="share-row-btn">
                  <svg width="18" height="18" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
                    <path d="M10 13C10.4295 13.5741 10.9774 14.0491 11.6066 14.3929C12.2357 14.7367 12.9315 14.9411 13.6467 14.9923C14.3618 15.0435 15.0796 14.9403 15.7513 14.6897C16.4231 14.4392 17.0331 14.047 17.54 13.54L20.54 10.54C21.4508 9.59695 21.9548 8.33394 21.9434 7.02296C21.932 5.71198 21.4061 4.45791 20.4791 3.53087C19.5521 2.60383 18.298 2.07799 16.987 2.06658C15.676 2.05517 14.413 2.55916 13.47 3.47L11.75 5.18" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
                    <path d="M14 11C13.5705 10.4259 13.0226 9.95084 12.3934 9.60706C11.7642 9.26327 11.0684 9.05885 10.3533 9.00765C9.63819 8.95645 8.92037 9.05970 8.24861 9.31026C7.57685 9.56082 6.96684 9.95296 6.46 10.46L3.46 13.46C2.54921 14.403 2.04521 15.6661 2.05663 16.977C2.06804 18.288 2.59388 19.5421 3.52092 20.4691C4.44796 21.3962 5.70203 21.922 7.01301 21.9334C8.32399 21.9448 9.58701 21.4408 10.53 20.53L12.24 18.82" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
                  </svg>
                  Copy link
                </button>
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  </div>

    <!-- Subscription modal -->
    <div v-if="showSubscribePopup" class="subscribe-modal-overlay" @click.self="closeSubscribePopup">
      <div class="subscribe-modal-card">
        <button class="modal-close-btn" @click="closeSubscribePopup">✕</button>

        <!-- STEP 1: Plan -->
        <div v-if="subscribeStep === 'plan'">
          <div class="modal-thumb">
            <img :src="course.image" :alt="course.title" />
            <div class="play-overlay">▶</div>
          </div>

          <label class="plan-option">
            <input type="radio" name="plan" checked />
            <div class="plan-option-text">
              <span class="plan-badge">subscribe and save</span>
              <span class="plan-price">From $10/month</span>
            </div>
          </label>

          <div class="modal-perk-row highlight">
            <span class="perk-icon">✅</span>
            <span>Get this course for free when you subscribe. Terms apply.</span>
          </div>
          <div class="modal-perk-row">
            <span class="perk-icon">📚</span>
            <span>Access to 28,000+ top-rated courses</span>
          </div>
          <div class="modal-perk-row">
            <span class="perk-icon">📖</span>
            <span class="perk-link">More courses</span>
          </div>

          <button class="modal-subscribe-btn" @click="goToPayment">Subscription Now</button>
        </div>

        <!-- STEP 2: Payment Method -->
        <div v-else-if="subscribeStep === 'payment'">
          <div class="modal-step-header">
            <button class="modal-back-btn" @click="backToPlan">
              <svg width="18" height="18" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
                <path d="M19 12H5M5 12L12 19M5 12L12 5" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
              </svg>
            </button>
            <h2 class="modal-step-title">Select Payment Method</h2>
          </div>

          <div class="checkout-summary">
            <div class="summary-row">
              <span>Package</span>
              <span>Monthly Subscription</span>
            </div>
            <div class="summary-row total">
              <span>Total</span>
              <span>$10.00 <span class="summary-per">/ month</span></span>
            </div>
          </div>

          <label class="payment-option" :class="{ active: selectedPayment === 'khqr' }">
            <input type="radio" name="payment" value="khqr" v-model="selectedPayment" />
            <span class="payment-icon-box khqr">
              <svg width="22" height="22" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
                <rect x="3" y="6" width="18" height="12" rx="2" stroke="currentColor" stroke-width="2"/>
                <path d="M3 10H21" stroke="currentColor" stroke-width="2"/>
                <path d="M7 14H10" stroke="currentColor" stroke-width="2" stroke-linecap="round"/>
              </svg>
            </span>
            <div class="payment-text">
              <span class="payment-name-row">
                <span class="payment-name">KHQR / Bakong</span>
                <span class="payment-badge">Recommended</span>
              </span>
              <span class="payment-sub">ABA · Bakong · All banks</span>
            </div>
            <span class="payment-check" :class="{ show: selectedPayment === 'khqr' }">
              <svg width="14" height="14" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
                <path d="M20 6L9 17L4 12" stroke="white" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/>
              </svg>
            </span>
          </label>

          <label class="payment-option" :class="{ active: selectedPayment === 'card' }">
            <input type="radio" name="payment" value="card" v-model="selectedPayment" />
            <span class="payment-icon-box card">
              <svg width="22" height="22" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
                <rect x="2" y="5" width="20" height="14" rx="2" stroke="currentColor" stroke-width="2"/>
                <path d="M2 10H22" stroke="currentColor" stroke-width="2"/>
              </svg>
            </span>
            <div class="payment-text">
              <span class="payment-name">Credit / Debit Card</span>
              <span class="payment-sub">Visa · Mastercard</span>
            </div>
            <span class="payment-check" :class="{ show: selectedPayment === 'card' }">
              <svg width="14" height="14" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
                <path d="M20 6L9 17L4 12" stroke="white" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/>
              </svg>
            </span>
          </label>

          <button class="modal-subscribe-btn" @click="goToQr">Proceed to Pay</button>

          <p class="trust-text">
            <svg width="13" height="13" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
              <rect x="5" y="11" width="14" height="10" rx="2" stroke="currentColor" stroke-width="2"/>
              <path d="M8 11V7C8 4.79086 9.79086 3 12 3C14.2091 3 16 4.79086 16 7V11" stroke="currentColor" stroke-width="2"/>
            </svg>
            Secured payment · Your info is encrypted
          </p>
        </div>

        <!-- STEP 3: QR Code -->
        <div v-else-if="subscribeStep === 'qr'" class="qr-step">
          <h2 class="modal-step-title">Scan to Pay</h2>

         <div class="qr-box">
            <img src="/images/qr.png" alt="KHQR Code" class="qr-img" />
          </div>

          <p class="qr-instruction">Scan with any Mobile Banking App</p>
          <p class="qr-amount">$10.00</p>

          <button class="modal-subscribe-btn" @click="confirmPayment">Confirm Payment</button>
        </div>

        <!-- STEP 4: Success -->
        <div v-else-if="subscribeStep === 'success'" class="success-step">
          <div class="success-icon">
            <svg width="40" height="40" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
              <path d="M20 6L9 17L4 12" stroke="white" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/>
            </svg>
          </div>

          <h2 class="success-title">Payment Successful!</h2>
          <p class="success-desc">You're now subscribed. Enjoy full access to {{ course.title }} and 28,000+ other courses.</p>

          <button class="modal-subscribe-btn" @click="goToMyLearning">Go to My Learning</button>
        </div>
      </div>
    </div>

  <div v-else class="course-not-found">
    <p>Course not found.</p>
  </div>
</template>

<style scoped>
.course-detail-page {
  max-width: 1280px;
  margin: 0 auto;
  padding: 0;
  font-family: 'Inter', system-ui, -apple-system, sans-serif;
  color: #1e293b;
  box-sizing: border-box;
}

.detail-grid {
  display: grid;
  grid-template-columns: 2fr 1fr;
  gap: 20px;
  align-items: start;
}

/* Shared card style */
.course-header-card,
.includes-card,
.content-card,
.instructor-card,
.sidebar-video-card,
.share-card {
  background: #fff;
  border: 1px solid #f1f5f9;
  border-radius: 20px;
  padding: 20px;
  box-shadow: 0 4px 15px rgba(0, 0, 0, 0.03);
  margin-bottom: 20px;
}

.card-heading {
  font-size: 16px;
  font-weight: 800;
  margin: 0 0 14px 0;
  color: #0f172a;
}

/* Header */
.course-header-card {
  display: flex;
  gap: 20px;
}
.header-thumb {
  width: 220px;
  height: 220px;
  flex-shrink: 0;
  border-radius: 14px;
  overflow: hidden;
}
.header-thumb img {
  width: 100%;
  height: 100%;
  object-fit: cover;
}
.header-info {
  flex: 1;
  display: flex;
  flex-direction: column;
  gap: 10px;
}
.course-title {
  font-size: 22px;
  font-weight: 800;
  margin: 0;
  color: #0f172a;
}
.price-row {
  display: flex;
  align-items: center;
  gap: 10px;
}
.price-current {
  font-size: 22px;
  font-weight: 800;
  color: #0066ff;
}
.price-old {
  font-size: 14px;
  color: #94a3b8;
  text-decoration: line-through;
}
.price-discount {
  background: #fef3c7;
  color: #b45309;
  font-size: 12px;
  font-weight: 700;
  padding: 3px 8px;
  border-radius: 8px;
}
.discount-timer {
  display: inline-block;
  background: #fff7ed;
  color: #ea580c;
  font-size: 12px;
  font-weight: 600;
  padding: 5px 10px;
  border-radius: 8px;
  width: fit-content;
}
.created-by-row {
  font-size: 13px;
  color: #475569;
}
.created-by-row .label {
  font-weight: 600;
  margin-right: 6px;
}
.meta-row {
  display: flex;
  gap: 20px;
  font-size: 13px;
  color: #64748b;
}

/* Includes */
.includes-grid {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 10px 20px;
}
.include-item {
  display: flex;
  align-items: center;
  gap: 8px;
  font-size: 13px;
  color: #334155;
}
.include-icon {
  font-size: 14px;
}

/* Course content */
.content-summary-row {
  display: flex;
  gap: 16px;
  align-items: center;
  font-size: 12px;
  color: #64748b;
  margin-bottom: 12px;
}
.see-more-link {
  color: #0066ff;
  font-size: 12px;
  font-weight: 600;
  text-decoration: none;
}
.see-more-link.centered {
  display: block;
  text-align: center;
  margin-top: 10px;
}
.curriculum-list {
  border: 1px solid #f1f5f9;
  border-radius: 12px;
  overflow: hidden;
}
.curriculum-section {
  border-bottom: 1px solid #f1f5f9;
}
.curriculum-section:last-child {
  border-bottom: none;
}
.section-toggle {
  width: 100%;
  display: flex;
  align-items: center;
  gap: 10px;
  padding: 12px 14px;
  background: #f8fafc;
  border: none;
  cursor: pointer;
  text-align: left;
  font-family: inherit;
}
.chevron {
  transition: transform 0.2s;
  color: #64748b;
}
.chevron.open {
  transform: rotate(-180deg);
}
.section-title {
  flex: 1;
  font-size: 13px;
  font-weight: 700;
  color: #0f172a;
}
.section-meta {
  font-size: 11px;
  color: #94a3b8;
}
.lesson-list {
  padding: 6px 14px 10px 34px;
}
.lesson-row {
  display: flex;
  align-items: center;
  gap: 8px;
  padding: 6px 0;
  font-size: 12.5px;
  color: #334155;
}
.lesson-name {
  flex: 1;
}
.lesson-duration {
  font-size: 11px;
  color: #94a3b8;
}

/* Instructor */
.instructor-top {
  display: flex;
  gap: 14px;
  margin-bottom: 14px;
}
.instructor-avatar {
  width: 56px;
  height: 56px;
  border-radius: 50%;
  object-fit: cover;
  flex-shrink: 0;
}
.instructor-name {
  font-weight: 700;
  font-size: 14px;
  margin: 0 0 6px 0;
}
.instructor-stats-row {
  display: flex;
  gap: 14px;
  flex-wrap: wrap;
  font-size: 12px;
  color: #64748b;
  margin-bottom: 8px;
}
.instructor-desc {
  font-size: 12.5px;
  color: #475569;
  margin: 0 0 4px 0;
}
.reviews-summary-row {
  display: flex;
  gap: 16px;
  font-size: 12.5px;
  color: #475569;
  font-weight: 600;
  padding: 10px 0;
  border-top: 1px solid #f1f5f9;
  border-bottom: 1px solid #f1f5f9;
  margin-bottom: 14px;
}
.mini-reviews-grid {
  display: grid;
  grid-template-columns: 1fr 1fr 1fr;
  gap: 12px;
}
.mini-review-card {
  background: #f8fafc;
  border-radius: 12px;
  padding: 12px;
}
.mini-review-top {
  display: flex;
  align-items: center;
  gap: 8px;
  margin-bottom: 6px;
}
.mini-review-avatar {
  width: 28px;
  height: 28px;
  border-radius: 50%;
  object-fit: cover;
  background: #e2e8f0;
  flex-shrink: 0;
}
.mini-review-name {
  font-size: 12px;
  font-weight: 700;
  margin: 0;
}
.mini-review-time {
  font-size: 10.5px;
  color: #94a3b8;
  margin: 0;
}
.mini-review-feedback {
  font-size: 12px;
  color: #475569;
  margin: 0;
}

/* Sidebar */
.detail-sidebar {
  position: sticky;
  top: 76px;
}
.sidebar-thumb {
  position: relative;
  border-radius: 14px;
  overflow: hidden;
  height: 240px;
  margin-bottom: 14px;
}
.sidebar-thumb img {
  width: 100%;
  height: 100%;
  object-fit: cover;
}
.play-overlay {
  position: absolute;
  inset: 0;
  display: flex;
  align-items: center;
  justify-content: center;
  color: #fff;
  font-size: 28px;
  background: rgba(0, 0, 0, 0.25);
}
.subscribe-btn {
  width: 100%;
  background: #0066ff;
  color: #fff;
  border: none;
  padding: 12px;
  border-radius: 12px;
  font-weight: 700;
  font-size: 14px;
  cursor: pointer;
  margin-bottom: 10px;
}
.subscribe-btn:hover {
  background: #1d4ed8;
}
.sidebar-timer-row {
  display: flex;
  align-items: center;
  gap: 8px;
}
.sidebar-timer {
  flex: 1;
  text-align: center;
  background: #fff7ed;
  color: #ea580c;
  font-size: 12px;
  font-weight: 600;
  padding: 6px 10px;
  border-radius: 8px;
}
.share-popup-wrapper {
  position: relative;
}
.share-trigger-btn {
  width: 34px;
  height: 34px;
  border-radius: 8px;
  border: 1px solid #e2e8f0;
  background: #fff;
  cursor: pointer;
  display: flex;
  align-items: center;
  justify-content: center;
  color: #0066ff;
  transition: background 0.2s;
}
.share-trigger-btn:hover {
  background: #f8fafc;
}
.share-popup-card {
  position: absolute;
  top: 42px;
  right: 0;
  width: 220px;
  background: #fff;
  border: 1px solid #f1f5f9;
  border-radius: 16px;
  padding: 16px;
  box-shadow: 0 10px 25px rgba(0, 0, 0, 0.08);
  z-index: 20;
}
.share-title {
  font-weight: 700;
  font-size: 14px;
  margin: 0 0 12px 0;
}
.share-row-btn {
  width: 100%;
  text-align: left;
  background: #f8fafc;
  border: 1px solid #f1f5f9;
  padding: 10px 12px;
  border-radius: 10px;
  font-size: 13px;
  margin-bottom: 8px;
  cursor: pointer;
  display: flex;
  align-items: center;
  gap: 10px;
  color: #334155;
}
.share-row-btn:hover {
  background: #eff6ff;
}

.course-not-found {
  text-align: center;
  padding: 60px 0;
  color: #64748b;
}

/* Subscription modal */
.subscribe-modal-overlay {
  position: fixed;
  inset: 0;
  background: rgba(15, 23, 42, 0.55);
  display: flex;
  align-items: center;
  justify-content: center;
  z-index: 100;
  padding: 20px;
}

.subscribe-modal-card {
  position: relative;
  background: #ffffff;
  border-radius: 24px;
  padding: 32px;
  width: 100%;
  max-width: 560px;
  max-height: 90vh;
  overflow-y: auto;
  box-shadow: 0 20px 50px rgba(0, 0, 0, 0.2);
}

.modal-close-btn {
  position: absolute;
  top: 20px;
  right: 20px;
  width: 34px;
  height: 34px;
  border-radius: 50%;
  border: 1px solid #e2e8f0;
  background: #f8fafc;
  color: #334155;
  font-size: 15px;
  cursor: pointer;
  display: flex;
  align-items: center;
  justify-content: center;
  z-index: 2;
}
.modal-close-btn:hover {
  background: #f1f5f9;
}

.modal-thumb {
  position: relative;
  border-radius: 16px;
  overflow: hidden;
  height: 260px;
  margin-bottom: 24px;
}
.modal-thumb img {
  width: 100%;
  height: 100%;
  object-fit: cover;
}
.modal-thumb .play-overlay {
  position: absolute;
  inset: 0;
  display: flex;
  align-items: center;
  justify-content: center;
  color: #fff;
  font-size: 30px;
  background: rgba(0, 0, 0, 0.25);
}

.plan-option {
  display: flex;
  align-items: center;
  gap: 14px;
  border: 2px solid #0066ff;
  background: #eff6ff;
  border-radius: 16px;
  padding: 16px 18px;
  margin-bottom: 14px;
  cursor: pointer;
}
.plan-option input {
  width: 20px;
  height: 20px;
  accent-color: #0066ff;
  flex-shrink: 0;
}
.plan-option-text {
  display: flex;
  flex-direction: column;
  gap: 6px;
}
.plan-badge {
  align-self: flex-start;
  border: 1px solid #94a3b8;
  color: #334155;
  font-size: 12px;
  padding: 3px 10px;
  border-radius: 8px;
}
.plan-price {
  color: #0f172a;
  font-weight: 800;
  font-size: 19px;
}

.modal-perk-row {
  display: flex;
  align-items: center;
  gap: 12px;
  border: 1px solid #f1f5f9;
  background: #f8fafc;
  border-radius: 16px;
  padding: 14px 16px;
  margin-bottom: 14px;
  color: #334155;
  font-size: 14px;
}
.modal-perk-row.highlight {
  background: #f0fdf4;
  border-color: #dcfce7;
}
.perk-icon {
  font-size: 18px;
  flex-shrink: 0;
}
.perk-link {
  color: #0066ff;
  font-weight: 600;
  cursor: pointer;
}

.modal-subscribe-btn {
  width: 100%;
  background: #0066ff;
  color: #fff;
  border: none;
  padding: 16px;
  border-radius: 16px;
  font-weight: 800;
  font-size: 16px;
  cursor: pointer;
  margin-top: 6px;
}
.modal-subscribe-btn:hover {
  background: #1d4ed8;
}

.modal-step-title {
  font-size: 18px;
  font-weight: 800;
  color: #0f172a;
  margin: 0 0 20px 0;
}

.checkout-summary {
  background: #f8fafc;
  border: 1px solid #f1f5f9;
  border-radius: 16px;
  padding: 16px 18px;
  margin-bottom: 20px;
}
.summary-row {
  display: flex;
  justify-content: space-between;
  font-size: 13px;
  color: #64748b;
  padding: 4px 0;
}
.summary-row.total {
  font-weight: 800;
  font-size: 15px;
  color: #0f172a;
  border-top: 1px solid #e2e8f0;
  margin-top: 6px;
  padding-top: 10px;
}
.modal-step-header {
  display: flex;
  align-items: center;
  gap: 12px;
  margin-bottom: 20px;
}
.modal-back-btn {
  width: 34px;
  height: 34px;
  border-radius: 50%;
  border: 1px solid #e2e8f0;
  background: #f8fafc;
  color: #334155;
  cursor: pointer;
  display: flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
}
.modal-back-btn:hover {
  background: #f1f5f9;
}
.modal-step-header .modal-step-title {
  margin: 0;
}

.summary-per {
  font-size: 13px;
  font-weight: 600;
  color: #94a3b8;
}

.payment-option {
  position: relative;
  display: flex;
  align-items: center;
  gap: 14px;
  border: 2px solid #e2e8f0;
  border-radius: 16px;
  padding: 14px 16px;
  margin-bottom: 14px;
  cursor: pointer;
  transition: border-color 0.15s, background 0.15s;
}
.payment-option.active {
  border-color: #0066ff;
  background: #eff6ff;
}
.payment-option input {
  position: absolute;
  opacity: 0;
  width: 0;
  height: 0;
}
.payment-icon-box {
  width: 40px;
  height: 40px;
  border-radius: 10px;
  display: flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
  color: #0066ff;
  background: #eff6ff;
}
.payment-icon-box.card {
  color: #7c3aed;
  background: #f5f3ff;
}
.payment-text {
  display: flex;
  flex-direction: column;
  gap: 3px;
  flex: 1;
}
.payment-name-row {
  display: flex;
  align-items: center;
  gap: 8px;
}
.payment-name {
  font-weight: 700;
  font-size: 14px;
  color: #0f172a;
}
.payment-badge {
  background: #dcfce7;
  color: #16a34a;
  font-size: 10px;
  font-weight: 700;
  padding: 2px 8px;
  border-radius: 6px;
}
.payment-sub {
  font-size: 12px;
  color: #94a3b8;
}
.payment-check {
  width: 22px;
  height: 22px;
  border-radius: 50%;
  background: #cbd5e1;
  display: flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
  transition: background 0.15s;
}
.payment-check.show {
  background: #0066ff;
}

.trust-text {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 6px;
  font-size: 12px;
  color: #94a3b8;
  margin: 14px 0 0 0;
}
.qr-step {
  text-align: center;
}
.qr-box {
  display: flex;
  justify-content: center;
  padding: 8px;
  background: transparent;
  margin-bottom: 16px;
}
.qr-img {
  width: 220px;
  height: auto;
  object-fit: contain;
  border-radius: 16px;
  box-shadow: 0 4px 16px rgba(0, 0, 0, 0.08);
}
.qr-instruction {
  font-size: 14px;
  color: #475569;
  margin: 0 0 4px 0;
}
.qr-amount {
  font-size: 22px;
  font-weight: 800;
  color: #0066ff;
  margin: 0 0 20px 0;
}

.success-step {
  text-align: center;
  padding: 10px 0;
}
.success-icon {
  width: 72px;
  height: 72px;
  border-radius: 50%;
  background: #16a34a;
  display: flex;
  align-items: center;
  justify-content: center;
  margin: 0 auto 20px auto;
}
.success-title {
  font-size: 20px;
  font-weight: 800;
  color: #0f172a;
  margin: 0 0 10px 0;
}
.success-desc {
  font-size: 13.5px;
  color: #64748b;
  line-height: 1.5;
  margin: 0 0 24px 0;
}

@media (max-width: 900px) {
  .detail-grid {
    grid-template-columns: 1fr;
  }
}
</style>