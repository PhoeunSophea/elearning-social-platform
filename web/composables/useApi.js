export const useApi = (group = 'web') => { 
  const config = useRuntimeConfig()
  const token = useCookie('access_token', {
    maxAge: 60 * 60 * 24 * 7,
    sameSite: 'lax'
  })

  const isRedirecting = useState('auth-redirecting', () => false)

  const apiFetch = $fetch.create({
    baseURL: `${config.public.apiBase}/api/v1/${group}`,   
    onRequest({ options }) {
      if (token.value) {
        options.headers.set('Authorization', `Bearer ${token.value}`)
      }
    },
    async onResponseError({ response }) {
      if (response.status === 401) {
        token.value = null
        if (!isRedirecting.value) {
          isRedirecting.value = true
          await navigateTo('/login')
          setTimeout(() => { isRedirecting.value = false }, 1000)
        }
      }
    }
  })

  return { apiFetch, token }
}