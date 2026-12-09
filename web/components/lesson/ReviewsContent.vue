<script setup>
import { ref, computed } from 'vue'

const props = defineProps({
  course: { type: Object, required: true }
})

const searchText = ref('')

/* Mock reviews data — later replace with real API per course */
const reviews = ref([
  {
    id: 1,
    username: 'Sok Dara',
    avatar: '/images/men3.png',
    rating: 5,
    date: '1 day ago',
    text: 'Course នេះពន្យល់ច្បាស់ណាស់ ជាពិសេស section wireframing។ Instructor ឆ្លើយសំណួរលឿន និងច្បាស់លាស់។',
    likes: 12,
    dislikes: 0,
  },
  {
    id: 2,
    username: 'Chantha Lim',
    avatar: '/images/women2.png',
    rating: 4,
    date: '1 week ago',
    text: 'Content ល្អ តែចង់ឲ្យមាន exercise បន្ថែមក្នុងផ្នែក typography។ សរុបទូទៅពេញចិត្តណាស់។',
    likes: 8,
    dislikes: 1,
  },
  {
    id: 3,
    username: 'Vannak',
    avatar: '/images/men5.png',
    rating: 5,
    date: '2 weeks ago',
    text: 'ជា course ដ៏ល្អសម្រាប់អ្នកចាប់ផ្តើមថ្មី។ Instructor ពន្យល់ស្រួលយល់ និងមាន example ជាក់ស្តែងច្រើន។',
    likes: 15,
    dislikes: 0,
  },
  {
    id: 4,
    username: 'Maly',
    avatar: '/images/women3.png',
    rating: 4,
    date: '3 weeks ago',
    text: 'រៀនបានច្រើនណាស់។ តែល្បឿន video ខ្លះលឿនបន្តិចសម្រាប់អ្នកចាប់ផ្តើមថ្មី។',
    likes: 6,
    dislikes: 0,
  },
])

const filteredReviews = computed(() => {
  if (!searchText.value.trim()) return reviews.value
  return reviews.value.filter(r =>
    r.text.toLowerCase().includes(searchText.value.toLowerCase()) ||
    r.username.toLowerCase().includes(searchText.value.toLowerCase())
  )
})

function toggleLike(review) {
  review.likes++
}

function toggleDislike(review) {
  review.dislikes++
}
</script>

<template>
  <div class="reviews">
    <div class="reviews-header">Student Feedback</div>

    <div class="reviews-tab-row">
      <span class="reviews-tab active">Reviews</span>
    </div>

    <div class="search-row">
      <input
        v-model="searchText"
        type="text"
        placeholder="Search reviews"
      />
      <button class="search-btn" aria-label="Search">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="16" height="16">
          <circle cx="11" cy="11" r="8" /><line x1="21" y1="21" x2="16.65" y2="16.65" />
        </svg>
      </button>
    </div>

    <div class="review-list">
      <div v-for="r in filteredReviews" :key="r.id" class="review-card">
       <img :src="r.avatar" alt="" class="review-avatar" />
        <div class="review-body">
          <div class="review-top">
            <span class="review-username">{{ r.username }}</span>
            <div class="review-stars">
              <svg v-for="n in 5" :key="n" viewBox="0 0 24 24" :fill="n <= r.rating ? '#f59e0b' : 'none'" stroke="#f59e0b" stroke-width="1.5" width="13" height="13">
                <polygon points="12 2 15.09 8.26 22 9.27 17 14.14 18.18 21.02 12 17.77 5.82 21.02 7 14.14 2 9.27 8.91 8.26 12 2" />
              </svg>
            </div>
            <span class="review-date">{{ r.date }}</span>
          </div>

          <p class="review-text">{{ r.text }}</p>

          <div class="review-actions">
            <button class="action-btn" @click="toggleLike(r)">
              <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="14" height="14"><path d="M14 9V5a3 3 0 0 0-3-3l-4 9v11h11.28a2 2 0 0 0 2-1.7l1.38-9a2 2 0 0 0-2-2.3zM7 22H4a2 2 0 0 1-2-2v-7a2 2 0 0 1 2-2h3" /></svg>
              {{ r.likes }}
            </button>
            <button class="action-btn" @click="toggleDislike(r)">
              <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="14" height="14"><path d="M10 15v4a3 3 0 0 0 3 3l4-9V2H5.72a2 2 0 0 0-2 1.7l-1.38 9a2 2 0 0 0 2 2.3zm7-13h3a2 2 0 0 1 2 2v7a2 2 0 0 1-2 2h-3" /></svg>
              {{ r.dislikes }}
            </button>
            <button class="report-btn">Report</button>
          </div>
        </div>
      </div>

      <p v-if="filteredReviews.length === 0" class="empty-state">
        No reviews found.
      </p>
    </div>
  </div>
</template>

<style scoped>
.reviews {
  display: flex;
  flex-direction: column;
  gap: 14px;
}

.reviews-header {
  background: #2563eb;
  color: #ffffff;
  font-weight: 700;
  font-size: 13.5px;
  text-align: center;
  padding: 12px;
  border-radius: 10px;
}

.reviews-tab-row {
  display: flex;
  gap: 8px;
}

.reviews-tab {
  background: #f1f5f9;
  color: #475569;
  font-size: 13px;
  font-weight: 700;
  padding: 8px 18px;
  border-radius: 8px;
}

.reviews-tab.active {
  background: #eef2ff;
  color: #2563eb;
}

/* ---- Search ---- */
.search-row {
  display: flex;
  align-items: center;
  gap: 10px;
  background: #f8fafc;
  border: 1px solid #f1f5f9;
  border-radius: 12px;
  padding: 10px 14px;
}

.search-row input {
  flex: 1;
  border: none;
  outline: none;
  background: transparent;
  font-size: 13.5px;
  color: #0f172a;
}

.search-btn {
  background: #2563eb;
  color: #ffffff;
  border: none;
  width: 32px;
  height: 32px;
  border-radius: 8px;
  display: flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
  flex-shrink: 0;
}

/* ---- Review list ---- */
.review-list {
  display: flex;
  flex-direction: column;
  gap: 12px;
}

.review-card {
  display: flex;
  gap: 12px;
  background: #f8fafc;
  border-radius: 12px;
  padding: 14px;
}

.review-avatar {
  width: 38px;
  height: 38px;
  border-radius: 50%;
  object-fit: cover;
  flex-shrink: 0;
}

.review-body {
  flex: 1;
  display: flex;
  flex-direction: column;
  gap: 8px;
  min-width: 0;
}

.review-top {
  display: flex;
  align-items: center;
  gap: 10px;
  flex-wrap: wrap;
}

.review-username {
  font-size: 13.5px;
  font-weight: 700;
  color: #0f172a;
}

.review-stars {
  display: flex;
  gap: 1px;
}

.review-date {
  font-size: 11.5px;
  color: #94a3b8;
  margin-left: auto;
}

.review-text {
  font-size: 13px;
  color: #334155;
  line-height: 1.6;
  margin: 0;
}

.review-actions {
  display: flex;
  align-items: center;
  gap: 10px;
}

.action-btn {
  display: flex;
  align-items: center;
  gap: 5px;
  background: #ffffff;
  border: 1px solid #e2e8f0;
  color: #475569;
  font-size: 12px;
  font-weight: 600;
  padding: 6px 10px;
  border-radius: 8px;
  cursor: pointer;
}

.action-btn:hover {
  background: #f1f5f9;
}

.report-btn {
  background: none;
  border: none;
  color: #94a3b8;
  font-size: 12px;
  font-weight: 600;
  cursor: pointer;
  margin-left: auto;
}

.report-btn:hover {
  color: #ef4444;
  text-decoration: underline;
}

.empty-state {
  text-align: center;
  color: #94a3b8;
  font-size: 13px;
  padding: 20px 0;
}
</style>