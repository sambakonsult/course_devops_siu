# Architecture — backoffice-nuxt

## Overview

Nuxt 4 SSR application serving the backoffice admin interface. Communicates directly with the Symfony 6.4 API backend over the Docker network (`siu-network`) without a reverse proxy for API calls.

## Architecture Pattern

Nuxt 4 with `app/` directory structure, file-based routing, auto-imports, and SSR by default.

## Directory Structure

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
├─ server/             # Server-side code (Nitro)
├─ shared/             # Code shared between app and server
├─ modules/            # Local Nuxt modules
├─ layers/             # Reusable layers
├─ nuxt.config.ts      # Nuxt configuration
├─ package.json
└─ tsconfig.json
```

## Data Flow

```
User navigates
  → Nuxt router (file-based routing)
  → Page component (app/pages/...)
  → useApi() composable (app/composables/useApi.ts)
  → $fetch to http://backend-symfony-api:80/api/v1
  → JSON response from Symfony API
  → Render page (SSR or client-side)
```

## Backend Communication

The backoffice calls the backend directly over the Docker network:

```
backoffice-nuxt  ──HTTP──→  backend-symfony-api:80/api/v1
```

- No reverse proxy for API calls — nginx only serves front-end HTML/assets
- `runtimeConfig.API_BASE_URL` is the single source of truth for API base URL
- Default value: `http://backend-symfony-api:80/api/v1`
- Overridable via `API_BASE_URL` environment variable in `docker-compose.yml`
- The `useApi()` composable wraps `$fetch` calls with the configured base URL

## State Management

- `useState()` for simple shared state (auto-imported)
- Pinia (`@pinia/nuxt`) for complex state if needed
- No global variables

## Styling

- Scoped styles (`<style scoped>`) by default
- Tailwind CSS or design system for consistency

## Docker

- **Base image:** `node:22-alpine` (Nuxt 4 requires Node 22+)
- **Multi-stage build:** install deps → build → production image
- **Serve:** `node .output/server/index.mjs` (Nuxt SSR server on port 3001)
- **Non-root user:** run as non-root
- **Healthcheck:** verify SSR server is responding
- **Environment:** `API_BASE_URL` set via docker-compose
- **Network:** `siu-network` (Docker bridge network)
