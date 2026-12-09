<script setup>
import { ref, computed, onMounted } from 'vue'

const props = defineProps({
  course: { type: Object, required: true }
})

const { user: currentUser, fetchCurrentUser, avatarUrl, fullName } = useCurrentUser()
const currentUserName = computed(() => fullName() || currentUser.value?.user_name || 'You')
const currentUserAvatar = computed(() => currentUser.value ? avatarUrl() : '')

const searchText = ref('')
const filterLecture = ref('All lectures')
const sortBy = ref('Sort by commented')
const expandedQuestionIds = ref([1])
const isQuestionFormOpen = ref(false)
const newQuestionTitle = ref('')
const newQuestionDetails = ref('')
const replyText = ref({})

onMounted(() => {
  fetchCurrentUser()
})

/* Sample course Q&A — replace with API data when it is available. */
const questions = ref([
  {
    id: 1,
    title: 'តើ UX និង UI ខុសគ្នាយ៉ាងដូចម្តេច?',
    author: 'Sok Dara',
    avatar: '/images/men3.png',
    lecture: 'Lecture 1: Introduction to UX/UI',
    createdAt: '2 days ago',
    open: false,
    answers: [
      {
        id: 1,
        author: 'Instructor',
        avatar: '/images/chea.png',
        role: 'Course instructor',
        body: 'UX គឺផ្តោតលើបទពិសោធន៍របស់អ្នកប្រើ ចាប់ពីការស្រាវជ្រាវរហូតដល់ user flow។ UI គឺផ្តោតលើផ្ទាំងដែលមើលឃើញ ដូចជា color, typography និង button។',
        createdAt: '1 day ago'
      },
      {
        id: 2,
        author: 'Chantha Lim',
        avatar: '/images/women2.png',
        role: 'Student',
        body: 'សរុបខ្លីៗ UX ធ្វើឲ្យផលិតផលងាយប្រើ ចំណែក UI ធ្វើឲ្យវាមើលស្អាត និងច្បាស់។',
        createdAt: '20 hours ago'
      }
    ]
  },
  {
    id: 2,
    title: 'តើគួរចាប់ផ្តើម wireframe មុនពេលជ្រើសរើសពណ៌ទេ?',
    author: 'Vannak',
    avatar: '/images/men5.png',
    lecture: 'Lecture 3: Wireframing',
    createdAt: '1 day ago',
    open: false,
    answers: [
      {
        id: 3,
        author: 'Instructor',
        avatar: '/images/chea.png',
        role: 'Course instructor',
        body: 'បាទ ចាប់ផ្តើមដោយ wireframe ដើម្បីកំណត់ content និង layout ជាមុនសិន។ ពេល flow ច្បាស់ហើយ ទើបបន្ថែមពណ៌ និង visual style នៅដំណាក់កាល UI design។',
        createdAt: '18 hours ago'
      }
    ]
  },
  {
    id: 3,
    title: 'តើមានវិធីណាដើម្បីជ្រើសរើស font ឲ្យអានងាយ?',
    author: 'Maly',
    avatar: '/images/women3.png',
    lecture: 'Lecture 5: Typography',
    createdAt: '5 hours ago',
    open: false,
    answers: [
      {
        id: 4,
        author: 'Instructor',
        avatar: '/images/chea.png',
        role: 'Course instructor',
        body: 'ជ្រើស font ដែលអានច្បាស់ ហើយប្រើមិនលើសពី 2 font families ក្នុង project មួយ។ សាកល្បង body text 16px និងពិនិត្យ contrast រវាងអក្សរ និង background ជានិច្ច។',
        createdAt: '2 hours ago'
      }
    ]
  }
])

const filteredQuestions = computed(() => {
  if (!searchText.value.trim()) return questions.value
  return questions.value.filter(q =>
    `${q.title} ${q.details || ''} ${q.author} ${q.answers.map(answer => answer.body).join(' ')}`
      .toLowerCase()
      .includes(searchText.value.toLowerCase())
  )
})

const toggleAnswers = (questionId) => {
  expandedQuestionIds.value = expandedQuestionIds.value.includes(questionId)
    ? expandedQuestionIds.value.filter(id => id !== questionId)
    : [...expandedQuestionIds.value, questionId]
}

const postQuestion = () => {
  const title = newQuestionTitle.value.trim()
  if (!title) return

  const details = newQuestionDetails.value.trim()
  questions.value.unshift({
    id: Date.now(),
    title,
    author: currentUserName.value,
    avatar: currentUserAvatar.value,
    lecture: 'All lectures',
    createdAt: 'Just now',
    details,
    answers: []
  })

  newQuestionTitle.value = ''
  newQuestionDetails.value = ''
  isQuestionFormOpen.value = false
}

const postAnswer = (question) => {
  const body = replyText.value[question.id]?.trim()
  if (!body) return

  question.answers.push({
    id: Date.now(),
    author: currentUserName.value,
    avatar: currentUserAvatar.value,
    role: 'Student',
    body,
    createdAt: 'Just now'
  })
  replyText.value[question.id] = ''

  if (!expandedQuestionIds.value.includes(question.id)) {
    expandedQuestionIds.value.push(question.id)
  }
}
</script>

<template>
  <div class="qna">
    <div class="search-row">
      <input
        v-model="searchText"
        type="text"
        placeholder="Search all course Q&A......"
      />
      <button class="search-btn" aria-label="Search">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="16" height="16">
          <circle cx="11" cy="11" r="8" /><line x1="21" y1="21" x2="16.65" y2="16.65" />
        </svg>
      </button>
    </div>

    <div class="question-action-row">
      <p>Have a question about this course?</p>
      <button class="ask-question-btn" type="button" @click="isQuestionFormOpen = !isQuestionFormOpen">
        {{ isQuestionFormOpen ? 'Cancel' : 'Ask a question' }}
      </button>
    </div>

    <form v-if="isQuestionFormOpen" class="ask-question-form" @submit.prevent="postQuestion">
      <label>
        Your question
        <input v-model="newQuestionTitle" type="text" placeholder="Write your question here" required />
      </label>
      <label>
        More details <span>(optional)</span>
        <textarea v-model="newQuestionDetails" rows="3" placeholder="Add details to help others answer you"></textarea>
      </label>
      <button class="post-btn" type="submit">Post question</button>
    </form>

    <div class="filter-row">
      <div class="filter-group">
        <span class="filter-label">Filters:</span>
        <select v-model="filterLecture" class="filter-select">
          <option>All lectures</option>
        </select>
      </div>
      <div class="filter-group">
        <span class="filter-label">Sort by:</span>
        <select v-model="sortBy" class="filter-select">
          <option>Sort by commented</option>
          <option>Sort by newest</option>
        </select>
      </div>
    </div>

    <div class="tab-count-row">
      <span class="tab-count-item active">All questions in this course</span>
      <span class="tab-count-badge">{{ filteredQuestions.length }}</span>
    </div>

    <div class="question-list">
      <article v-for="q in filteredQuestions" :key="q.id" class="question-card">
        <div class="question-avatar">
          <img v-if="q.avatar" :src="q.avatar" :alt="q.author" />
          <svg v-else viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="18" height="18">
            <circle cx="12" cy="8" r="4" /><path d="M4 21v-1a7 7 0 0 1 14 0v1" />
            </svg>
        </div>
        <div class="question-body">
          <div class="question-meta">
            <span>{{ q.author }}</span>
            <span>•</span>
            <span>{{ q.lecture }}</span>
            <span>•</span>
            <span>{{ q.createdAt }}</span>
          </div>
          <h3 class="question-title">{{ q.title }}</h3>
          <p v-if="q.details" class="question-details">{{ q.details }}</p>
          <button class="answer-toggle" type="button" @click="toggleAnswers(q.id)">
            {{ q.answers.length }} {{ q.answers.length === 1 ? 'Answer' : 'Answers' }}
            <span aria-hidden="true">{{ expandedQuestionIds.includes(q.id) ? '⌃' : '⌄' }}</span>
          </button>

          <div v-if="expandedQuestionIds.includes(q.id)" class="answers-list">
            <div v-for="answer in q.answers" :key="answer.id" class="answer-item">
              <div class="answer-avatar">
                <img v-if="answer.avatar" :src="answer.avatar" :alt="answer.author" />
                <template v-else>{{ answer.author.charAt(0) }}</template>
              </div>
              <div>
                <div class="answer-meta">
                  <strong>{{ answer.author }}</strong>
                  <span>{{ answer.role }}</span>
                  <span>• {{ answer.createdAt }}</span>
                </div>
                <p>{{ answer.body }}</p>
              </div>
            </div>

            <p v-if="q.answers.length === 0" class="no-answer">No answers yet. Be the first to answer.</p>

            <form class="reply-form" @submit.prevent="postAnswer(q)">
              <input v-model="replyText[q.id]" type="text" placeholder="Write your answer..." />
              <button class="post-btn" type="submit">Reply</button>
            </form>
          </div>
        </div>
      </article>

      <p v-if="filteredQuestions.length === 0" class="empty-state">
        No questions found.
      </p>
    </div>
  </div>
</template>

<style scoped>
.qna {
  display: flex;
  flex-direction: column;
  gap: 14px;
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

.question-action-row {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 12px;
}

.question-action-row p {
  margin: 0;
  color: #64748b;
  font-size: 13px;
}

.ask-question-btn,
.post-btn {
  border: none;
  border-radius: 8px;
  background: #2563eb;
  color: #ffffff;
  font-size: 12.5px;
  font-weight: 700;
  cursor: pointer;
}

.ask-question-btn {
  padding: 9px 13px;
}

.ask-question-form {
  display: flex;
  flex-direction: column;
  gap: 11px;
  padding: 16px;
  border: 1px solid #dbeafe;
  border-radius: 12px;
  background: #f8fbff;
}

.ask-question-form label {
  display: flex;
  flex-direction: column;
  gap: 6px;
  color: #334155;
  font-size: 12.5px;
  font-weight: 700;
}

.ask-question-form label span {
  color: #94a3b8;
  font-weight: 400;
}

.ask-question-form input,
.ask-question-form textarea,
.reply-form input {
  width: 100%;
  box-sizing: border-box;
  border: 1px solid #cbd5e1;
  border-radius: 8px;
  outline: none;
  padding: 9px 11px;
  background: #ffffff;
  color: #0f172a;
  font: inherit;
  font-weight: 400;
  resize: vertical;
}

.ask-question-form input:focus,
.ask-question-form textarea:focus,
.reply-form input:focus {
  border-color: #2563eb;
}

.post-btn {
  align-self: flex-start;
  padding: 8px 13px;
}

/* ---- Filters ---- */
.filter-row {
  display: flex;
  gap: 16px;
  flex-wrap: wrap;
}

.filter-group {
  display: flex;
  align-items: center;
  gap: 8px;
}

.filter-label {
  font-size: 12.5px;
  font-weight: 700;
  color: #64748b;
}

.filter-select {
  border: 1px solid #f1f5f9;
  background: #f8fafc;
  border-radius: 8px;
  padding: 6px 10px;
  font-size: 12.5px;
  color: #0f172a;
  cursor: pointer;
}

/* ---- Tab count row ---- */
.tab-count-row {
  display: flex;
  align-items: center;
  gap: 8px;
}

.tab-count-item {
  background: #eef2ff;
  color: #2563eb;
  font-size: 12.5px;
  font-weight: 700;
  padding: 8px 14px;
  border-radius: 8px;
}

.tab-count-badge {
  background: #f1f5f9;
  color: #64748b;
  font-size: 12px;
  font-weight: 700;
  padding: 4px 10px;
  border-radius: 20px;
}

/* ---- Question list ---- */
.question-list {
  display: flex;
  flex-direction: column;
  gap: 10px;
}

.question-card {
  display: flex;
  align-items: flex-start;
  gap: 12px;
  background: #f8fafc;
  border-radius: 12px;
  padding: 14px;
}

.question-avatar {
  width: 36px;
  height: 36px;
  border-radius: 50%;
  background: #dbeafe;
  color: #2563eb;
  display: flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
  overflow: hidden;
}

.question-avatar img,
.answer-avatar img {
  width: 100%;
  height: 100%;
  object-fit: cover;
}

.question-body {
  display: flex;
  flex-direction: column;
  gap: 6px;
  flex: 1;
}

.question-meta,
.answer-meta {
  display: flex;
  align-items: center;
  flex-wrap: wrap;
  gap: 5px;
  color: #94a3b8;
  font-size: 12px;
}

.question-meta span:first-child {
  color: #475569;
  font-weight: 700;
}

.question-title {
  font-size: 13.5px;
  font-weight: 700;
  color: #0f172a;
  margin: 0;
}

.question-details {
  margin: 0;
  color: #64748b;
  font-size: 13px;
  line-height: 1.5;
}

.question-sub {
  font-size: 12px;
  color: #94a3b8;
}

.empty-state {
  text-align: center;
  color: #94a3b8;
  font-size: 13px;
  padding: 20px 0;
}

.answer-toggle {
  align-self: flex-start;
  display: inline-flex;
  align-items: center;
  gap: 6px;
  border: none;
  padding: 0;
  background: transparent;
  color: #2563eb;
  font-size: 12.5px;
  font-weight: 700;
  cursor: pointer;
}

.answers-list {
  display: flex;
  flex-direction: column;
  gap: 10px;
  border-top: 1px solid #e2e8f0;
  padding-top: 12px;
}

.answer-item {
  display: flex;
  align-items: flex-start;
  gap: 9px;
  color: #475569;
  font-size: 13px;
  line-height: 1.55;
}

.answer-item p {
  margin: 4px 0 0;
}

.answer-avatar {
  width: 26px;
  height: 26px;
  flex-shrink: 0;
  display: flex;
  align-items: center;
  justify-content: center;
  border-radius: 50%;
  background: #dbeafe;
  color: #2563eb;
  font-size: 12px;
  font-weight: 700;
  overflow: hidden;
}

.answer-meta strong {
  color: #334155;
}

.no-answer {
  margin: 0;
  color: #94a3b8;
  font-size: 12.5px;
}

.reply-form {
  display: flex;
  gap: 8px;
}

.reply-form .post-btn {
  flex-shrink: 0;
}

@media (max-width: 560px) {
  .question-action-row,
  .reply-form {
    align-items: stretch;
    flex-direction: column;
  }
}
</style>
