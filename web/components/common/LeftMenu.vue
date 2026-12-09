<script setup>
import { ref, computed } from 'vue'

const menuItems = ref([
  { name: 'New Feed', icon: 'newFeed', route: '/feed' },
  { name: 'Popular', icon: 'popular', route: '/feed?filter=popular' },
  { name: 'Following', icon: 'following', route: '/feed?filter=following' },
  { name: 'Find Friends', icon: 'findFriends', route: '/find-friends' },
  { name: 'Saved Posts', icon: 'saved', route: '/feed?filter=saved' },
])
// Groups list (sample data)
const myGroups = ref([
  { name: 'Frontend Devs ', avatar: '/images/frontend.png' },
  { name: 'Vue.js Learners', avatar: '/images/vue.png' },
  { name: 'Go Fiber Backend', avatar: '/images/go.png' },
])

// Toggle expand/collapse state
const isGroupExpanded = ref(false)

const bottomItems = ref([
  { name: 'Group Join', icon: 'groupJoin' },

])

const route = useRoute()

const activeItem = computed(() => {
  if (route.path === '/feed' && route.query.filter === 'following') {
    return 'Following'
  }
 if (route.path === '/feed' && route.query.filter === 'saved') {
    return 'Saved Posts'
  }
  if (route.path === '/feed' && route.query.filter === 'popular') {
    return 'Popular'
  }
  if (route.path === '/feed' && !route.query.filter) {
    return 'New Feed'
  }
  const matched = menuItems.value.find(item => item.route === route.path)
  return matched ? matched.name : ''
})

function handleMenuClick(item) {
  navigateTo(item.route)
}

// Toggle function សម្រាប់ My Group
function toggleGroup() {
  isGroupExpanded.value = !isGroupExpanded.value
}
</script>

<template>
  <div class="left-menu">
    <nav class="menu-nav">
      <!-- Main section -->
      <div
        v-for="item in menuItems"
        :key="item.name"
        class="menu-item"
        :class="{ active: activeItem === item.name }"
        @click="handleMenuClick(item)"
      >
          <span class="menu-icon">
          <svg v-if="item.icon === 'newFeed'" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
            <path d="M4 19.5A2.5 2.5 0 0 1 6.5 17H20"></path>
            <path d="M6.5 2H20v20H6.5A2.5 2.5 0 0 1 4 19.5v-15A2.5 2.5 0 0 1 6.5 2z"></path>
          </svg>
          <svg v-else-if="item.icon === 'popular'" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
            <polygon points="12 2 15.09 8.26 22 9.27 17 14.14 18.18 21.02 12 17.77 5.82 21.02 7 14.14 2 9.27 8.91 8.26 12 2"></polygon>
          </svg>
          <svg v-else-if="item.icon === 'following'" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
            <path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"></path>
            <circle cx="9" cy="7" r="4"></circle>
            <path d="M23 21v-2a4 4 0 0 0-3-3.87"></path>
            <path d="M16 3.13a4 4 0 0 1 0 7.75"></path>
          </svg>
          <svg v-else-if="item.icon === 'findFriends'" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
            <circle cx="10" cy="8" r="4"></circle>
            <path d="M2 21v-2a6 6 0 0 1 6-6h1"></path>
            <circle cx="17" cy="17" r="3"></circle>
            <line x1="21" y1="21" x2="19.5" y2="19.5"></line>
        </svg>
          <svg v-else-if="item.icon === 'saved'" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
            <path d="M19 21l-7-5-7 5V5a2 2 0 0 1 2-2h10a2 2 0 0 1 2 2z"></path>
          </svg>
          
        </span>
        <span class="menu-text">{{ item.name }}</span>
      </div>

      <div class="menu-divider"></div>

      <!-- ➕ My Group — expandable dropdown -->
      <div
  class="menu-item"
  :class="{ active: isGroupExpanded }"
  @click="toggleGroup"
>
        <span class="menu-icon">
          <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" class="lucide lucide-image-icon lucide-image"><rect width="18" height="18" x="3" y="3" rx="2" ry="2"/><circle cx="9" cy="9" r="2"/><path d="m21 15-3.086-3.086a2 2 0 0 0-2.828 0L6 21"/></svg>
        </span>
        <span class="menu-text">My Group</span>
        <svg
          class="chevron-icon"
          :class="{ rotated: isGroupExpanded }"
          viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"
        >
          <polyline points="6 9 12 15 18 9"></polyline>
        </svg>
      </div>

      <!-- Sub-list groups isGroupExpanded = true -->
      <div v-if="isGroupExpanded" class="sub-group-list">
        <div
          v-for="group in myGroups"
          :key="group.name"
          class="sub-group-item"
        >
          <img :src="group.avatar" :alt="group.name" class="sub-group-avatar" />
          <span class="sub-group-name">{{ group.name }}</span>
        </div>
       
        <div v-if="myGroups.length === 0" class="sub-group-empty">
          You haven't joined any group yet
        </div>

        <div v-if="myGroups.length > 3" class="see-all-link">
          See all groups
        </div>
      </div>

      <div class="menu-divider"></div>

      <!-- Bottom section -->
      <div
        v-for="item in bottomItems"
        :key="item.name"
        class="menu-item"
        :class="{ active: route.path === '/group-join' }"
        @click="navigateTo('/group-join')"
      >
        <span class="menu-icon">
          <svg v-if="item.icon === 'groupJoin'" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
            <path d="M16 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"></path>
            <circle cx="8.5" cy="7" r="4"></circle>
            <line x1="20" y1="8" x2="20" y2="14"></line>
            <line x1="17" y1="11" x2="23" y2="11"></line>
          </svg>
          <svg v-else-if="item.icon === 'settings'" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
            <circle cx="12" cy="12" r="3"></circle>
            <path d="M19.4 15a1.65 1.65 0 0 0 .33 1.82l.06.06a2 2 0 1 1-2.83 2.83l-.06-.06a1.65 1.65 0 0 0-1.82-.33 1.65 1.65 0 0 0-1 1.51V21a2 2 0 0 1-4 0v-.09A1.65 1.65 0 0 0 9 19.4a1.65 1.65 0 0 0-1.82.33l-.06.06a2 2 0 1 1-2.83-2.83l.06-.06a1.65 1.65 0 0 0 .33-1.82 1.65 1.65 0 0 0-1.51-1H3a2 2 0 0 1 0-4h.09A1.65 1.65 0 0 0 4.6 9a1.65 1.65 0 0 0-.33-1.82l-.06-.06a2 2 0 1 1 2.83-2.83l.06.06a1.65 1.65 0 0 0 1.82.33H9a1.65 1.65 0 0 0 1-1.51V3a2 2 0 0 1 4 0v.09a1.65 1.65 0 0 0 1 1.51 1.65 1.65 0 0 0 1.82-.33l.06-.06a2 2 0 1 1 2.83 2.83l-.06.06a1.65 1.65 0 0 0-.33 1.82V9a1.65 1.65 0 0 0 1.51 1H21a2 2 0 0 1 0 4h-.09a1.65 1.65 0 0 0-1.51 1z"></path>
          </svg>
          <svg v-else-if="item.icon === 'help'" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
            <circle cx="12" cy="12" r="10"></circle>
            <path d="M9.09 9a3 3 0 0 1 5.83 1c0 2-3 3-3 3"></path>
            <line x1="12" y1="17" x2="12.01" y2="17"></line>
          </svg>
        </span>
        <span class="menu-text">{{ item.name }}</span>
      </div>
    </nav>
  </div>
</template>

<style scoped>
.left-menu {
  width: 260px;
  background: #ffffff;
  border-radius: 20px;
  padding: 16px;
  border: 1px solid #edf2f7;
  box-shadow: 0 2px 4px rgba(0, 0, 0, 0.02);
  height: fit-content;
}

.menu-nav {
  display: flex;
  flex-direction: column;
  gap: 4px;
}

.menu-item {
  display: flex;
  align-items: center;
  gap: 14px;
  padding: 12px 14px;
  border-radius: 12px;
  color: #334155;
  font-size: 15px;
  font-weight: 600;
  transition: all 0.15s ease;
  cursor: pointer;
  user-select: none;
}

.menu-item:hover {
  background: #f8fafc;
}

.menu-item.active {
  background: #eef4ff;
  color: #2563eb;
}

.menu-icon {
  width: 20px;
  height: 20px;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
}

.menu-icon svg {
  width: 20px;
  height: 20px;
}

.menu-text {
  flex: 1;
}

.chevron-icon {
  width: 16px;
  height: 16px;
  color: #94a3b8;
  transition: transform 0.2s ease;
}

/* ➕ បង្វិល chevron ពេល expand */
.chevron-icon.rotated {
  transform: rotate(180deg);
}

.menu-divider {
  height: 1px;
  background: #f1f5f9;
  margin: 10px 4px;
}

/* ➕ Sub-list styles */
.sub-group-list {
  display: flex;
  flex-direction: column;
  gap: 2px;
  padding-left: 10px;
  margin-bottom: 4px;
}

.sub-group-item {
  display: flex;
  align-items: center;
  gap: 10px;
  padding: 8px 14px;
  border-radius: 10px;
  cursor: pointer;
  transition: background 0.15s ease;
}

.sub-group-item:hover {
  background: #f8fafc;
}

.sub-group-avatar {
  width: 26px;
  height: 26px;
  border-radius: 50%;
  object-fit: cover;
  flex-shrink: 0;
}

.sub-group-name {
  font-size: 13px;
  font-weight: 500;
  color: #475569;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}

.sub-group-empty {
  font-size: 13px;
  color: #94a3b8;
  padding: 8px 14px;
  font-style: italic;
}

.see-all-link {
  font-size: 13px;
  font-weight: 600;
  color: #2563eb;
  padding: 8px 14px;
  cursor: pointer;
}

.see-all-link:hover {
  text-decoration: underline;
}
</style>