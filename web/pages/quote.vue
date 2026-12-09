<script setup>
import { ref, computed, onMounted, watch } from 'vue'
import QuoteCard from '~/components/quote/QuoteCard.vue'
import CreateQuoteModal from '~/components/quote/CreateQuoteModal.vue'
import QuoteSidebar from '~/components/quote/QuoteSidebar.vue'

const { apiFetch } = useApi()
const config = useRuntimeConfig()
const { avatarUrl: myAvatarUrl, fullName: myFullName } = useCurrentUser()

const searchQuery = ref('')
const activeTab = ref('popular') // 'popular' | 'latest'
const activeCategory = ref(null)
const showCreateModal = ref(false)

const quotes = ref([])
const topQuotes = ref([])
const loading = ref(true)
const errorMessage = ref('')

const categories = ref([
  { name: 'Motivation', animation: '/animations/motivation.json', color: '#2563eb' },
  { name: 'Life', emoji: '🌿', color: '#2563eb' },
  { name: 'Success', emoji: '🏆', color: '#2563eb' },
  { name: 'Love', emoji: '❤️', color: '#2563eb' },
  { name: 'Inspiration', emoji: '💡', color: '#2563eb' },
  { name: 'Wisdom', emoji: '📖', color: '#2563eb' },
])

function buildImageUrl(path) {
  if (!path) return null
  if (path.startsWith('http')) return path
  return `${config.public.apiBase}${path}`
}

function mapQuote(q) {
  return {
    id: q.id,
    userId: q.user_id,
    title: q.title,
    text: q.content,
    category: q.category,
    authorName: `${q.first_name || ''} ${q.last_name || ''}`.trim() || q.user_name,
    authorUsername: q.user_name,
    avatar: buildImageUrl(q.avatar_url) || 'https://i.pravatar.cc/150',
    views: q.view_count,
    likes: q.reaction_count,
    liked: !!q.my_reaction,
    myReaction: q.my_reaction || null,
    isFollowing: q.is_following || false,
    createdAtRaw: q.created_at,
  }
}

async function loadQuotes() {
  loading.value = true
  errorMessage.value = ''
  try {
    const res = await apiFetch('/quotes/', {
      params: {
        sort: activeTab.value,
        category: activeCategory.value || undefined,
        perpage: 20,
      }
    })
    quotes.value = (res.data.quotes || []).map(mapQuote)
  } catch (e) {
    errorMessage.value = e?.data?.message || 'Failed to load quotes'
    console.error('Load quotes error:', e)
  } finally {
    loading.value = false
  }
}

async function loadTopQuotes() {
  try {
    const res = await apiFetch('/quotes/top', { params: { limit: 5 } })
    topQuotes.value = (res.data || []).map(q => ({
      id: q.id,
      text: q.content,
      likes: q.reaction_count >= 1000 ? `${(q.reaction_count / 1000).toFixed(1)}K` : q.reaction_count,
      avatar: buildImageUrl(q.avatar_url) || 'https://i.pravatar.cc/150',
    }))
  } catch (e) {
    console.error('Load top quotes error:', e)
  }
}

const filteredQuotes = computed(() => {
  let list = [...quotes.value]

  if (searchQuery.value.trim()) {
    const q = searchQuery.value.toLowerCase()
    list = list.filter(
      quote =>
        quote.title.toLowerCase().includes(q) ||
        quote.text.toLowerCase().includes(q)
    )
  }

  return list
})

async function handleNewQuote(newQuote) {
  try {
    const res = await apiFetch('/quotes/', {
      method: 'POST',
      body: {
        title: newQuote.title,
        content: newQuote.content,
        category: newQuote.category || 'Motivation',
        visibility: newQuote.visibility || 'public',
      }
    })
    quotes.value.unshift(mapQuote(res.data))
  } catch (e) {
    console.error('Create quote error:', e)
  }
  showCreateModal.value = false
}

async function handleRemoveQuote(id) {
  try {
    await apiFetch(`/quotes/${id}`, { method: 'DELETE' })
  } catch (e) {
    console.error('Delete quote error:', e)
  }
  quotes.value = quotes.value.filter(q => q.id !== id)
}

function handleSelectCategory(name) {
  activeCategory.value = activeCategory.value === name ? null : name
}

// reload ស្វ័យប្រវត្តិពេលប្តូរ tab ឬ category
watch([activeTab, activeCategory], () => {
  loadQuotes()
})

onMounted(() => {
  loadQuotes()
  loadTopQuotes()
})
</script>

<template>
  <div class="quote-page">
    <div class="quote-shell">

      <!-- LEFT: main content -->
      <div class="quote-main">

        <!-- Top bar -->
        <div class="quote-topbar">
          <div class="search-box">
            <svg class="search-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
              <circle cx="11" cy="11" r="8"></circle>
              <line x1="21" y1="21" x2="16.65" y2="16.65"></line>
            </svg>
            <input v-model="searchQuery" type="text" placeholder="Search ....." />
          </div>

          <button class="create-quote-btn" @click="showCreateModal = true">
            Create Quote
          </button>
        </div>

        <!-- Tabs -->
        <div class="quote-tabs">
          <button
            class="tab-btn"
            :class="{ active: activeTab === 'popular' }"
            @click="activeTab = 'popular'"
          >
            Popular
          </button>
          <button
            class="tab-btn"
            :class="{ active: activeTab === 'latest' }"
            @click="activeTab = 'latest'"
          >
            The Latest
          </button>

          <div v-if="activeCategory" class="active-category-pill">
            {{ activeCategory }}
            <button class="clear-category" @click="activeCategory = null">✕</button>
          </div>
        </div>

        <!-- States -->
        <div v-if="loading" class="state-box">Loading quotes...</div>
        <div v-else-if="errorMessage" class="state-box">{{ errorMessage }}</div>
        <div v-else-if="filteredQuotes.length === 0" class="state-box">No quotes found</div>

        <!-- Quote list -->
        <div v-else class="quote-list">
          <QuoteCard
            v-for="quote in filteredQuotes"
            :key="quote.id"
            :quote="quote"
            @removed="handleRemoveQuote"
          />
        </div>
      </div>

      <!-- RIGHT: sidebar -->
      <QuoteSidebar
        :top-quotes="topQuotes"
        :categories="categories"
        @select-category="handleSelectCategory"
        @not-interested="() => console.log('not interested')"
        @block-user="() => console.log('blocked')"
        @report-quote="() => console.log('reported')"
      />

    </div>

    <!-- Create Quote Modal -->
    <CreateQuoteModal
      v-if="showCreateModal"
      @close="showCreateModal = false"
      @posted="handleNewQuote"
    />
  </div>
</template>

<style scoped>
.quote-page {
  width: 100%;
  box-sizing: border-box;
}

.quote-shell {
  display: grid;
  grid-template-columns: 1fr 360px;
  gap: 24px;
  align-items: start;
  margin-top: 24px;
}

.quote-main {
  display: flex;
  flex-direction: column;
  gap: 16px;
}

/* Top bar */
.quote-topbar {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 16px;
  background: #ffffff;
  border: 1px solid #eef2f7;
  border-radius: 18px;
  padding: 10px;
  box-shadow: 0 2px 8px rgba(15, 23, 42, 0.04);
}

.search-box {
  display: flex;
  align-items: center;
  background: #f8fafc;
  border: 1.5px solid transparent;
  border-radius: 14px;
  padding: 12px 18px;
  flex: 1;
  max-width: 460px;
  transition: border-color 0.15s ease, background 0.15s ease;
}

.search-icon {
  width: 16px;
  height: 16px;
  color: #94a3b8;
  margin-right: 8px;
  flex-shrink: 0;
}

.search-box input {
  border: none;
  background: transparent;
  outline: none;
  font-size: 14px;
  color: #0f172a;
  width: 100%;
}

.search-box input::placeholder {
  color: #94a3b8;
}

.search-box:focus-within {
  border-color: #2563eb;
  background: #ffffff;
  box-shadow: 0 0 0 4px rgba(37, 99, 235, 0.08);
}

.create-quote-btn {
  display: flex;
  align-items: center;
  gap: 8px;
  background: linear-gradient(135deg, #2563eb, #1d4ed8);
  color: #ffffff;
  border: none;
  border-radius: 14px;
  padding: 13px 26px;
  font-size: 14px;
  font-weight: 700;
  cursor: pointer;
  white-space: nowrap;
  box-shadow: 0 4px 12px rgba(37, 99, 235, 0.3);
  transition: transform 0.15s ease, box-shadow 0.15s ease;
}

.create-quote-btn:hover {
  transform: translateY(-1px);
  box-shadow: 0 6px 16px rgba(37, 99, 235, 0.4);
}

.create-quote-btn:active {
  transform: translateY(0);
}

/* Tabs */
.quote-tabs {
  display: flex;
  align-items: center;
  gap: 10px;
}

.tab-btn {
  background: #f8fafc;
  border: 1px solid #f1f5f9;
  border-radius: 10px;
  padding: 8px 18px;
  font-size: 13px;
  font-weight: 700;
  color: #64748b;
  cursor: pointer;
  transition: all 0.15s ease;
}

.tab-btn.active {
  background: #0f172a;
  border-color: #0f172a;
  color: #ffffff;
}

.active-category-pill {
  display: flex;
  align-items: center;
  gap: 8px;
  background: #eff6ff;
  color: #2563eb;
  border-radius: 10px;
  padding: 8px 14px;
  font-size: 13px;
  font-weight: 700;
  margin-left: auto;
}

.clear-category {
  background: none;
  border: none;
  color: #2563eb;
  cursor: pointer;
  font-size: 12px;
  font-weight: 700;
}

/* Quote list */
.quote-list {
  display: flex;
  flex-direction: column;
  gap: 16px;
}

/* States */
.state-box {
  text-align: center;
  padding: 40px;
  background: #ffffff;
  border-radius: 18px;
  border: 1px solid #f1f5f9;
  color: #64748b;
}

/* Responsive */
@media (max-width: 1024px) {
  .quote-shell {
    grid-template-columns: 1fr;
  }
}
</style>