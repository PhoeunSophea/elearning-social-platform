<script setup>
import { ref, computed, onMounted, onUnmounted } from 'vue'
import { notificationTabs } from '~/data/notifications'
import { notificationData as mockNotificationData } from '~/data/notifications'

const searchQuery = ref('')
const route = useRoute()

// ➕ Search dropdown
const { apiFetch: searchApiFetch } = useApi('web')
const showSearchResults = ref(false)
const searchLoading = ref(false)
const searchUsers = ref([])
const searchBoxRef = ref(null)
let searchDebounce = null

function buildAvatarUrl(path) {
  if (!path) return null
  const config = useRuntimeConfig()
  if (path.startsWith('http')) return path
  return `${config.public.apiBase}${path}`
}

watch(searchQuery, (val) => {
  clearTimeout(searchDebounce)
  const q = val.trim()

  if (!q) {
    searchUsers.value = []
    showSearchResults.value = false
    return
  }

  showSearchResults.value = true
  searchDebounce = setTimeout(() => runSearch(q), 300)
})

async function runSearch(q) {
  const cleanQuery = q.startsWith('#') ? q.slice(1) : q
  if (!cleanQuery) {
    searchUsers.value = []
    return
  }
  searchLoading.value = true
  try {
    const res = await searchApiFetch(`/users/?q=${encodeURIComponent(cleanQuery)}&paging_options[perpage]=6`)
    searchUsers.value = res?.data?.users || []
  } catch (err) {
    console.error('search failed:', err)
    searchUsers.value = []
  } finally {
    searchLoading.value = false
  }
}

function goToUserProfile(user) {
  showSearchResults.value = false
  searchQuery.value = ''
  if (currentUser.value?.id === user.id) {
    navigateTo('/profile')
  } else {
    navigateTo(`/profile/${user.id}`)
  }
}

function goToSearchHashtag() {
  const tag = searchQuery.value.trim().replace(/^#/, '')
  if (!tag) return
  showSearchResults.value = false
  searchQuery.value = ''
  navigateTo(`/hashtag/${encodeURIComponent(tag)}`)
}

// menu items exactly like reference UI
const navItems = [
  { name: 'Feed', route: '/feed' },
  { name: 'Courses', route: '/courses' },
  { name: 'Games', route: '/games' },
  { name: 'Articles', route: '/articles' },
  { name: 'My Learning', route: '/my-learning' },
  { name: 'Quote', route: '/quote' },
  { name: 'Music', route: '/music' },
  { name: 'Contact', route: '/contact' },
]

function isActive(itemRoute) {
  return route.path === itemRoute
}

const { fetchCurrentUser, avatarUrl, user: currentUser } = useCurrentUser()
const { logout } = useAuth()

const profileMenuRef = ref(null)
const notificationMenuRef = ref(null)
const showNotifications = ref(false)
const notificationTab = ref('feed')

const {
  newNotifications: realNewNotifications,
  earlierNotifications: realEarlierNotifications,
  unreadCount,
  fetchNotifications,
  markRead,
  followBack,
  deleteNotification, 
} = useNotifications()

// Feed tab ប្រើ real API, Article/Course នៅតែប្រើ mock (មិនទាន់មាន backend)
const newNotifications = computed(() =>
  notificationTab.value === 'feed'
    ? realNewNotifications.value
    : mockNotificationData[notificationTab.value].filter(item => item.isNew)
)
const earlierNotifications = computed(() =>
  notificationTab.value === 'feed'
    ? realEarlierNotifications.value
    : mockNotificationData[notificationTab.value].filter(item => !item.isNew)
)

onMounted(() => {
  fetchCurrentUser()
  fetchNotifications()
  document.addEventListener('click', handleOutsideClick)
})


onUnmounted(() => {
  document.removeEventListener('click', handleOutsideClick)
})

function handleFollowBack(item) {
  followBack(item)
}

const openMenuId = ref(null)

function toggleItemMenu(id) {
  openMenuId.value = openMenuId.value === id ? null : id
}

function handleDelete(item) {
  openMenuId.value = null
  if (notificationTab.value === 'feed') {
    deleteNotification(item.id)
  }
}

function handleOutsideClick(e) {
  if (profileMenuRef.value && !profileMenuRef.value.contains(e.target)) {
    showProfileMenu.value = false
  }
  if (notificationMenuRef.value && !notificationMenuRef.value.contains(e.target)) {
    showNotifications.value = false
  }
  if (searchBoxRef.value && !searchBoxRef.value.contains(e.target)) {
    showSearchResults.value = false
  }
}

function toggleNotifications() {
  showNotifications.value = !showNotifications.value
  showProfileMenu.value = false
  if (showNotifications.value && notificationTab.value === 'feed') {
    fetchNotifications()
  }
}


function handleNotificationClick(item) {
  if (notificationTab.value !== 'feed') return

  if (item.isNew) {
    markRead(item.id)
  }

  showNotifications.value = false 

  if (item.type === 'follow') {
    navigateTo(`/profile/${item.actorId}`)
  } else if (item.postId) {
    navigateTo(`/feed?post=${item.postId}`)
    
  }
}

//  Profile dropdown state
const showProfileMenu = ref(false)

function toggleProfileMenu() {
  showProfileMenu.value = !showProfileMenu.value
  showNotifications.value = false
}

function closeProfileMenu() {
  showProfileMenu.value = false
}

function goToProfile() {
  closeProfileMenu()
  navigateTo('/profile')
}

function handleLogout() {
  closeProfileMenu()
  logout()   
}

</script>

<template>
  <header class="feed-navbar">
    <div class="navbar-wrapper">
      
      <!--  Left Logo -->
      <div class="logo-section">
        <NuxtLink to="/" class="logo-link">
          <img :src="'/images/logo.png'" alt="Logo" class="brand-logo" />
          <span class="brand-copy">
            <span class="brand-title">E-Learning</span>
            <span class="brand-subtitle">Social Platform</span>
          </span>
        </NuxtLink>
      </div>

      <!--  Center Navigation Links -->
      <nav class="nav-links">
        <NuxtLink
          v-for="item in navItems"
          :key="item.name"
          :to="item.route"
          :class="['nav-item', { active: isActive(item.route) }]"
        >
          {{ item.name }}
        </NuxtLink>
      </nav>

      <!-- Right Section -->
      <div class="right-section">
                <div class="search-box-wrapper" ref="searchBoxRef">
          <div class="search-box">
            <svg class="search-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
              <circle cx="11" cy="11" r="8"></circle>
              <line x1="21" y1="21" x2="16.65" y2="16.65"></line>
            </svg>
            <input
              v-model="searchQuery"
              type="text"
              placeholder="Search"
              @focus="searchQuery.trim() && (showSearchResults = true)"
              @keyup.enter="searchQuery.trim().startsWith('#') ? goToSearchHashtag() : null"
            />
          </div>

          <div v-if="showSearchResults" class="search-dropdown">
            <div v-if="searchQuery.trim().startsWith('#')" class="search-hashtag-row" @click="goToSearchHashtag">
              <span class="search-hashtag-icon">#</span>
              <span>Search for <strong>{{ searchQuery }}</strong></span>
            </div>

            <div v-if="searchLoading" class="search-state">Searching...</div>

            <template v-else>
              <button
                v-for="u in searchUsers"
                :key="u.id"
                type="button"
                class="search-result-item"
                @click="goToUserProfile(u)"
              >
                <img
                  :src="buildAvatarUrl(u.avatar_url) || 'https://i.pravatar.cc/150'"
                  :alt="u.user_name"
                  class="search-result-avatar"
                />
                <span class="search-result-info">
                  <strong>{{ `${u.first_name || ''} ${u.last_name || ''}`.trim() || u.user_name }}</strong>
                  <small>@{{ u.user_name }}</small>
                </span>
              </button>

              <div v-if="!searchLoading && searchUsers.length === 0 && !searchQuery.trim().startsWith('#')" class="search-state">
                No results found
              </div>
            </template>
          </div>
        </div>

         <button class="icon-btn" aria-label="Messages">
          <svg class="nav-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
            <path d="M21 15a2 2 0 0 1-2 2H7l-4 4V5a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2z"></path>
          </svg>
        </button>

        <div class="notification-menu-wrapper" ref="notificationMenuRef">
          <button
            class="icon-btn notification-trigger"
            :class="{ active: showNotifications }"
            aria-label="Notifications"
            @click="toggleNotifications"
          >
            <svg class="bell-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
              <path d="M18 8A6 6 0 0 0 6 8c0 7-3 9-3 9h18s-3-2-3-9"></path>
              <path d="M13.73 21a2 2 0 0 1-3.46 0"></path>
            </svg>
            <span v-if="unreadCount > 0" class="notification-dot"></span>
          </button>

          <div v-if="showNotifications" class="notification-dropdown">
            <div class="notification-heading">
              <h3>Notifications</h3>
              <button type="button" class="more-btn" aria-label="More notification options">•••</button>
            </div>

            <div class="notification-tabs">
              <button
                v-for="tab in notificationTabs"
                :key="tab.key"
                type="button"
                class="notification-tab"
                :class="{ active: notificationTab === tab.key }"
                @click="notificationTab = tab.key"
              >
                {{ tab.label }}
              </button>
            </div>

            <div class="notification-section-title">
              <span>New</span>
              <button type="button">{{ newNotifications.length }} new</button>
            </div>

            <button v-for="item in newNotifications" :key="`${notificationTab}-${item.name}-${item.text}`" type="button" class="notification-item is-new"  @click="handleNotificationClick(item)">
              <span class="notification-avatar" :class="`tone-${item.tone}`">
               <img
                  v-if="item.avatarImg && !item.avatarError"
                  :src="item.avatarImg"
                  :alt="item.name"
                  class="avatar-img"
                  @error="item.avatarError = true"
                />
                <template v-else>{{ item.avatar }}</template>
                <span class="notification-type-badge">{{ item.icon }}</span>
              </span>
              <span class="notification-copy">
                <strong>{{ item.name }}</strong>
                <span>{{ item.text }}</span>
                <small>{{ item.time }}</small>
                <button
                  v-if="item.type === 'follow' && notificationTab === 'feed'"
                  type="button"
                  class="follow-back-btn"
                  :class="{ following: item.isFollowing }"
                  @click.stop="handleFollowBack(item)"
                >
                  {{ item.isFollowing ? 'Following' : 'Follow Back' }}
                </button>
              </span>
                <span class="notification-menu-wrapper-item">
                <span
                  type="button"
                  class="notification-menu-btn"
                  @click.stop="toggleItemMenu(item.id)"
                >⋮</span>
                <div v-if="openMenuId === item.id" class="item-dropdown" @click.stop>
                  <button type="button" class="item-dropdown-option" @click="handleDelete(item)">
                    Delete notification
                  </button>
                </div>
              </span>
            </button>

            <div class="notification-section-title earlier-title">
              <span>Earlier</span>
              <button type="button">See all</button>
            </div>

           <button v-for="item in earlierNotifications" :key="`${notificationTab}-${item.name}-${item.text}`" type="button" class="notification-item">
            <span class="notification-avatar" :class="`tone-${item.tone}`">
              <img v-if="item.avatarImg" :src="item.avatarImg" :alt="item.name" class="avatar-img" />
              <template v-else>{{ item.avatar }}</template>
              <span class="notification-type-badge">{{ item.icon }}</span>
            </span>
            <span class="notification-copy">
              <strong>{{ item.name }}</strong>
              <span>{{ item.text }}</span>
              <small>{{ item.time }}</small>

              <button
                v-if="item.type === 'follow' && notificationTab === 'feed'"
                type="button"
                class="follow-back-btn"
                :class="{ following: item.isFollowing }"
                @click.stop="handleFollowBack(item)"
              >
                {{ item.isFollowing ? 'Following' : 'Follow Back' }}
              </button>

            </span>
              <span class="notification-menu-wrapper-item">
                <span
                  type="button"
                  class="notification-menu-btn"
                  @click.stop="toggleItemMenu(item.id)"
                >⋮</span>
                <div v-if="openMenuId === item.id" class="item-dropdown" @click.stop>
                  <button type="button" class="item-dropdown-option" @click="handleDelete(item)">
                    Delete notification
                  </button>
                </div>
              </span>
       
          </button>

            <button type="button" class="previous-notifications-btn">See previous notifications</button>
          </div>
        </div>


        <div class="profile-menu-wrapper" ref="profileMenuRef">
          <div class="profile-menu" @click="toggleProfileMenu">
            <div class="avatar-ring">
              <img :src="avatarUrl()" alt="User Avatar" class="user-avatar" />
            </div>
            <svg class="arrow-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
              <polyline points="6 9 12 15 18 9"></polyline>
            </svg>
          </div>

          <div v-if="showProfileMenu" class="profile-dropdown">
            <button class="profile-dropdown-item" @click="goToProfile">
              <svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                <path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"/>
                <circle cx="12" cy="7" r="4"/>
              </svg>
              Profile
            </button>
            <button class="profile-dropdown-item logout" @click="handleLogout">
              <svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                <path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4"/>
                <polyline points="16 17 21 12 16 7"/>
                <line x1="21" y1="12" x2="9" y2="12"/>
              </svg>
              Logout
            </button>
          </div>
        </div>

      </div>

    </div>
  </header>
</template>

<style scoped>
.feed-navbar {
  background-color: #ffffff;
  border-bottom: 1px solid #f1f5f9;
  position: sticky;
  top: 0;
  z-index: 100;
  padding: 12px 32px;
}

.navbar-wrapper {
  max-width: 1280px;
  margin: 0 auto;
  display: flex;
  align-items: center;
  justify-content: space-between;
}

/* Logo Setup */
.logo-link {
  display: flex;
  align-items: center;
  gap: 8px;
  text-decoration: none;
  flex-shrink: 0;
}

.brand-logo {
  height: 40px;
  width: auto;
  object-fit: contain;
  flex-shrink: 0;
}

.brand-copy {
  display: flex;
  flex-direction: column;
  flex-shrink: 0;
  white-space: nowrap;
}

.brand-title {
  color: #2F74CC;
  font-size: 17px;
  font-weight: 700;
  line-height: 1.1;
}

.brand-subtitle {
  color: #6b7280;
  font-size: 11px;
  font-weight: 500;
  line-height: 1.1;
}

.logo-text {
  font-size: 18px;
  font-weight: 800;
  color: #0f172a;
  letter-spacing: 0.5px;
}

/* Nav Links Styling */
.nav-links {
  display: flex;
  align-items: center;
  gap: 36px;
}

.nav-item {
  text-decoration: none;
  color: #64748b;
  font-size: 14px;
  font-weight: 600;
  padding: 6px 0;
  position: relative;
  transition: color 0.15s ease;
}

.nav-item:hover {
  color: #0f172a;
}

.nav-item.active {
  color: #0f172a;
  font-weight: 700;
}

/* Active Indicator Line */
.nav-item.active::after {
  content: '';
  position: absolute;
  bottom: -12px;
  left: 0;
  right: 0;
  height: 2.5px;
  background-color: #1e293b;
  border-radius: 2px;
}

/* Right Section */
.right-section {
  display: flex;
  align-items: center;
  gap: 18px;
}

.search-box {
  display: flex;
  align-items: center;
  background-color: #ffffff;
  border: 1.5px solid #cbd5e1;
  border-radius: 20px;
  padding: 8px 16px;
  width: 210px;
  transition: border-color 0.15s ease, box-shadow 0.15s ease;
}

.search-box:hover {
  border-color: #94a3b8;
}

.search-box:focus-within {
  border-color: #2563eb;
  box-shadow: 0 0 0 3px rgba(37, 99, 235, 0.12);
}

.search-box:focus-within .search-icon {
  color: #2563eb;
}
.search-box-wrapper {
  position: relative;
}

.search-box {
  display: flex;
  align-items: center;
  background-color: #f1f5f9;
  border-radius: 20px;
  padding: 8px 16px;
  width: 210px;
}

.search-dropdown {
  position: absolute;
  top: 42px;
  left: 0;
  width: 320px;
  max-height: 400px;
  overflow-y: auto;
  background: #fff;
  border: 1px solid #e2e8f0;
  border-radius: 14px;
  box-shadow: 0 12px 28px rgba(15, 23, 42, 0.15);
  z-index: 250;
  padding: 8px;
  box-sizing: border-box;
}

.search-hashtag-row {
  display: flex;
  align-items: center;
  gap: 10px;
  padding: 10px;
  border-radius: 10px;
  cursor: pointer;
  font-size: 13px;
  color: #334155;
}

.search-hashtag-row:hover {
  background: #f8fafc;
}

.search-hashtag-icon {
  width: 32px;
  height: 32px;
  flex-shrink: 0;
  display: flex;
  align-items: center;
  justify-content: center;
  background: #eff6ff;
  color: #2563eb;
  border-radius: 50%;
  font-weight: 800;
}

.search-result-item {
  display: flex;
  align-items: center;
  gap: 10px;
  width: 100%;
  padding: 8px 10px;
  border: none;
  background: none;
  border-radius: 10px;
  cursor: pointer;
  text-align: left;
}

.search-result-item:hover {
  background: #f8fafc;
}

.search-result-avatar {
  width: 36px;
  height: 36px;
  border-radius: 50%;
  object-fit: cover;
  flex-shrink: 0;
}

.search-result-info {
  display: flex;
  flex-direction: column;
  min-width: 0;
}

.search-result-info strong {
  font-size: 13px;
  color: #0f172a;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.search-result-info small {
  font-size: 11px;
  color: #94a3b8;
}

.search-state {
  text-align: center;
  padding: 16px;
  font-size: 13px;
  color: #94a3b8;
}

.search-icon {
  width: 15px;
  height: 15px;
  color: #94a3b8;
  margin-right: 8px;
  flex-shrink: 0;
}

.search-box input {
  border: none;
  background: transparent;
  outline: none;
  font-size: 13px;
  color: #0f172a;
  width: 100%;
}

.search-box input::placeholder {
  color: #94a3b8;
}

.icon-btn {
  background: transparent;
  border: none;
  cursor: pointer;
  padding: 6px;
  display: flex;
  align-items: center;
  color: #475569;
}
.icon-btn svg {
  cursor: pointer;
  pointer-events: none;
}

.bell-icon {
  width: 20px;
  height: 20px;
}

.nav-icon {
  width: 20px;
  height: 20px;
}

.notification-menu-wrapper {
  position: relative;
}

.notification-trigger {
  position: relative;
}

.notification-trigger.active {
  color: #2563eb;
}

.notification-dot {
  position: absolute;
  top: 4px;
  right: 4px;
  width: 7px;
  height: 7px;
  border: 1.5px solid #fff;
  border-radius: 50%;
  background: #ef4444;
}

.notification-dropdown {
  position: absolute;
  top: 44px;
  right: -75px; 
  width: 480px;
  max-height: calc(100vh - 100px);
  overflow-y: auto;
  padding: 16px;
  border: 1px solid #e2e8f0;
  border-radius: 16px;
  background: #fff;
  box-shadow: 0 16px 36px rgba(15, 23, 42, 0.16);
  z-index: 200;
  box-sizing: border-box;
}

.notification-heading,
.notification-section-title {
  display: flex;
  align-items: center;
  justify-content: space-between;
}

.notification-heading {
  margin-bottom: 14px;
}

.notification-heading h3 {
  margin: 0;
  font-size: 17px;
  color: #0f172a;
}

.more-btn,
.notification-section-title button {
  border: 0;
  background: #eff6ff;
  color: #2563eb;
  font-size: 12px;
  font-weight: 700;
  cursor: pointer;
  padding: 3px 10px;
  border-radius: 999px;
}

.notification-section-title .earlier-title button {
  background: transparent;
  padding: 0;
}

.notification-tabs {
  display: grid;
  grid-template-columns: repeat(3, 1fr);
  gap: 8px;
  padding-bottom: 12px;
  border-bottom: 1px solid #e2e8f0;
}

.notification-tab {
  border: 1px solid #cbd5e1;
  border-radius: 9px;
  padding: 8px 6px;
  background: #fff;
  color: #475569;
  font-weight: 700;
  font-size: 13px;
  cursor: pointer;
}

.notification-tab.active {
  border-color: #2563eb;
  background: #eff6ff;
  color: #1d4ed8;
}

.notification-section-title {
  padding: 12px 2px 8px;
  color: #0f172a;
  font-size: 14px;
  font-weight: 800;
}

.notification-item {
  display: flex;
  width: 100%;
  align-items: flex-start;
  gap: 10px;
  padding: 12px 8px;
  border: 0;
  border-bottom: 1px solid #f1f5f9;
  border-radius: 10px;
  background: transparent;
  color: #334155;
  text-align: left;
  cursor: pointer;
}

.notification-item.is-new {
  position: relative;
}

.notification-item.is-new::before {
  content: '';
  position: absolute;
  left: 0;
  top: 50%;
  transform: translateY(-50%);
  width: 6px;
  height: 6px;
  border-radius: 50%;
  background: #2563eb;
}

.notification-item.is-new {
  padding-left: 16px;
}


.notification-item:hover {
  background: #f8fafc;
}

.notification-avatar {
  display: flex;
  width: 38px;
  height: 38px;
  flex-shrink: 0;
  align-items: center;
  justify-content: center;
  border-radius: 50%;
  background: #dbeafe;
  color: #1d4ed8;
  font-size: 11px;
  font-weight: 800;
  position: relative;
  margin-top: 2px;
}
.avatar-img {
  width: 100%;
  height: 100%;
  object-fit: cover;
  border-radius: 50%;
}

.notification-copy {
  display: grid;
  min-width: 0;
  flex: 1;
  gap: 2px;
  font-size: 12px;
}

.notification-copy strong,
.notification-copy span {
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.notification-copy strong {
  color: #0f172a;
}

.notification-copy small {
  color: #94a3b8;
  font-size: 11px;
}
.follow-back-btn {
  margin-top: 10px;
  align-self: flex-start;
  background: #0066ff;
  border: none;
  padding: 8px 16px;
  border-radius: 10px;
  font-size: 13px;
  font-weight: 600;
  color: #f1f5f9;
  cursor: pointer;
  width: fit-content;
}

.follow-back-btn.following {
  background: #ffffff;
  color: #2563eb;
  border: 1.5px solid #2563eb;
  border-radius: 20px;
  padding: 6px 16px;
}

.notification-type-badge {
  position: absolute;
  bottom: -2px;
  right: -2px;
  width: 18px;
  height: 18px;
  display: flex;
  align-items: center;
  justify-content: center;
  background: #fff;
  border: 2px solid #fff;
  border-radius: 50%;
  font-size: 10px;
  box-shadow: 0 1px 3px rgba(0,0,0,0.15);
}

.notification-menu-btn {
  border: 0;
  background: transparent;
  color: #94a3b8;
  font-size: 18px;
  font-weight: 700;
  cursor: pointer;
  padding: 4px 8px;
  border-radius: 6px;
  flex-shrink: 0;
  line-height: 1;
}

.notification-menu-btn:hover {
  background: #f1f5f9;
  color: #475569;
}

.notification-menu-wrapper-item {
  position: relative;
  flex-shrink: 0;
}

.item-dropdown {
  position: absolute;
  top: 28px;
  right: 0;
  background: #fff;
  border: 1px solid #e2e8f0;
  border-radius: 10px;
  box-shadow: 0 8px 20px rgba(15, 23, 42, 0.15);
  min-width: 160px;
  z-index: 300;
  overflow: hidden;
}

.item-dropdown-option {
  display: block;
  width: 100%;
  padding: 10px 14px;
  border: none;
  background: none;
  text-align: left;
  font-size: 13px;
  font-weight: 600;
  color: #e11d48;
  cursor: pointer;
}

.item-dropdown-option:hover {
  background: #fef2f2;
}

.previous-notifications-btn {
  display: block;
  width: 100%;
  margin-top: 10px;
  padding: 10px;
  border: 1px solid #cbd5e1;
  border-radius: 9px;
  background: #fff;
  color: #334155;
  font-size: 13px;
  font-weight: 700;
  cursor: pointer;
}

.previous-notifications-btn:hover {
  background: #f8fafc;
}

.profile-menu-wrapper {
  position: relative;
}

.profile-menu {
  display: flex;
  align-items: center;
  gap: 8px;
  cursor: pointer;
}

.profile-dropdown {
  position: absolute;
  right: 0;
  top: 48px;
  background: #ffffff;
  border: 1px solid #edf2f7;
  border-radius: 12px;
  box-shadow: 0 8px 20px rgba(0, 0, 0, 0.12);
  min-width: 160px;
  z-index: 200;
  overflow: hidden;
}

.profile-dropdown-item {
  display: flex;
  align-items: center;
  gap: 10px;
  cursor: pointer;
  width: 100%;
  padding: 12px 16px;
  border: none;
  background: none;
  text-align: left;
  font-size: 14px;
  font-weight: 600;
  color: #334155;
  cursor: pointer;
}

.profile-dropdown-item:hover {
  background: #f8fafc;
}

.profile-dropdown-item.logout {
  color: #e11d48;
  border-top: 1px solid #f1f5f9;
}

.avatar-ring {
  width: 36px;
  height: 36px;
  border-radius: 50%;
  padding: 2px;
  border: 2px solid #2563eb;
  display: flex;
  align-items: center;
  justify-content: center;
}

.user-avatar {
  width: 100%;
  height: 100%;
  border-radius: 50%;
  object-fit: cover;
}

.arrow-icon {
  width: 14px;
  height: 14px;
  color: #64748b;
}

@media (max-width: 640px) {
  .brand-copy {
    display: none;
  }

  .notification-dropdown {
    position: fixed;
    top: 64px;
    right: 12px;
    left: 12px;
    width: auto;
  }
}
</style>
