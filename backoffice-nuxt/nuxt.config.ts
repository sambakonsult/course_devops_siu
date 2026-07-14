// https://nuxt.com/docs/api/configuration/nuxt-config
export default defineNuxtConfig({
  compatibilityDate: '2025-07-15',
  devtools: { enabled: true },
  runtimeConfig: {
    API_BASE_URL: process.env.API_BASE_URL || 'http://backend-symfony-api:80/api/v1',
    public: {
      PUBLIC_API_BASE_URL: process.env.PUBLIC_API_BASE_URL || 'http://localhost:8080/api/v1',
    },
  },
})
