export const useAuth = () => {
  const { apiFetch, token } = useApi()
  const error = ref('')
  const loading = ref(false)

  async function login(username, password) {
    loading.value = true
    error.value = ''
    try {
      const res = await apiFetch('/auth/login', {
        method: 'POST',
        body: { username, password }
      })
      token.value = res.data.auth.token
      await navigateTo('/dashboard')
      return true
    } catch (e) {
      error.value = e?.data?.message || 'Login failed, please try again'
      return false
    } finally {
      loading.value = false
    }
  }

  function logout() {
    token.value = null

    // Reset cached user state, otherwise the next login still shows the old user
    const user = useState('currentUser', () => null)
    const stats = useState('currentUserStats', () => ({ posts: 0, following: 0, followers: 0 }))
    user.value = null
    stats.value = { posts: 0, following: 0, followers: 0 }

    navigateTo('/login')
  }

  return { login, logout, error, loading }
}