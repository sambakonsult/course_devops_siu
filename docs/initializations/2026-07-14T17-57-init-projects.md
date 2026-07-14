**Timestamp:** 2026-07-14T17:57:00Z

# Initialization Trace — init-projects

## Services Initialized

- **backend-symfony-api** — Symfony 6.4 API skeleton + API bundles
- **frontend-nuxt** — Nuxt 4.4.8 minimal project with app/ directory structure
- **backoffice-nuxt** — Nuxt 4.4.8 minimal project with app/ directory structure

## Symfony Packages Installed

### Production dependencies
- `symfony/framework-bundle` (v6.4.42) — core framework
- `doctrine/orm` (v3.6.7) — Doctrine ORM
- `doctrine/doctrine-bundle` (v2.18.3) — Doctrine Symfony integration
- `doctrine/doctrine-migrations-bundle` (v3.7.0) — database migrations
- `symfony/security-bundle` (v6.4.42) — authentication and authorization
- `symfony/serializer` (v6.4.42) — API response serialization
- `symfony/validator` (v6.4.42) — input validation

### Dev dependencies
- `symfony/maker-bundle` (v1.67.0) — code generator
- `phpunit/phpunit` (v11.5.56) — testing framework
- `doctrine/doctrine-fixtures-bundle` (v4.3.1) — test data fixtures

## Nuxt Packages (both frontend and backoffice)

### Dependencies
- `nuxt` (^4.4.8)
- `vue` (^3.5.39)
- `vue-router` (^5.1.0)

## Files Created

### backend-symfony-api
- `composer.json`, `composer.lock` — Symfony project
- `bin/console` — CLI entry point
- `config/` — configuration files (doctrine.yaml, security.yaml, etc.)
- `public/index.php` — HTTP front controller
- `src/Kernel.php` — application kernel
- `src/Controller/`, `src/Entity/`, `src/Repository/`, `src/Security/`, `src/EventSubscriber/`, `src/DataFixtures/` — source directories
- `migrations/` — Doctrine migrations directory
- `.env` — environment configuration (DATABASE_URL configured for Docker)
- `.dockerignore` — excludes var/, vendor/, tests/, .git/
- `coding_standard.md` — Symfony coding standards
- `ARCHITECTURE.md` — backend architecture documentation
- `Dockerfile` — updated with multi-stage build, healthcheck, APP_ENV=prod

### frontend-nuxt
- `package.json`, `tsconfig.json` — Nuxt 4 project
- `nuxt.config.ts` — configured with runtimeConfig (API_BASE_URL + PUBLIC_API_BASE_URL)
- `app/app.vue` — root component
- `app/composables/useApi.ts` — API composable (SSR + client-side)
- `app/assets/`, `app/components/`, `app/layouts/`, `app/middleware/`, `app/pages/`, `app/plugins/`, `app/utils/` — Nuxt 4 directories
- `server/api/`, `server/routes/`, `server/middleware/`, `server/utils/` — server directories
- `shared/`, `modules/`, `layers/` — shared code directories
- `public/` — static files
- `.dockerignore` — excludes node_modules/, .nuxt/, .output/, dist/
- `coding_standard.md` — Nuxt 4 coding standards
- `ARCHITECTURE.md` — frontend architecture documentation
- `Dockerfile` — updated with multi-stage build, Node 22, non-root user, healthcheck

### backoffice-nuxt
- Same structure as frontend-nuxt (port 3001)
- `coding_standard.md` — Nuxt 4 coding standards
- `ARCHITECTURE.md` — backoffice architecture documentation

## Docker Changes

### docker-compose.yml
- Added `API_BASE_URL=http://backend-symfony-api:80/api/v1` env var to frontend-nuxt
- Added `PUBLIC_API_BASE_URL=http://localhost:8080/api/v1` env var to frontend-nuxt
- Added `API_BASE_URL=http://backend-symfony-api:80/api/v1` env var to backoffice-nuxt
- Added `PUBLIC_API_BASE_URL=http://localhost:8080/api/v1` env var to backoffice-nuxt

### Dockerfiles
- **backend-symfony-api**: multi-stage build (composer:2.7 builder + php:8.2-apache production), APP_ENV=prod, healthcheck
- **frontend-nuxt**: multi-stage build (node:22-alpine builder + production), non-root user, healthcheck, SSR server output
- **backoffice-nuxt**: same as frontend on port 3001

### nginx.conf
- Updated /api/ proxy comments to clarify: SSR calls go directly via Docker network, browser calls go through nginx

## Direct Communication Setup

The front-ends communicate with the backend using two URLs:

1. **SSR (server-side rendering)** — `API_BASE_URL=http://backend-symfony-api:80/api/v1` — direct Docker network call, no reverse proxy
2. **Client-side (browser)** — `PUBLIC_API_BASE_URL=http://localhost:8080/api/v1` — browser calls go through nginx /api/ proxy to backend

The `useApi()` composable automatically selects the correct URL based on `import.meta.server`:
- On server (SSR): uses `API_BASE_URL` (Docker network)
- On client (browser): uses `PUBLIC_API_BASE_URL` (via nginx or direct port access)
