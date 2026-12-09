<script setup>
import { ref } from 'vue'

// User profile stats data
const userStats = ref({
  username: 'James sok',
  avatar: 'https://i.pravatar.cc/150?img=12',
  level: 'Level 5',
  streak: '12 Days Streak',
  posts: 168,
  groups: 3,
  following: 128,
  followers: 340
})

const { fetchCurrentUser, fetchUserStats, avatarUrl, fullName, stats } = useCurrentUser()

onMounted(() => {
  fetchCurrentUser()
  fetchUserStats()
})

// Feed group options
const feedGroups = ref([
  {
    name: 'Frontend Devs',
    description: 'Discuss modern UI/UX & web tech',
    likes: 1200,
    comments: 150
  },
  {
    name: 'Vue.js Learners',
    description: 'Sharing Vue 3 & Composition API',
    likes: 950,
    comments: 80
  },
  {
    name: 'Go Fiber Backend',
    description: 'Fast & scalable REST APIs with Go',
    likes: 1400,
    comments: 210
  }
])

const selectedGroup = ref(feedGroups.value[0])
const isDropdownOpen = ref(false)
const groupLikes = ref(selectedGroup.value.likes)
const groupComments = ref(selectedGroup.value.comments)

// Function to select a group and update stats
function selectGroup(group) {
  selectedGroup.value = group
  groupLikes.value = group.likes
  groupComments.value = group.comments
  isDropdownOpen.value = false
}

// Top topics data
const topTopics = ref([
  { name: 'WebDevelopment', posts: 234 },
  { name: 'CambodiaTech', posts: 156 },
  { name: 'NuxtJS', posts: 89 },
])

// Function to simulate refreshing topics
function refreshTopics() {
  console.log('Refreshing topics...')
}
</script>

<template>
  <div class="right-sidebar">

    <!-- ===== User Profile Card ===== -->
    <div class="sidebar-card profile-card">
      <div class="profile-header">
        <div class="avatar-wrapper">

          <img :src="avatarUrl()" :alt="userStats.username" class="profile-avatar" />
          <span class="online-indicator"></span>
        </div>
        <div class="profile-meta">
          <div class="username-row">

            <span class="profile-username">{{ fullName() }}</span>

          
          </div>
          <div class="profile-badges">
            <span class="tag level-tag">{{ userStats.level }}</span>
            <span class="tag streak-tag">🔥 {{ userStats.streak }}</span>
          </div>
        </div>
      </div>

      <div class="divider"></div>

      <div class="stats-grid">
        <!-- Posts Stat -->
        <div class="stat-card">
          <div class="stat-icon-box">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
              <path d="M4 19.5A2.5 2.5 0 0 1 6.5 17H20"></path>
              <path d="M6.5 2H20v20H6.5A2.5 2.5 0 0 1 4 19.5v-15A2.5 2.5 0 0 1 6.5 2z"></path>
            </svg>
          </div>
          <div class="stat-info">
            <span class="stat-count">{{ stats.posts }}</span>
            <span class="stat-label">Posts</span>
          </div>
        </div>

        <!-- Groups Stat -->
        <div class="stat-card">
          <div class="stat-icon-box">
            <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" class="lucide lucide-image-icon lucide-image"><rect width="18" height="18" x="3" y="3" rx="2" ry="2"/><circle cx="9" cy="9" r="2"/><path d="m21 15-3.086-3.086a2 2 0 0 0-2.828 0L6 21"/></svg>
          </div>
          <div class="stat-info">
            <span class="stat-count">{{ userStats.groups }}</span>
            <span class="stat-label">Groups</span>
          </div>
        </div>

        <!-- Following Stat -->
        <div class="stat-card">
          <div class="stat-icon-box">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
              <path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"></path>
              <circle cx="9" cy="7" r="4"></circle>
              <path d="M23 21v-2a4 4 0 0 0-3-3.87"></path>
              <path d="M16 3.13a4 4 0 0 1 0 7.75"></path>
            </svg>
          </div>
          <div class="stat-info">
            <span class="stat-count">{{ stats.following }}</span>
            <span class="stat-label">Following</span>
          </div>
        </div>

        <!-- Followers Stat -->
        <div class="stat-card">
          <div class="stat-icon-box">
            <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" class="lucide lucide-user-plus-icon lucide-user-plus"><path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><line x1="19" x2="19" y1="8" y2="14"/><line x1="22" x2="16" y1="11" y2="11"/></svg>
          </div>
          <div class="stat-info">
            <span class="stat-count">{{ stats.followers }}</span>
            <span class="stat-label">Followers</span>
          </div>
        </div>
      </div>
    </div>

    <!-- ===== Select Feed Group Card ===== -->
   
    <div class="sidebar-card">
      <div class="card-header-row">
        <h4 class="card-title">Feed Group</h4>
      </div>

      <div class="custom-dropdown">
        <!-- Selected Box Header -->
        <div class="dropdown-selected" @click="isDropdownOpen = !isDropdownOpen">
          <div class="group-item-content">
            <div class="group-meta">
              <span class="group-name">{{ selectedGroup.name }}</span>
              <span class="group-desc">{{ selectedGroup.description }}</span>
            </div>
          </div>
          <svg class="select-arrow" :class="{ 'rotate': isDropdownOpen }" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
            <polyline points="6 9 12 15 18 9"></polyline>
          </svg>
        </div>

        <!-- Dropdown Menu List -->
        <div class="dropdown-menu" v-if="isDropdownOpen">
          <div 
            v-for="group in feedGroups" 
            :key="group.name" 
            class="dropdown-item"
            :class="{ 'active': selectedGroup.name === group.name }"
            @click="selectGroup(group)"
          >
            <div class="group-meta">
              <span class="group-name">{{ group.name }}</span>
              <span class="group-desc">{{ group.description }}</span>
            </div>
          </div>
        </div>
      </div>

      <div class="group-badges">
        <div class="metric-badge">
          <span>{{ groupLikes }} Likes</span>
        </div>
        <div class="metric-badge">
          <span>{{ groupComments }} Comments</span>
        </div>
      </div>
    </div>

    <!-- ===== Top Topics Card ===== -->
    <div class="sidebar-card">
      <div class="card-header-row">
        <h4 class="card-title">Trending Topics</h4>
        <button class="refresh-btn" @click="refreshTopics" aria-label="Refresh topics" title="Refresh topics">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
            <polyline points="23 4 23 10 17 10"></polyline>
            <path d="M20.49 15a9 9 0 1 1-2.12-9.36L23 10"></path>
          </svg>
        </button>
      </div>

      <div class="topic-list">
        <div v-for="topic in topTopics" :key="topic.name" class="topic-item">
          <div class="topic-left">
            <span class="hash-symbol">#</span>
            <span class="topic-name">{{ topic.name }}</span>
          </div>
          <span class="topic-count">{{ topic.posts }} posts</span>
        </div>
      </div>
    </div>

    <!-- ===== Footer Links Card ===== -->
    <div class="sidebar-card footer-card">
      <a href="#" class="footer-item">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
          <circle cx="12" cy="12" r="10"></circle>
          <path d="M9.09 9a3 3 0 0 1 5.83 1c0 2-3 3-3 3"></path>
          <line x1="12" y1="17" x2="12.01" y2="17"></line>
        </svg>
        <span>Help Center</span>
      </a>
      <a href="#" class="footer-item">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
          <rect x="3" y="11" width="18" height="11" rx="2"></rect>
          <path d="M7 11V7a5 5 0 0 1 10 0v4"></path>
        </svg>
        <span>Privacy & Terms</span>
      </a>
    </div>

  </div>
</template>

<style scoped>


/* Main Sidebar Container */
.right-sidebar {
  display: flex;
  flex-direction: column;
  gap: 16px;
  width: 100%;
  max-width: 320px;
  font-family: inherit;
}

/* Base Sidebar Card Styling */
.sidebar-card {
  background: #ffffff;
  border-radius: 20px;
  padding: 20px;
  border: 1px solid #eef2f7;
  box-shadow: 0 4px 20px -2px rgba(0, 0, 0, 0.03);
  transition: all 0.2s ease;
}

.sidebar-card:hover {
  box-shadow: 0 6px 24px -2px rgba(0, 0, 0, 0.05);
}

/* Profile Card Styling */
.profile-header {
  display: flex;
  align-items: flex-start;
  gap: 14px;
}

.avatar-wrapper {
  position: relative;
  flex-shrink: 0;
}

.profile-avatar {
  width: 52px;
  height: 52px;
  border-radius: 50%;
  object-fit: cover;
  border: 2px solid #ffffff;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
}

.online-indicator {
  position: absolute;
  bottom: 2px;
  right: 2px;
  width: 12px;
  height: 12px;
  background-color: #22c55e;
  border: 2px solid #ffffff;
  border-radius: 50%;
}

.profile-meta {
  flex: 1;
  min-width: 0;
}

.username-row {
  display: flex;
  align-items: center;
  justify-content: space-between;
  margin-bottom: 6px;
}

.profile-username {
  font-size: 16px;
  font-weight: 700;
  color: #0f172a;
  margin: 0;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}

.edit-btn {
  background: #f1f5f9;
  border: none;
  cursor: pointer;
  color: #64748b;
  width: 28px;
  height: 28px;
  border-radius: 8px;
  display: flex;
  align-items: center;
  justify-content: center;
  transition: all 0.2s;
}

.edit-btn:hover {
  background: #e2e8f0;
  color: #2563eb;
}

.edit-btn svg {
  width: 14px;
  height: 14px;
}

.profile-badges {
  display: flex;
  gap: 6px;
  flex-wrap: wrap;
}

.tag {
  font-size: 11px;
  font-weight: 600;
  padding: 3px 8px;
  border-radius: 6px;
}

.level-tag {
  background: #eff6ff;
  color: #2563eb;
}

.streak-tag {
  background: #fff7ed;
  color: #c2410c;
}

.divider {
  height: 1px;
  background: #f1f5f9;
  margin: 16px 0;
}

/* Stats Grid Layout */
.stats-grid {
  display: grid;
  grid-template-columns: repeat(2, 1fr);
  gap: 10px;
}

.stat-card {
  display: flex;
  align-items: center;
  gap: 10px;
  padding: 10px 12px;
  background: #f8fafc;
  border-radius: 12px;
  border: 1px solid #f1f5f9;
  transition: transform 0.15s ease, background 0.15s ease;
}

.stat-card:hover {
  background: #f1f5f9;
  transform: translateY(-1px);
}

.stat-icon-box {
  width: 32px;
  height: 32px;
  border-radius: 8px;
  background: #eff6ff;
  color: #2563eb;
  display: flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
}

.stat-icon-box svg {
  width: 16px;
  height: 16px;
}

.stat-info {
  display: flex;
  flex-direction: column;
}

.stat-count {
  font-size: 14px;
  font-weight: 700;
  color: #0f172a;
  line-height: 1.2;
}

.stat-label {
  font-size: 11px;
  color: #64748b;
  font-weight: 500;
}

/* Card Titles & Headers */
.card-header-row {
  display: flex;
  align-items: center;
  justify-content: space-between;
  margin-bottom: 12px;
}

.card-title {
  font-size: 14px;
  font-weight: 700;
  color: #0f172a;
  margin: 0;
}

/* Select Feed Group Section */
.select-wrapper {
  position: relative;
  margin-bottom: 12px;
}

.group-select {
  width: 100%;
  padding: 10px 36px 10px 14px;
  border: 1px solid #e2e8f0;
  border-radius: 12px;
  font-size: 13px;
  font-weight: 600;
  color: #0f172a;
  background-color: #f8fafc;
  appearance: none;
  cursor: pointer;
  outline: none;
  transition: all 0.2s;
}

.group-select:hover, .group-select:focus {
  border-color: #2563eb;
  background-color: #ffffff;
  box-shadow: 0 0 0 3px rgba(37, 99, 235, 0.1);
}

.select-arrow {
  position: absolute;
  right: 14px;
  top: 50%;
  transform: translateY(-50%);
  width: 16px;
  height: 16px;
  color: #64748b;
  pointer-events: none;
}

.group-badges {
  display: flex;
  gap: 8px;
}

.metric-badge {
  display: flex;
  align-items: center;
  gap: 6px;
  background: #f8fafc;
  border: 1px solid #e2e8f0;
  padding: 6px 12px;
  border-radius: 20px;
  font-size: 12px;
  font-weight: 600;
  color: #475569;
  flex: 1;
  justify-content: center;
}

.metric-dot {
  width: 6px;
  height: 6px;
  border-radius: 50%;
}

.metric-dot.likes {
  background-color: #ef4444;
}

.metric-dot.comments {
  background-color: #2563eb;
}

/* Refresh Button */
.refresh-btn {
  background: #f1f5f9;
  border: none;
  cursor: pointer;
  color: #64748b;
  width: 28px;
  height: 28px;
  border-radius: 8px;
  display: flex;
  align-items: center;
  justify-content: center;
  transition: all 0.2s;
}

.refresh-btn svg {
  width: 14px;
  height: 14px;
}

.refresh-btn:hover {
  background: #e2e8f0;
  color: #2563eb;
  transform: rotate(180deg);
}

/* Top Topics Section */
.topic-list {
  display: flex;
  flex-direction: column;
  gap: 8px;
}

.topic-item {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 10px 12px;
  background: #f8fafc;
  border-radius: 12px;
  border: 1px solid transparent;
  cursor: pointer;
  transition: all 0.15s ease;
}

.topic-item:hover {
  background: #eff6ff;
  border-color: #bfdbfe;
}

.topic-left {
  display: flex;
  align-items: center;
  gap: 6px;
}

.hash-symbol {
  color: #2563eb;
  font-weight: 700;
  font-size: 14px;
}

.topic-name {
  font-size: 13px;
  font-weight: 600;
  color: #334155;
}

.topic-count {
  font-size: 11px;
  color: #64748b;
  background: #e2e8f0;
  padding: 2px 8px;
  border-radius: 6px;
  font-weight: 600;
}

/* Footer Card Section */
.footer-card {
  padding: 12px;
  display: flex;
  flex-direction: column;
  gap: 4px;
}

.footer-item {
  display: flex;
  align-items: center;
  gap: 10px;
  padding: 10px 12px;
  border-radius: 10px;
  font-size: 13px;
  font-weight: 600;
  color: #64748b;
  text-decoration: none;
  transition: all 0.15s ease;
}

.footer-item:hover {
  background: #f8fafc;
  color: #2563eb;
}

.footer-item svg {
  width: 16px;
  height: 16px;
}

/* Custom Dropdown Styling */
.custom-dropdown {
  position: relative;
  margin-bottom: 12px;
}

.dropdown-selected {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 10px 14px;
  border: 1px solid #e2e8f0;
  border-radius: 12px;
  background-color: #f8fafc;
  cursor: pointer;
  transition: all 0.2s;
}

.dropdown-selected:hover {
  border-color: #2563eb;
  background-color: #ffffff;
}

.group-item-content {
  display: flex;
  align-items: center;
  overflow: hidden;
}

.group-meta {
  display: flex;
  flex-direction: column;
  overflow: hidden;
}

.group-name {
  font-size: 13px;
  font-weight: 700;
  color: #0f172a;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}

.group-desc {
  font-size: 11px;
  color: #64748b;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}

.select-arrow {
  width: 16px;
  height: 16px;
  color: #64748b;
  transition: transform 0.2s ease;
  flex-shrink: 0;
}

.select-arrow.rotate {
  transform: rotate(180deg);
}

.dropdown-menu {
  position: absolute;
  top: calc(100% + 6px);
  left: 0;
  right: 0;
  background: #ffffff;
  border: 1px solid #e2e8f0;
  border-radius: 14px;
  box-shadow: 0 10px 25px -5px rgba(0, 0, 0, 0.08);
  z-index: 10;
  display: flex;
  flex-direction: column;
  gap: 4px;
  padding: 6px;
  animation: fadeIn 0.15s ease-out;
}

.dropdown-item {
  display: flex;
  align-items: center;
  padding: 8px 10px;
  border-radius: 10px;
  cursor: pointer;
  transition: background 0.15s ease;
}

.dropdown-item:hover {
  background: #f8fafc;
}

.dropdown-item.active {
  background: #eff6ff;
}

.dropdown-item.active .group-name {
  color: #2563eb;
}

@keyframes fadeIn {
  from {
    opacity: 0;
    transform: translateY(-4px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}
</style>