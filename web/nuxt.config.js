export default defineNuxtConfig({
  app: {
    head: {
      title: 'E-Learning Social Platform',
      meta: [
        { name: 'description', content: 'E-Learning Social Platform' },
        { property: 'og:title', content: 'E-Learning Social Platform' },
        { property: 'og:description', content: 'E-Learning Social Platform' },
        { property: 'og:site_name', content: 'E-Learning Social Platform' },
        { property: 'og:type', content: 'website' }
      ],
      link: [{ rel: 'icon', type: 'image/svg+xml', href: '/logo.svg' }]
    }
  },
  // Global CSS registration
  css: [
    '~/assets/css/main.css',
    'sweetalert2/dist/sweetalert2.min.css' 
  ],
  
  routeRules: {
    '/backend/**': {
      proxy: 'http://127.0.0.1:5000/**'   
    }
  },
  runtimeConfig: {
    public: {
      apiBase: process.env.NUXT_PUBLIC_API_BASE || '/backend'
    }
  }
})
