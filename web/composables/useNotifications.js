export const useNotifications = () => {
  const { apiFetch } = useApi('web')
  const config = useRuntimeConfig()  

  const notifications = ref([])
  const unreadCount = ref(0)
  const loading = ref(false)

  const typeMeta = {
    reaction: { icon: '❤️', tone: 'rose',   text: 'reacted to your post' },
    comment:  { icon: '💬', tone: 'violet', text: 'commented on your post' },
    follow:   { icon: '👋', tone: 'cyan',   text: 'started following you' },
    share:    { icon: '🔄', tone: 'sky',    text: 'shared your post' },
  }

  function resolveAvatarUrl(path) {
    if (!path) return null
    if (path.startsWith('http://') || path.startsWith('https://')) return path
    return `${config.public.apiBase}${path.startsWith('/') ? '' : '/'}${path}`
  }

  function timeAgo(dateStr) {
    const seconds = Math.floor((Date.now() - new Date(dateStr).getTime()) / 1000)
    if (seconds < 60) return 'Just now'
    const minutes = Math.floor(seconds / 60)
    if (minutes < 60) return `${minutes}m ago`
    const hours = Math.floor(minutes / 60)
    if (hours < 24) return `${hours}h ago`
    const days = Math.floor(hours / 24)
    if (days === 1) return 'Yesterday'
    if (days < 7) return `${days} days ago`
    return new Date(dateStr).toLocaleDateString()
  }

  function mapItem(n) {
    const meta = typeMeta[n.type] || { icon: '🔔', tone: 'indigo', text: n.type }
    return {
      id: n.id,
      icon: meta.icon,
      tone: meta.tone,
      name: n.actor_name,
      text: meta.text,
      time: timeAgo(n.created_at),
      avatar: (n.actor_name || '?').slice(0, 2).toUpperCase(),
      avatarImg: resolveAvatarUrl(n.actor_avatar), 
      isNew: !n.is_read,
      postId: n.post_id,
      type: n.type,
      actorId: n.actor_id,
      isFollowing: n.is_following || false,
    }
  }

  async function fetchNotifications(page = 1, perPage = 20) {
    loading.value = true
    try {
      const res = await apiFetch('/notifications', {
        method: 'GET',
        params: { page, per_page: perPage },
      })
      const data = res?.data || res
      notifications.value = (data?.notifications || []).map(mapItem)
      unreadCount.value = data?.unread_count || 0
    } catch (err) {
      console.error('fetchNotifications failed:', err)
    } finally {
      loading.value = false
    }
  }

  async function markRead(id) {
    try {
      await apiFetch(`/notifications/${id}/read`, { method: 'PUT' })
      const item = notifications.value.find(n => n.id === id)
      if (item && item.isNew) {
        item.isNew = false
        unreadCount.value = Math.max(0, unreadCount.value - 1)
      }
    } catch (err) {
      console.error('markRead failed:', err)
    }
  }

  async function markAllRead() {
    try {
      await apiFetch('/notifications/read-all', { method: 'PUT' })
      notifications.value.forEach(n => { n.isNew = false })
      unreadCount.value = 0
    } catch (err) {
      console.error('markAllRead failed:', err)
    }
  }

    async function deleteNotification(id) {
    try {
      await apiFetch(`/notifications/${id}`, { method: 'DELETE' })
      notifications.value = notifications.value.filter(n => n.id !== id)
    } catch (err) {
      console.error('deleteNotification failed:', err)
    }
  }

   async function followBack(item) {
    if (!item.actorId) return
    const { apiFetch: userApiFetch } = useApi('web')
    try {
      if (item.isFollowing) {
        await userApiFetch(`/users/${item.actorId}/follow`, { method: 'DELETE' })
        item.isFollowing = false
      } else {
        await userApiFetch(`/users/${item.actorId}/follow`, { method: 'POST' })
        item.isFollowing = true
      }
    } catch (err) {
      console.error('followBack toggle failed:', err)
    }
  }

  const newNotifications = computed(() => notifications.value.filter(n => n.isNew))

  const earlierNotifications = computed(() => notifications.value.filter(n => !n.isNew))

   return {
    notifications,
    unreadCount,
    loading,
    newNotifications,
    earlierNotifications,
    fetchNotifications,
    markRead,
    markAllRead,
    followBack,
    deleteNotification, 
  }
}