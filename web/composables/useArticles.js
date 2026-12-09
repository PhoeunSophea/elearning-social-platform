export function useArticles() {
  const { apiFetch } = useApi('web')

  const articles = ref([])
  const categories = ref([])
  const loading = ref(false)
  const total = ref(0)

  function formatViews(n) {
    if (n >= 1000) return (n / 1000).toFixed(1).replace(/\.0$/, '') + 'K'
    return String(n)
  }

  function daysAgoFrom(dateStr) {
    if (!dateStr) return 0
    const parsed = new Date(dateStr)
    if (isNaN(parsed.getTime())) return 0   
    const diff = Date.now() - parsed.getTime()
    return Math.max(0, Math.floor(diff / 86400000))
  }

 function resolveImageUrl(path) {
  if (!path) return ''
  if (path.startsWith('http://') || path.startsWith('https://')) return path
  const config = useRuntimeConfig()
  return `${config.public.apiBase}${path}`
}

function mapArticle(a) {
  return {
    id: a.id,
    title: a.title,
    excerpt: a.description || '',
    content: a.content,
    image: resolveImageUrl(a.cover_image),
    author: a.author_name || 'Unknown',
    avatar: resolveImageUrl(a.author_avatar) || '/images/default-avatar.png',
    views: formatViews(a.view_count || 0),
    viewsNum: a.view_count || 0,
    likes: a.like_count || 0,
    daysAgo: daysAgoFrom(a.created_at),
    tags: a.tags || [],
    categoryId: a.category_id,
    category: (a.category_name || 'general').toLowerCase(),
    isFollowing: false,
    isRead: false,
    isSaved: !!a.is_saved
  }
}

  async function fetchArticles(params = {}) {
    loading.value = true
    try {
      const res = await apiFetch('/articles', { query: params })
      const data = res?.data || {}
      articles.value = (data.articles || []).map(mapArticle)
      total.value = data.total || 0
    } catch (err) {
      console.error('fetchArticles failed:', err)
      articles.value = []
    } finally {
      loading.value = false
    }
  }

  async function fetchCategories() {
    try {
      const res = await apiFetch('/articles/categories')
      categories.value = res?.data || []
    } catch (err) {
      console.error('fetchCategories failed:', err)
      categories.value = []
    }
  }

  async function getById(id) {
    try {
      const res = await apiFetch(`/articles/${id}`)
      return res?.data ? mapArticle(res.data) : null
    } catch (err) {
      console.error('getById failed:', err)
      return null
    }
  }

  async function incrementView(id) {
    try {
      await apiFetch(`/articles/${id}/view`, { method: 'POST' })
    } catch (err) {
      console.error('incrementView failed:', err)
    }
  }

  async function createArticle(payload) {
    const formData = new FormData()
    formData.append('title', payload.title)
    formData.append('description', payload.description || '')
    formData.append('content', payload.content)
    formData.append('category_id', String(payload.category_id))
    formData.append('tags', payload.tags || '')
    if (payload.coverImageFile) {
      formData.append('cover_image', payload.coverImageFile)
    }

    const res = await apiFetch('/articles', {
      method: 'POST',
      body: formData
    })
    return res?.data ? mapArticle(res.data) : null
  }

  return {
    articles, categories, loading, total,
    fetchArticles, fetchCategories, getById, createArticle, incrementView
  }
}