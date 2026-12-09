export const useStory = () => {
  const { apiFetch } = useApi()
  const config = useRuntimeConfig()

  const storyGroups = ref([])
  const loading = ref(false)
  const posting = ref(false)
  const errorMessage = ref('')

  function buildImageUrl(path) {
    if (!path) return null
    return `${config.public.apiBase}${path}`
  }

  function mapStoryGroup(g) {
    return {
      userId: g.user_id,
      userName: `${g.first_name || ''} ${g.last_name || ''}`.trim() || g.user_name,
      avatar: buildImageUrl(g.avatar_url) || 'https://i.pravatar.cc/150',
      stories: (g.stories || []).map(s => ({
        id: s.id,
        imageUrl: buildImageUrl(s.image_url),
        mediaType: s.media_type || 'image',
        createdAt: s.created_at,
        likeCount: s.like_count || 0,
        liked: !!s.liked,
        saved: !!s.saved
      }))
    }
  }

  async function fetchStories() {
    loading.value = true
    errorMessage.value = ''
    try {
      const res = await apiFetch('/stories/')
      storyGroups.value = (res.data || []).map(mapStoryGroup)
    } catch (e) {
      errorMessage.value = e?.data?.message || 'Failed to load stories'
      console.error('Fetch stories error:', e)
    } finally {
      loading.value = false
    }
  }

  async function postStory(imageFile) {
    posting.value = true
    try {
      const formData = new FormData()
      formData.append('image', imageFile)

      const res = await apiFetch('/stories/', {
        method: 'POST',
        body: formData
      })

      await fetchStories()
      return res.data
    } catch (e) {
      console.error('Post story error:', e)
      throw e
    } finally {
      posting.value = false
    }
  }

  async function deleteStory(storyId) {
    try {
      await apiFetch(`/stories/${storyId}`, { method: 'DELETE' })
      await fetchStories()
    } catch (e) {
      console.error('Delete story error:', e)
      throw e
    }
  }

  function findStoryById(storyId) {
    for (const group of storyGroups.value) {
      const story = group.stories.find(s => s.id === storyId)
      if (story) return story
    }
    return null
  }

  // Toggle like — optimistic local update, no full refetch (keeps story timer intact)
  async function toggleLike(storyId) {
    const story = findStoryById(storyId)
    if (!story) return

    const prevLiked = story.liked
    const prevCount = story.likeCount
    story.liked = !prevLiked
    story.likeCount = prevLiked ? prevCount - 1 : prevCount + 1

    try {
      const res = await apiFetch(`/stories/${storyId}/like`, { method: 'POST' })
      story.liked = !!res.data.liked
    } catch (e) {
      story.liked = prevLiked
      story.likeCount = prevCount
      console.error('Toggle like error:', e)
      throw e
    }
  }

  // Toggle save — same optimistic pattern
  async function toggleSave(storyId) {
    const story = findStoryById(storyId)
    if (!story) return

    const prevSaved = story.saved
    story.saved = !prevSaved

    try {
      const res = await apiFetch(`/stories/${storyId}/save`, { method: 'POST' })
      story.saved = !!res.data.saved
    } catch (e) {
      story.saved = prevSaved
      console.error('Toggle save error:', e)
      throw e
    }
  }

  return {
    storyGroups,
    loading,
    posting,
    errorMessage,
    fetchStories,
    postStory,
    deleteStory,
    toggleLike,
    toggleSave
  }
}