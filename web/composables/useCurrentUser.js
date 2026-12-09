export const useCurrentUser = () => {
  const { apiFetch } = useApi()
  const config = useRuntimeConfig()

  const user = useState('currentUser', () => null)
  const loading = useState('currentUserLoading', () => false)

  // Stats state
  const stats = useState('currentUserStats', () => ({
    posts: 0,
    following: 0,
    followers: 0
  }))

  const DEFAULT_AVATAR = 'https://api.dicebear.com/7.x/initials/svg?seed=User&backgroundColor=e2e8f0&textColor=64748b'

function avatarUrl() {
  if (!user.value?.avatar_url) {
    
    const seed = user.value?.user_name || user.value?.first_name || 'User'
    return `https://api.dicebear.com/7.x/initials/svg?seed=${encodeURIComponent(seed)}&backgroundColor=e2e8f0&textColor=64748b`
  }
  return `${config.public.apiBase}${user.value.avatar_url}`
}

  // cover photo 
  function coverUrl() {
    if (!user.value?.cover_url) return null
    return `${config.public.apiBase}${user.value.cover_url}`
  }

  function fullName() {
    if (!user.value) return ''
    return `${user.value.first_name || ''} ${user.value.last_name || ''}`.trim() || user.value.user_name
  }

  async function fetchCurrentUser() {
    if (user.value) return
    loading.value = true
    try {
      const res = await apiFetch('/users/me')
      user.value = res.data
    } catch (e) {
      console.error('Fetch current user error:', e)
    } finally {
      loading.value = false
    }
  }

  async function fetchUserStats() {
    try {
      const res = await apiFetch('/users/me/stats')
      stats.value = {
        posts: res.data.posts || 0,
        following: res.data.following || 0,
        followers: res.data.followers || 0
      }
    } catch (e) {
      console.error('Fetch user stats error:', e)
    }
  }


  //update profile 
  async function updateProfile({ firstName, lastName, userName, avatarFile, coverFile }) {
    const formData = new FormData()
    formData.append('first_name', firstName || '')
    formData.append('last_name', lastName || '')
    if (userName) formData.append('user_name', userName)
    if (avatarFile) formData.append('avatar', avatarFile)
    if (coverFile) formData.append('cover', coverFile)

    const res = await apiFetch('/users/me', {
      method: 'PUT',
      body: formData
    })
    user.value = res.data
    return res.data
  }

  return { user, loading, stats, fetchCurrentUser, fetchUserStats, updateProfile, avatarUrl, coverUrl, fullName }
}