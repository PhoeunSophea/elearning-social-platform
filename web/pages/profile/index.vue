<script setup>
import { ref, onMounted, computed } from 'vue'
import PostCard from '~/components/feed/PostCard.vue'
import LeftMenu from '~/components/common/LeftMenu.vue'

const { apiFetch } = useApi()
const config = useRuntimeConfig()

const {
  user: currentUser,
  stats,
  fetchCurrentUser,
  fetchUserStats,
  updateProfile,
  avatarUrl,
  coverUrl,
  fullName
} = useCurrentUser()
const posts = ref([])
const loading = ref(true)
const errorMessage = ref('')
const activeTab = ref('posts') // 'posts' | 'photo' | 'video'

function buildImageUrl(path) {
  if (!path) return null
  return `${config.public.apiBase}${path}`
}

//  same mapping logic as feed.vue, kept consistent so PostCard gets the props it expects
function mapPost(p) {
  return {
    id: p.id,
    userId: p.user_id,
    authorName: `${p.first_name || ''} ${p.last_name || ''}`.trim() || p.user_name,
    avatar: buildImageUrl(p.avatar_url) || 'https://i.pravatar.cc/150',
    createdAtRaw: p.created_at,
    showFollow: true,
    content: p.content,
    images: p.images ? p.images.map(img => buildImageUrl(img)) : [],
    video: p.video_url ? buildImageUrl(p.video_url) : null,
    stickers: p.stickers || [],
    likedUsers: [],
    reactionsCount: p.reaction_count,
    myReaction: p.my_reaction,
    commentsCount: p.comment_count,
    savesCount: 0,
    sharesCount: p.share_count || 0,
    viewsCount: p.view_count,
    isFollowing: p.is_following || false,
    sharedPost: p.shared_post ? mapPost(p.shared_post) : null
  }
}

// Edit Profile modal state 
const showEditModal = ref(false)
const editFirstName = ref('')
const editLastName = ref('')
const editUserName = ref('')
const editAvatarFile = ref(null)
const editCoverFile = ref(null)
const editAvatarPreview = ref(null)
const editCoverPreview = ref(null)
//  Crop/position preview state
const showCropModal = ref(false)
const cropTarget = ref(null) 
const cropTempFile = ref(null)
const cropTempPreviewUrl = ref(null)
const cropPositionY = ref(50) 
const coverPositionY = ref(50)
const avatarPositionY = ref(50)
const saving = ref(false)
const saveError = ref('')

function openEditModal() {
  editFirstName.value = currentUser.value?.first_name || ''
  editLastName.value = currentUser.value?.last_name || ''
  editUserName.value = currentUser.value?.user_name || ''
  editAvatarFile.value = null
  editCoverFile.value = null
  editAvatarPreview.value = null
  editCoverPreview.value = null
  saveError.value = ''
  showEditModal.value = true
}

function closeEditModal() {
  showEditModal.value = false
}

function onAvatarFileChange(e) {
  const file = e.target.files[0]
  if (!file) return
  cropTarget.value = 'avatar'
  cropTempFile.value = file
  cropTempPreviewUrl.value = URL.createObjectURL(file)
  cropPositionY.value = 50
  showCropModal.value = true
  e.target.value = '' // reset input so selecting same file again still fires change
}

function onCoverFileChange(e) {
  const file = e.target.files[0]
  if (!file) return
  cropTarget.value = 'cover'
  cropTempFile.value = file
  cropTempPreviewUrl.value = URL.createObjectURL(file)
  cropPositionY.value = 50
  showCropModal.value = true
  e.target.value = ''
}

function confirmCrop() {
  if (cropTarget.value === 'avatar') {
    editAvatarFile.value = cropTempFile.value
    editAvatarPreview.value = cropTempPreviewUrl.value
    avatarPositionY.value = cropPositionY.value
  } else if (cropTarget.value === 'cover') {
    editCoverFile.value = cropTempFile.value
    editCoverPreview.value = cropTempPreviewUrl.value
    coverPositionY.value = cropPositionY.value
  }
  showCropModal.value = false
}

function cancelCrop() {
  cropTempFile.value = null
  cropTempPreviewUrl.value = null
  showCropModal.value = false
}
async function saveProfile() {
  saving.value = true
  saveError.value = ''
  try {
    await updateProfile({
      firstName: editFirstName.value,
      lastName: editLastName.value,
      userName: editUserName.value,
      avatarFile: editAvatarFile.value,
      coverFile: editCoverFile.value
    })
    showEditModal.value = false
  } catch (e) {
    saveError.value = e?.data?.message || 'Failed to update profile'
    console.error('Update profile error:', e)
  } finally {
    saving.value = false
  }
}
// End Edit Profile modal state 

async function fetchMyPosts() {
  loading.value = true
  errorMessage.value = ''
  try {
    const res = await apiFetch('/posts/me')
    posts.value = res.data.posts.map(mapPost)
  } catch (e) {
    errorMessage.value = e?.data?.message || 'Failed to load posts'
    console.error('Fetch my posts error:', e)
  } finally {
    loading.value = false
  }
}

function handleShared() {
  fetchMyPosts()
  fetchUserStats()
}

function handleDeleted(postId) {
  posts.value = posts.value.filter(p => p.id !== postId)
}

// ➕ counts for tabs
const photoCount = computed(() =>
  posts.value.reduce((sum, p) => sum + (p.images?.length || 0), 0)
)
const videoCount = computed(() =>
  posts.value.reduce((sum, p) => sum + (p.video ? 1 : 0), 0)
)

// ➕ filtered posts shown in the feed depending on active tab
const visiblePosts = computed(() => {
  if (activeTab.value === 'photo') {
    return posts.value.filter(p => p.images && p.images.length > 0)
  }
  if (activeTab.value === 'video') {
    return posts.value.filter(p => !!p.video)
  }
  return posts.value
})

// ➕ media grid for right sidebar: latest images first, then video thumbnails
const mediaItems = computed(() => {
  const items = []
  for (const p of posts.value) {
    for (const img of p.images || []) {
      items.push({ type: 'image', url: img, postId: p.id })
    }
    if (p.video) {
      items.push({ type: 'video', url: p.video, postId: p.id })
    }
  }
  return items.slice(0, 9)
})

function setTab(tab) {
  activeTab.value = tab
}

onMounted(() => {
  fetchCurrentUser()
  fetchUserStats()
  fetchMyPosts()
})
</script>

<template>
  <div class="profile-page">
    <div class="profile-layout">

      <aside class="left-col">
        <LeftMenu />
      </aside>

      <main class="center-col">

        <!-- Profile header with cover + overlapping avatar -->
        <div class="profile-header-card">
          <div
            class="cover-photo"
            :style="coverUrl() ? { backgroundImage: `url(${coverUrl()})`, backgroundSize: 'cover', backgroundPosition: 'center' } : {}"
          ></div>

          <div class="header-body">
            <img :src="avatarUrl()" alt="Avatar" class="profile-avatar" />

            <div class="header-text">
              <h2 class="profile-name">{{ fullName() || 'Loading...' }}</h2>
              <span class="profile-username" v-if="currentUser">@{{ currentUser.user_name }}</span>
            </div>

            <div class="header-actions">
              <button class="edit-profile-btn" @click="openEditModal">
                Edit Profile
              </button>
            </div>
          </div>

          <div class="profile-stats">
            <div class="stat-item">
              <span class="stat-value">{{ stats.posts }}</span>
              <span class="stat-label">Posts</span>
            </div>
            <div class="stat-item">
              <span class="stat-value">{{ stats.followers }}</span>
              <span class="stat-label">Followers</span>
            </div>
            <div class="stat-item">
              <span class="stat-value">{{ stats.following }}</span>
              <span class="stat-label">Following</span>
            </div>
          </div>

          <!-- Tabs -->
          <div class="profile-tabs">
            <button
              class="tab-item"
              :class="{ active: activeTab === 'posts' }"
              @click="setTab('posts')"
            >
              Posts
              <span class="tab-count">{{ posts.length }}</span>
            </button>
            <button
              class="tab-item"
              :class="{ active: activeTab === 'photo' }"
              @click="setTab('photo')"
            >
              Photo
              <span class="tab-count">{{ photoCount }}</span>
            </button>
            <button
              class="tab-item"
              :class="{ active: activeTab === 'video' }"
              @click="setTab('video')"
            >
              Video
              <span class="tab-count">{{ videoCount }}</span>
            </button>
          </div>
        </div>

         <Teleport to="body">
          <div v-if="showEditModal" class="edit-modal-overlay" @click.self="closeEditModal">
            <div class="edit-modal">
              <div class="edit-modal-header">
                <h3>Edit Profile</h3>
                <button class="modal-close-btn" @click="closeEditModal">✕</button>
              </div>

              <div class="edit-modal-body">
                <div class="edit-cover-wrapper">
                 <div
                  class="edit-cover-preview"
                  :style="{
                    backgroundImage: `url(${editCoverPreview || coverUrl() || ''})`,
                    backgroundSize: 'cover',
                    backgroundPosition: `center ${coverPositionY}%`
                  }"
                >
                        <label class="upload-overlay-btn">
                      <svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M23 19a2 2 0 0 1-2 2H3a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h4l2-3h6l2 3h4a2 2 0 0 1 2 2z"/><circle cx="12" cy="13" r="4"/></svg>
                      Change Cover
                      <input type="file" accept="image/*" hidden @change="onCoverFileChange" />
                    </label>
                  </div>

                  <div class="edit-avatar-preview">
                    <img
                      :src="editAvatarPreview || avatarUrl()"
                      alt="Avatar"
                      :style="{ objectPosition: `center ${avatarPositionY}%` }"
                    />
                    <label class="upload-avatar-btn">
                      <svg xmlns="http://www.w3.org/2000/svg" width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M23 19a2 2 0 0 1-2 2H3a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h4l2-3h6l2 3h4a2 2 0 0 1 2 2z"/><circle cx="12" cy="13" r="4"/></svg>
                      <input type="file" accept="image/*" hidden @change="onAvatarFileChange" />
                    </label>
                  </div>
                </div>

                <div class="edit-form-fields">
                  <label class="edit-field">
                    <span>First Name</span>
                    <input v-model="editFirstName" type="text" placeholder="First name" />
                  </label>
                  <label class="edit-field">
                    <span>Last Name</span>
                    <input v-model="editLastName" type="text" placeholder="Last name" />
                  </label>
                  <label class="edit-field">
                    <span>Username</span>
                    <input v-model="editUserName" type="text" placeholder="Username" />
                  </label>
                </div>

                <div v-if="saveError" class="edit-error">{{ saveError }}</div>
              </div>

              <div class="edit-modal-footer">
                <button class="modal-cancel-btn" @click="closeEditModal">Cancel</button>
                <button class="modal-save-btn" :disabled="saving" @click="saveProfile">
                  {{ saving ? 'Saving...' : 'Save Changes' }}
                </button>
              </div>
            </div>
          </div>
        </Teleport>

        <!--  Crop / Position Preview Modal -->
        <Teleport to="body">
          <div v-if="showCropModal" class="crop-modal-overlay" @click.self="cancelCrop">
            <div class="crop-modal">
              <div class="edit-modal-header">
                <h3>{{ cropTarget === 'avatar' ? 'Adjust Avatar' : 'Adjust Cover Photo' }}</h3>
                <button class="modal-close-btn" @click="cancelCrop">✕</button>
              </div>

              <div class="crop-preview-wrapper" :class="{ 'is-avatar': cropTarget === 'avatar' }">
                <img
                  :src="cropTempPreviewUrl"
                  class="crop-preview-img"
                  :style="{ objectPosition: `center ${cropPositionY}%` }"
                />
              </div>

              <div class="crop-slider-row">
                <span class="crop-slider-label">Top</span>
                <input
                  type="range"
                  min="0"
                  max="100"
                  v-model="cropPositionY"
                  class="crop-slider"
                />
                <span class="crop-slider-label">Bottom</span>
              </div>

              <div class="edit-modal-footer">
                <button class="modal-cancel-btn" @click="cancelCrop">Cancel</button>
                <button class="modal-save-btn" @click="confirmCrop">Confirm</button>
              </div>
            </div>
          </div>
        </Teleport>

        <!-- Posts -->
        <div v-if="loading" class="loading-state">Loading posts...</div>
        <div v-else-if="errorMessage" class="error-state">{{ errorMessage }}</div>
        <div v-else-if="visiblePosts.length === 0" class="empty-state">No posts yet</div>

        <div v-else class="posts-container">
          <PostCard
            v-for="post in visiblePosts"
            :key="post.id"
            :post="post"
            @shared="handleShared"
            @deleted="handleDeleted"
          />
        </div>

      </main>

      <aside class="right-col">
        <div class="media-card">
          <div class="media-card-header">
            <h3>Media</h3>
            <button class="view-more-btn" @click="setTab(mediaItems.some(m => m.type === 'video') ? 'video' : 'photo')">
              View More
            </button>
          </div>

          <div v-if="mediaItems.length === 0" class="media-empty">No media yet</div>

          <div v-else class="media-grid">
            <div
              v-for="(item, idx) in mediaItems"
              :key="idx"
              class="media-thumb"
            >
              <img v-if="item.type === 'image'" :src="item.url" alt="Media" />
              <video v-else :src="item.url" muted preload="metadata"></video>
              <div v-if="item.type === 'video'" class="media-video-badge">
                <svg xmlns="http://www.w3.org/2000/svg" width="12" height="12" viewBox="0 0 24 24" fill="#fff"><path d="M8 5v14l11-7z"/></svg>
              </div>
            </div>
          </div>
        </div>
      </aside>

    </div>
  </div>
</template>

<style scoped>
.profile-page {
  width: 100%;
  box-sizing: border-box;
}

.profile-layout {
  display: grid;
  grid-template-columns: 260px 1fr 300px;
  gap: 24px;
  align-items: start;
  margin-top: 24px;
}

.center-col {
  display: flex;
  flex-direction: column;
  gap: 16px;
  min-width: 0;
}

/* Profile header */
.profile-header-card {
  background: #ffffff;
  border-radius: 20px;
  overflow: hidden;
  border: 1px solid #edf2f7;
  box-shadow: 0 2px 4px rgba(0, 0, 0, 0.02);
}

.cover-photo {
  width: 100%;
  height: 280px;   
  background: linear-gradient(135deg, #1e293b 0%, #2563eb 60%, #f59e0b 100%);
  background-size: cover;
  background-position: center top;
}

.header-body {
  display: flex;
  align-items: flex-end;
  gap: 16px;
  padding: 0 24px;
  margin-top: -40px;
}

.profile-avatar {
  width: 112px;
  height: 112px;
  border-radius: 50%;
  object-fit: cover;
  border: 4px solid #ffffff;
  background: #ffffff;
}

.header-text {
  padding-bottom: 8px;
  display: flex;
  flex-direction: column;
  gap: 2px;
}

.profile-name {
  font-size: 20px;
  font-weight: 700;
  color: #1e293b;
  margin: 0;
}

.profile-username {
  font-size: 14px;
  color: #64748b;
}

/*edit profile*/
.header-actions {
  margin-left: auto;
  padding-bottom: 8px;
}

.edit-profile-btn {
  background: #2563eb;
  color: #ffffff;
  border: none;
  border-radius: 10px;
  padding: 8px 20px;
  font-size: 14px;
  font-weight: 600;
  cursor: pointer;
  transition: background 0.15s ease;
}

.edit-profile-btn:hover {
  background: #1d4ed8;
}

/* Edit Modal */
.edit-modal-overlay {
  position: fixed;
  inset: 0;
  background: rgba(0, 0, 0, 0.5);
  z-index: 1000;
  display: flex;
  align-items: center;
  justify-content: center;
}

.edit-modal {
  background: #ffffff;
  border-radius: 20px;
  width: 480px;
  max-width: 92vw;
  max-height: 88vh;
  overflow-y: auto;
}

.edit-modal-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 20px 24px;
  border-bottom: 1px solid #f1f5f9;
}

.edit-modal-header h3 {
  margin: 0;
  font-size: 17px;
  font-weight: 700;
  color: #1e293b;
}

.modal-close-btn {
  background: none;
  border: none;
  font-size: 16px;
  color: #64748b;
  cursor: pointer;
  padding: 4px;
}

.edit-modal-body {
  padding: 0 0 20px 0;
}

.edit-cover-wrapper {
  position: relative;
  margin-bottom: 56px;
}

.edit-cover-preview {
  width: 100%;
  height: 140px;
  background: linear-gradient(135deg, #1e293b 0%, #2563eb 60%, #f59e0b 100%);
  background-position: center top !important; 
  position: relative;
  display: flex;
  align-items: center;
  justify-content: center;
}

.upload-overlay-btn {
  background: rgba(0, 0, 0, 0.55);
  color: #ffffff;
  font-size: 13px;
  font-weight: 600;
  padding: 8px 16px;
  border-radius: 20px;
  cursor: pointer;
  display: flex;
  align-items: center;
  gap: 6px;
}

.edit-avatar-preview {
  position: absolute;
  bottom: -40px;
  left: 24px;
  width: 84px;
  height: 84px;
  border-radius: 50%;
  border: 4px solid #ffffff;
  overflow: hidden;
  background: #ffffff;
}

.edit-avatar-preview img {
  width: 100%;
  height: 100%;
  object-fit: cover;
  object-position: center top; 
  display: block;
}

.upload-avatar-btn {
  position: absolute;
  inset: 0;
  background: rgba(0, 0, 0, 0.35);
  color: #ffffff;
  display: flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
}

.edit-form-fields {
  padding: 0 24px;
  display: flex;
  flex-direction: column;
  gap: 14px;
}

.edit-field {
  display: flex;
  flex-direction: column;
  gap: 6px;
  font-size: 13px;
  font-weight: 600;
  color: #475569;
}

.edit-field input {
  border: 1px solid #e2e8f0;
  border-radius: 10px;
  padding: 10px 14px;
  font-size: 14px;
  outline: none;
  font-weight: 400;
  color: #1e293b;
}

.edit-field input:focus {
  border-color: #2563eb;
}

.edit-error {
  margin: 12px 24px 0;
  color: #e11d48;
  font-size: 13px;
}

.edit-modal-footer {
  display: flex;
  justify-content: flex-end;
  gap: 10px;
  padding: 16px 24px;
  border-top: 1px solid #f1f5f9;
}

.modal-cancel-btn {
  background: #f1f5f9;
  color: #475569;
  border: none;
  padding: 10px 20px;
  border-radius: 10px;
  font-size: 14px;
  font-weight: 600;
  cursor: pointer;
}

.modal-save-btn {
  background: #2563eb;
  color: #ffffff;
  border: none;
  padding: 10px 20px;
  border-radius: 10px;
  font-size: 14px;
  font-weight: 600;
  cursor: pointer;
}

.modal-save-btn:disabled {
  opacity: 0.6;
  cursor: not-allowed;
}


.profile-stats {
  display: flex;
  gap: 32px;
  padding: 16px 24px;
}

.stat-item {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 2px;
}

.stat-value {
  font-size: 18px;
  font-weight: 700;
  color: #1e293b;
}

.stat-label {
  font-size: 13px;
  color: #64748b;
}

/* Tabs */
.profile-tabs {
  display: flex;
  gap: 8px;
  padding: 0 16px;
  border-top: 1px solid #f1f5f9;
}

.tab-item {
  background: none;
  border: none;
  padding: 14px 12px;
  font-size: 14px;
  font-weight: 600;
  color: #64748b;
  cursor: pointer;
  display: flex;
  align-items: center;
  gap: 6px;
  border-bottom: 2px solid transparent;
  transition: color 0.15s ease, border-color 0.15s ease;
}

.tab-item:hover {
  color: #1e293b;
}

.tab-item.active {
  color: #2563eb;
  border-bottom-color: #2563eb;
}

.tab-count {
  font-size: 12px;
  font-weight: 700;
  color: #94a3b8;
  background: #f1f5f9;
  border-radius: 10px;
  padding: 1px 7px;
}

.tab-item.active .tab-count {
  color: #2563eb;
  background: #eff6ff;
}

.posts-container {
  display: flex;
  flex-direction: column;
  gap: 16px;
}

.loading-state,
.error-state,
.empty-state {
  text-align: center;
  padding: 40px;
  background: #ffffff;
  border-radius: 18px;
  border: 1px solid #f1f5f9;
  color: #64748b;
}

/* Right sidebar */
.right-col {
  position: sticky;
  top: 84px;
}

.media-card {
  background: #ffffff;
  border-radius: 18px;
  border: 1px solid #f1f5f9;
  padding: 18px;
  box-shadow: 0 2px 4px rgba(0, 0, 0, 0.02);
}

.media-card-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  margin-bottom: 14px;
}

.media-card-header h3 {
  font-size: 15px;
  font-weight: 700;
  color: #1e293b;
  margin: 0;
}

.view-more-btn {
  background: none;
  border: none;
  font-size: 13px;
  font-weight: 600;
  color: #2563eb;
  cursor: pointer;
  padding: 0;
}

.view-more-btn:hover {
  text-decoration: underline;
}

.media-empty {
  text-align: center;
  color: #94a3b8;
  font-size: 13px;
  padding: 20px 0;
}

.media-grid {
  display: grid;
  grid-template-columns: repeat(3, 1fr);
  gap: 8px;
}

.media-thumb {
  position: relative;
  aspect-ratio: 1 / 1;
  border-radius: 10px;
  overflow: hidden;
  background: #000;
}

.media-thumb img,
.media-thumb video {
  width: 100%;
  height: 100%;
  object-fit: cover;
  display: block;
}

.media-video-badge {
  position: absolute;
  bottom: 6px;
  right: 6px;
  background: rgba(0, 0, 0, 0.5);
  border-radius: 50%;
  width: 20px;
  height: 20px;
  display: flex;
  align-items: center;
  justify-content: center;
}

/*crop image*/
.crop-modal-overlay {
  position: fixed;
  inset: 0;
  background: rgba(0, 0, 0, 0.6);
  z-index: 1100;
  display: flex;
  align-items: center;
  justify-content: center;
}

.crop-modal {
  background: #ffffff;
  border-radius: 20px;
  width: 440px;
  max-width: 92vw;
  overflow: hidden;
}

.crop-preview-wrapper {
  width: 100%;
  height: 220px;
  overflow: hidden;
  background: #000;
}

.crop-preview-wrapper.is-avatar {
  width: 220px;
  height: 220px;
  border-radius: 50%;
  margin: 0 auto;
}

.crop-preview-img {
  width: 100%;
  height: 100%;
  object-fit: cover;
  display: block;
}

.crop-slider-row {
  display: flex;
  align-items: center;
  gap: 10px;
  padding: 20px 24px;
}

.crop-slider-label {
  font-size: 12px;
  color: #64748b;
  font-weight: 600;
  flex-shrink: 0;
}

.crop-slider {
  flex: 1;
  accent-color: #2563eb;
  cursor: pointer;
}
</style>