<script setup>
import LeftMenu from '~/components/common/LeftMenu.vue'

useHead({ title: 'Find Friends' })

const activeTab = ref('suggestion')
const searchQuery = ref('')

// TODO: replace with real API/data later
// Single source of truth — one list, each person has an `isFollowing` flag.
// This matches the existing database field (isFollowing) so no schema change is needed.
const people = ref([
  { id: 1, name: 'Sokha Vann', subtitle: 'UI/UX Design', avatar: '/images/men2.png', isFollowing: false },
  { id: 2, name: 'Dara Code', subtitle: 'Frontend Dev', avatar: '/images/men1.png', isFollowing: false },
  { id: 3, name: 'Lina', subtitle: 'Photographer', avatar: '/images/women2.png', isFollowing: false },
  { id: 4, name: 'Sreynich', subtitle: 'UX Researcher', avatar: '/images/women3.png', isFollowing: false },
  { id: 5, name: 'Vuthy', subtitle: 'Backend Dev', avatar: '/images/men3.png', isFollowing: false },
  { id: 6, name: 'Toch Klin', subtitle: 'Course Creator', avatar: '/images/klin.png', isFollowing: false },
  { id: 7, name: 'Malis', subtitle: 'Content Writer', avatar: '/images/women1.png', isFollowing: false },
  { id: 8, name: 'Sokunthea', subtitle: 'Student', avatar: '/images/men6.png', isFollowing: false },
  { id: 101, name: 'Mr Chea', subtitle: 'Instructor', avatar: '/images/chea.png', isFollowing: true },
  { id: 102, name: 'Sang Visal', subtitle: 'Student', avatar: '/images/visal.png', isFollowing: true },
])

// Tab "suggestion" -> people not yet followed
// Tab "connection"  -> people already followed
const activeList = computed(() =>
  activeTab.value === 'suggestion'
    ? people.value.filter(p => !p.isFollowing)
    : people.value.filter(p => p.isFollowing)
)

const filteredList = computed(() => {
  if (!searchQuery.value.trim()) return activeList.value
  return activeList.value.filter(p =>
    p.name.toLowerCase().includes(searchQuery.value.toLowerCase())
  )
})

function toggleFollow(person) {
  const target = people.value.find(p => p.id === person.id)
  if (target) target.isFollowing = true
}

function dismissPerson(person) {
  if (activeTab.value === 'connection') {
    // Unfollow — flip the flag back instead of deleting the person
    const target = people.value.find(p => p.id === person.id)
    if (target) target.isFollowing = false
  } else {
    // Remove from suggestions entirely
    people.value = people.value.filter(p => p.id !== person.id)
  }
}

function goBack() {
  navigateTo('/feed')
}
</script>

<template>
  <div class="page-wrapper">
    <div class="page-layout">
      <!-- Left Menu stays the same as Feed -->
      <LeftMenu />

      <!-- Main content -->
      <div class="find-friends-panel">
        <div class="panel-header">
          <button class="back-btn" @click="goBack" aria-label="Back">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
              <polyline points="15 18 9 12 15 6"></polyline>
            </svg>
          </button>
          <h1>Find Friends</h1>
          <span class="header-spacer"></span>
        </div>

        <div class="search-box">
          <svg class="search-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
            <circle cx="11" cy="11" r="8"></circle>
            <line x1="21" y1="21" x2="16.65" y2="16.65"></line>
          </svg>
          <input v-model="searchQuery" type="text" placeholder="Find Friends" />
          <button v-if="searchQuery" class="clear-btn" @click="searchQuery = ''" aria-label="Clear">✕</button>
        </div>

        <div class="tabs">
          <button
            class="tab-btn"
            :class="{ active: activeTab === 'suggestion' }"
            @click="activeTab = 'suggestion'"
          >
            Suggestion
          </button>
          <button
            class="tab-btn"
            :class="{ active: activeTab === 'connection' }"
            @click="activeTab = 'connection'"
          >
            Following
          </button>
        </div>

        <div class="people-list">
          <div v-if="!filteredList.length" class="empty-state">
            No people found
          </div>

          <div v-for="person in filteredList" :key="person.id" class="person-row">
            <img :src="person.avatar" :alt="person.name" class="person-avatar" />
            <div class="person-info">
              <strong>{{ person.name }}</strong>
              <span>{{ person.subtitle }}</span>
            </div>

            <button
              v-if="activeTab === 'suggestion'"
              class="add-btn"
              @click="toggleFollow(person)"
            >
              <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                <path d="M16 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"></path>
                <circle cx="8.5" cy="7" r="4"></circle>
                <line x1="20" y1="8" x2="20" y2="14"></line>
                <line x1="17" y1="11" x2="23" y2="11"></line>
              </svg>
              Follow
            </button>
            <button
              v-else
              class="following-btn"
              @click="dismissPerson(person)"
            >
              <span class="label-default">Following</span>
              <span class="label-hover">Unfollow</span>
            </button>

            <button
              v-if="activeTab === 'suggestion'"
              class="dismiss-btn"
              @click="dismissPerson(person)"
              aria-label="Remove"
            >✕</button>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<style scoped>
.page-wrapper {
  max-width: 1280px;
  margin: 0 auto;

}

.page-layout {
  display: flex;
  align-items: flex-start;
  gap: 24px;
}

.find-friends-panel {
  flex: 1;
  background: #fff;
  border: 1px solid #edf2f7;
  border-radius: 24px;
  padding: 28px 32px;
  box-shadow: 0 4px 24px rgba(15, 23, 42, 0.04);
}

.panel-header {
  display: flex;
  align-items: center;
  gap: 12px;
  margin-bottom: 24px;
  padding-bottom: 20px;
  border-bottom: 2px solid #f1f5f9;
}

.panel-header h1 {
  background: linear-gradient(135deg, #1d4ed8, #3b82f6);
  -webkit-background-clip: text;
  -webkit-text-fill-color: transparent;
  background-clip: text;
}

.back-btn {
  width: 36px;
  height: 36px;
  border-radius: 50%;
  border: 0;
  background: #f1f5f9;
  color: #334155;
  cursor: pointer;
  display: flex;
  align-items: center;
  justify-content: center;
}

.back-btn svg {
  width: 18px;
  height: 18px;
}

.back-btn:hover {
  background: #e2e8f0;
}

.panel-header h1 {
  flex: 1;
  text-align: center;
  font-size: 18px;
  font-weight: 800;
  color: #0f172a;
  margin: 0;
}

.header-spacer {
  width: 36px;
}

.search-box {
  display: flex;
  align-items: center;
  background: #f8fafc;
  border: 2px solid transparent;
  border-radius: 16px;
  padding: 12px 16px;
  margin-bottom: 20px;
  transition: all 0.2s ease;
}

.search-box:focus-within {
  border-color: #2563eb;
  background: #fff;
  box-shadow: 0 0 0 4px rgba(37, 99, 235, 0.08);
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

.clear-btn {
  border: 0;
  background: #e2e8f0;
  color: #64748b;
  width: 20px;
  height: 20px;
  border-radius: 50%;
  font-size: 11px;
  cursor: pointer;
  flex-shrink: 0;
}
.tabs {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 8px;
  margin-bottom: 20px;
  background: #f8fafc;
  padding: 6px;
  border-radius: 16px;
}

.tab-btn {
  border: 0;
  background: transparent;
  padding: 12px 0;
  border-radius: 12px;
  font-size: 14px;
  font-weight: 700;
  color: #94a3b8;
  cursor: pointer;
  transition: all 0.2s ease;
}

.tab-btn.active {
  background: linear-gradient(135deg, #2563eb, #3b82f6);
  color: #fff;
  box-shadow: 0 4px 12px rgba(37, 99, 235, 0.25);
}

.people-list {
  display: flex;
  flex-direction: column;
}
.person-row {
  display: flex;
  align-items: center;
  gap: 14px;
  padding: 16px 12px;
  border-radius: 14px;
  border-bottom: 1px solid #f8fafc;
  transition: all 0.2s ease;
}

.person-row:hover {
  background: #f8fafc;
  transform: translateX(4px);
}

.person-row:last-child {
  border-bottom: 0;
}

.person-avatar {
  width: 52px;
  height: 52px;
  border-radius: 50%;
  object-fit: cover;
  flex-shrink: 0;
  padding: 2px;
  border: 2px solid #dbeafe;
}

.person-info {
  flex: 1;
  min-width: 0;
  display: flex;
  flex-direction: column;
}

.person-info strong {
  font-size: 14px;
  color: #0f172a;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.person-info span {
  font-size: 12px;
  color: #94a3b8;
}

.add-btn {
  display: flex;
  align-items: center;
  gap: 6px;
  border: 0;
  border-radius: 12px;
  background: linear-gradient(135deg, #2563eb, #3b82f6);
  color: #fff;
  font-size: 13px;
  font-weight: 700;
  padding: 10px 18px;
  cursor: pointer;
  white-space: nowrap;
  box-shadow: 0 3px 10px rgba(37, 99, 235, 0.25);
  transition: all 0.2s ease;
}

.add-btn:hover {
  transform: translateY(-1px);
  box-shadow: 0 5px 14px rgba(37, 99, 235, 0.35);
}
.add-btn svg {
  width: 14px;
  height: 14px;
}

.add-btn:hover {
  background: #eff6ff;
  border-color: #2563eb;
  color: #2563eb;
}

.following-btn {
  position: relative;
  border: 2px solid #e2e8f0;
  border-radius: 12px;
  background: #f8fafc;
  font-size: 13px;
  font-weight: 700;
  padding: 10px 18px;
  cursor: pointer;
  white-space: nowrap;
  min-width: 108px;
  transition: all 0.2s ease;
}

.following-btn .label-hover {
  display: none;
}

.following-btn .label-default {
  display: inline;
  color: #475569;
}
.following-btn:hover {
  background: #fef2f2;
  border-color: #fecaca;
}

.following-btn:hover .label-default {
  display: none;
}

.following-btn:hover .label-hover {
  display: inline;
  color: #dc2626;
}

.dismiss-btn {
  width: 26px;
  height: 26px;
  border-radius: 50%;
  border: 0;
  background: transparent;
  color: #94a3b8;
  font-size: 12px;
  cursor: pointer;
  flex-shrink: 0;
}

.dismiss-btn:hover {
  background: #fee2e2;
  color: #dc2626;
}

.empty-state {
  text-align: center;
  padding: 40px 0;
  color: #94a3b8;
  font-size: 14px;
}

@media (max-width: 900px) {
  .page-layout {
    flex-direction: column;
  }
  .find-friends-panel {
    max-width: 100%;
  }
}
</style>