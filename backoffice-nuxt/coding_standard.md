# Coding Standard — backoffice-nuxt

Based on [Nuxt 4 Documentation](https://nuxt.com/docs/4.x).

## Directory Structure

Follow the Nuxt 4 `app/` directory structure:

```
backoffice-nuxt/
├─ app/
│  ├─ assets/          # Website assets processed by Vite
│  ├─ components/      # Vue components (auto-imported)
│  ├─ composables/     # Vue composables (auto-imported)
│  ├─ layouts/         # Layout components
│  ├─ middleware/      # Route middleware
│  ├─ pages/           # File-based routing
│  ├─ plugins/         # Vue plugins
│  ├─ utils/           # Utility functions (auto-imported)
│  ├─ app.config.ts    # Reactive app configuration
│  ├─ app.vue          # Root component
│  └─ error.vue        # Error page
├─ public/             # Static files served as-is
├─ server/
│  ├─ api/             # API routes
│  ├─ routes/          # Server routes
│  ├─ middleware/      # Server middleware
│  └─ utils/           # Server utilities
├─ shared/             # Code shared between app and server
├─ modules/            # Local Nuxt modules
├─ layers/             # Reusable layers
├─ nuxt.config.ts      # Nuxt configuration
├─ package.json
└─ tsconfig.json
```

## Components

- Place Vue components in `app/components/`
- Use auto-import (no manual import needed)
- Use PascalCase for component file names: `UserProfile.vue`
- Use multi-word names to avoid HTML conflicts
- Use `<script setup lang="ts">` for all components

## Composables

- Place composables in `app/composables/`
- Name them with `use` prefix: `useAuth.ts`, `useApi.ts`
- Return reactive refs (not raw values)
- Use auto-import (no manual import needed)

## Pages

- Place pages in `app/pages/`
- Use file-based routing:
  - `app/pages/users/index.vue` → `/users`
  - `app/pages/users/[id].vue` → `/users/:id`
- Use `<script setup lang="ts">` for all pages
- Use `definePageMeta()` for page metadata

## Layouts

- Place layouts in `app/layouts/`
- Use `definePageMeta({ layout: 'default' })` to assign layouts
- Default layout: `app/layouts/default.vue`

## Middleware

- Place route middleware in `app/middleware/`
- Use `defineNuxtRouteMiddleware` to define middleware
- Use `.global.ts` suffix for global middleware: `auth.global.ts`

## API Calls

- Use `$fetch` or `useFetch` with `runtimeConfig.API_BASE_URL`
- Never hardcode API URLs
- Use the `useApi()` composable for all API calls
- Handle errors with `try/catch` or `useFetch` error handling
- Use `useFetch` for SSR-compatible data fetching
- Use `useLazyFetch` for non-critical data (client-side only)

## State Management

- Use `useState()` for simple shared state
- Use Pinia (`@pinia/nuxt`) for complex state
- Never use global variables

## TypeScript

- Use `<script setup lang="ts">` for all components
- Define interfaces in `shared/types/`
- Use `import type` for type-only imports
- Enable strict mode in `tsconfig.json`
- Use `defineProps<T>()` and `defineEmits<T>()` with typed interfaces

## Styling

- Use scoped styles (`<style scoped>`) by default
- Use CSS modules for component-specific styles
- Use Tailwind CSS or a design system for consistency
- Use kebab-case for CSS classes: `user-profile-card`

## SEO

- Use `useSeoMeta()` for meta tags
- Use `definePageMeta()` for page metadata
- Provide `og:` and `twitter:` tags for social sharing

## Performance

- Use `defineAsyncComponent()` for heavy components
- Lazy-load images with `nuxt-img`
- Use `useLazyFetch` for non-critical data
- Enable payload extraction for SSR

## Naming Conventions

- **PascalCase** for Vue components: `UserProfile.vue`
- **camelCase** for composables and utils: `useAuth.ts`
- **kebab-case** for CSS classes: `user-profile-card`
- **UPPER_SNAKE** for env vars: `API_BASE_URL`
