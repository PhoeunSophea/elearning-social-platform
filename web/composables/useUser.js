export const useUser = () => {
  const { apiFetch } = useApi()
  const config = useRuntimeConfig()

  function avatarUrl(user) {
    if (!user?.avatar_url) return 'https://i.pravatar.cc/150'
    return `${config.public.apiBase}${user.avatar_url}`
  }

  function fullName(user) {
    if (!user) return ''
    return `${user.first_name || ''} ${user.last_name || ''}`.trim() || user.user_name
  }

  async function fetchUserProfile(id) {
    const res = await apiFetch(`/users/${id}/profile`)
    return res.data
  }

  async function fetchUserPosts(id) {
    const res = await apiFetch(`/posts/user/${id}`)
    return res.data
  }

  async function followUser(id) {
    return await apiFetch(`/users/${id}/follow`, { method: 'POST' })
  }

  async function unfollowUser(id) {
    return await apiFetch(`/users/${id}/follow`, { method: 'DELETE' })
  }

  return { avatarUrl, fullName, fetchUserProfile, fetchUserPosts, followUser, unfollowUser }
}