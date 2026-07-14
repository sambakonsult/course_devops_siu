---
description: Initialize Symfony 6 API and Nuxt 4 frontends with community best practices, architecture docs, and coding standards
---

## Input
- `docs/feature-requests/<name>.md` — project initialization request containing:
  - Project name and description
  - Which services to initialize (backend-symfony-api, frontend-nuxt, backoffice-nuxt — or all)
  - API base URL pattern (e.g., `/api/v1`)
  - Any additional bundles/modules to install

## Context
- `docker-compose.yml` — current service architecture and port mappings
- `docs/WORKFLOW-CONVENTION.md` — workflow conventions
- `docs/QUALITY-REFERENCE.md` — ISO quality criteria reference
- `scripts/git-flow-check.sh` — pre-flight check script
- `scripts/git-flow-branch.sh` — branch creation script
- Existing `Dockerfile` files — to update after initialization
- Existing service directories — to understand what already exists

## Process
1. Run `bash scripts/git-flow-check.sh` — if exit code 1, STOP and report the blocking issue
2. Run `bash scripts/git-flow-branch.sh feature init-projects` — creates and switches to `feature/init-projects` branch
3. Read the input initialization request file
4. Read `docker-compose.yml` to understand current service architecture and port mappings

### Phase A — Initialize Symfony 6.4 API (`backend-symfony-api/`)

5. If `backend-symfony-api/composer.json` already exists, skip to step 10
6. Create the Symfony 6.4 skeleton project:
   - Run `composer create-project symfony/skeleton:"6.4.*" backend-symfony-api-tmp` inside the `backend-symfony-api` directory
   - Move all generated files into `backend-symfony-api/` (preserving the existing `Dockerfile`)
   - Remove the temporary directory
7. Install API-essential packages:
   - `composer require doctrine/orm` — Doctrine ORM for database management
   - `composer require doctrine/doctrine-migrations-bundle` — database migrations
   - `composer require symfony/security-bundle` — authentication and authorization
   - `composer require symfony/serializer` — API response serialization
   - `composer require symfony/validator` — input validation
   - `composer require symfony/maker-bundle --dev` — code generator (dev only)
   - `composer require phpunit/phpunit --dev` — testing framework (dev only)
   - `composer require doctrine/doctrine-fixtures-bundle --dev` — test data fixtures (dev only)
8. Configure Doctrine in `config/packages/doctrine.yaml`:
   - Database driver: `postgresql`
   - Use `DATABASE_URL` environment variable
   - Server version: `16` (matches `db-postgres` service)
9. Configure environment variables in `.env`:
   - `APP_ENV=dev`
   - `APP_SECRET=<generated-secret>`
   - `DATABASE_URL=postgresql://siu:siu@db-postgres:5432/siu?serverVersion=16&charset=utf8`
   - Copy `.env` to `.env.local` for local overrides
10. Verify the Symfony directory structure matches the official best practices:
    ```
    backend-symfony-api/
    ├─ bin/
    │  └─ console
    ├─ config/
    │  ├─ packages/
    │  ├─ routes/
    │  └─ services.yaml
    ├─ migrations/
    ├─ public/
    │  └─ index.php
    ├─ src/
    │  ├─ Kernel.php
    │  ├─ Controller/
    │  ├─ Entity/
    │  ├─ Repository/
    │  ├─ Security/
    │  ├─ EventSubscriber/
    │  └─ DataFixtures/
    ├─ tests/
    ├─ var/
    └─ vendor/
    ```
11. Create `backend-symfony-api/coding_standard.md` with the following content (Symfony best practices):
    - **Directory structure** — follow the default Symfony directory structure (see step 10)
    - **Controllers** — extend `AbstractController`, use PHP attributes for routing (`#[Route]`), use dependency injection (type-hint constructor or action arguments), keep controllers thin (glue code only, no business logic)
    - **Routing** — use PHP attributes (`#[Route('/api/v1/users', methods: ['GET'])]`), prefix all API routes with `/api/v1`, use HTTP method verbs in route paths
    - **Business logic** — do NOT create bundles for application logic, use PHP namespaces to organize code, put business logic in services (not controllers), make services private whenever possible, use autowiring and autoconfiguration
    - **Doctrine entities** — use PHP attributes for mapping (not YAML or XML), entities go in `src/Entity/`, repositories go in `src/Repository/`, use `#[ORM\Entity]` and `#[ORM\Table]` attributes
    - **Configuration** — use environment variables for infrastructure config (`DATABASE_URL`, `APP_SECRET`), use Symfony secrets for sensitive values in production, use parameters for application config in `config/services.yaml`, use constants for options that rarely change
    - **Security** — define a single firewall, use the `auto` password hasher, use voters for fine-grained security, never hardcode secrets
    - **Forms** — define forms as PHP classes, add form buttons in templates (not in form classes), define validation constraints on the underlying object
    - **Templates** — use snake_case for template names and variables, prefix template fragments with underscore (`_fragment.html.twig`)
    - **Tests** — smoke test all URLs, hard-code URLs in functional tests, use PHPUnit, put tests in `tests/` following the same structure as `src/`
    - **Naming conventions** — PascalCase for classes, camelCase for methods and variables, UPPER_SNAKE for constants, snake_case for template names
    - **API conventions** — return JSON responses using `JsonResponse` or `Serializer`, use proper HTTP status codes (200, 201, 204, 400, 401, 403, 404, 422, 500), use `#[Groups]` serialization groups to control response shape, validate input with `Validator`
    - **CORS** — configure CORS in `config/packages/cors.yaml` or via `nelmio/cors-bundle` if needed, allow origins from front-end services
12. Update `backend-symfony-api/Dockerfile` to follow best practices:
    - Use multi-stage build (composer install in builder stage, production image in final stage)
    - Pin PHP version: `FROM php:8.2-fpm-alpine` (or `apache` if keeping Apache)
    - Install `composer` in the image
    - Run `composer install --no-dev --optimize-autoloader` during build
    - Set `APP_ENV=prod` in Dockerfile environment
    - **Security (ISO 27001)** — run as non-root user, do not expose `.env` file
    - **Reliability (ISO 25010)** — set healthcheck (`php-fpm-healthcheck` or custom)
    - **Performance (ISO 25010)** — use `.dockerignore` to exclude `var/`, `vendor/`, `tests/`

### Phase B — Initialize Nuxt 4 Frontend (`frontend-nuxt/`)

13. If `frontend-nuxt/package.json` already exists with `nuxt` dependency, skip to step 17
14. Create the Nuxt 4 project:
    - Run `npm create nuxt@latest frontend-nuxt-tmp` inside the `frontend-nuxt` directory
    - Move all generated files into `frontend-nuxt/` (preserving the existing `Dockerfile`)
    - Remove the temporary directory
    - Ensure `nuxt.config.ts` has `compatibilityVersion: 4` or the project uses Nuxt 4 directory structure
15. Verify the Nuxt 4 directory structure:
    ```
    frontend-nuxt/
    ├─ app/
    │  ├─ assets/
    │  ├─ components/
    │  ├─ composables/
    │  ├─ layouts/
    │  ├─ middleware/
    │  ├─ pages/
    │  ├─ plugins/
    │  ├─ utils/
    │  ├─ app.config.ts
    │  ├─ app.vue
    │  └─ error.vue
    ├─ public/
    ├─ server/
    │  ├─ api/
    │  ├─ routes/
    │  ├─ middleware/
    │  └─ utils/
    ├─ shared/
    ├─ modules/
    ├─ layers/
    ├─ nuxt.config.ts
    ├─ package.json
    └─ tsconfig.json
    ```
16. Configure `nuxt.config.ts` for direct backend communication (no reverse proxy):
    - Set `runtimeConfig` with `API_BASE_URL` pointing to the Docker network address:
      ```ts
      runtimeConfig: {
        API_BASE_URL: process.env.API_BASE_URL || 'http://backend-symfony-api:80/api/v1',
      }
      ```
    - The front-end calls the backend directly over the Docker network (`siu-network`)
    - No nginx reverse proxy needed for API calls — nginx is only for serving the front-end in production
17. Create a composable `app/composables/useApi.ts` for API calls:
    ```ts
    export function useApi() {
      const config = useRuntimeConfig()
      const baseURL = config.public.API_BASE_URL

      return {
        get: <T>(url: string) => $fetch<T>(`${baseURL}${url}`, { method: 'GET' }),
        post: <T>(url: string, body: any) => $fetch<T>(`${baseURL}${url}`, { method: 'POST', body }),
        put: <T>(url: string, body: any) => $fetch<T>(`${baseURL}${url}`, { method: 'PUT', body }),
        delete: <T>(url: string) => $fetch<T>(`${baseURL}${url}`, { method: 'DELETE' }),
      }
    }
    ```
18. Create `frontend-nuxt/coding_standard.md` with the following content (Nuxt 4 best practices):
    - **Directory structure** — follow the Nuxt 4 `app/` directory structure (see step 15), keep app code in `app/`, server code in `server/`, shared code in `shared/`
    - **Components** — place Vue components in `app/components/`, use auto-import (no manual import needed), use PascalCase for component file names (`UserProfile.vue`), use multi-word names to avoid HTML conflicts
    - **Composables** — place composables in `app/composables/`, name them with `use` prefix (`useAuth.ts`, `useApi.ts`), return reactive refs (not raw values)
    - **Pages** — place pages in `app/pages/`, use file-based routing (`app/pages/users/index.vue` → `/users`, `app/pages/users/[id].vue` → `/users/:id`), use `<script setup lang="ts">` for all components
    - **Layouts** — place layouts in `app/layouts/`, use `definePageMeta({ layout: 'default' })` to assign layouts
    - **Middleware** — place route middleware in `app/middleware/`, use `defineNuxtRouteMiddleware`, name them with `.global.ts` suffix for global middleware
    - **API calls** — use `$fetch` or `useFetch` with `runtimeConfig.API_BASE_URL`, never hardcode API URLs, use the `useApi()` composable for all API calls, handle errors with `try/catch` or `useFetch` error handling
    - **State management** — use `useState()` for simple shared state, use Pinia (`@pinia/nuxt`) for complex state, never use global variables
    - **TypeScript** — use `<script setup lang="ts">` for all components, define interfaces in `shared/types/`, use `import type` for type-only imports, enable strict mode in `tsconfig.json`
    - **Styling** — use scoped styles (`<style scoped>`) by default, use CSS modules for component-specific styles, use Tailwind CSS or a design system for consistency
    - **SEO** — use `useSeoMeta()` for meta tags, use `definePageMeta()` for page metadata, provide `og:` and `twitter:` tags for social sharing
    - **Performance** — use `defineAsyncComponent()` for heavy components, lazy-load images with `nuxt-img`, use `useLazyFetch` for non-critical data, enable payload extraction for SSR
    - **Naming conventions** — PascalCase for Vue components (`UserProfile.vue`), camelCase for composables and utils (`useAuth.ts`), kebab-case for CSS classes (`user-profile-card`), UPPER_SNAKE for env vars (`API_BASE_URL`)
19. Update `frontend-nuxt/Dockerfile` to follow best practices:
    - Use `node:22-alpine` (Nuxt 4 requires Node 22+)
    - Multi-stage build: install deps → build → production image
    - Run `npm ci` (not `npm install`) for reproducible builds
    - Run `npm run build` and serve with `node .output/server/index.mjs`
    - Set `API_BASE_URL` environment variable
    - **Security (ISO 27001)** — run as non-root user, do not expose `.env` file
    - **Reliability (ISO 25010)** — set healthcheck
    - **Performance (ISO 25010)** — use `.dockerignore` to exclude `node_modules/`, `.nuxt/`, `.output/`

### Phase C — Initialize Nuxt 4 Backoffice (`backoffice-nuxt/`)

20. Repeat steps 13-19 for `backoffice-nuxt/`, with these differences:
    - Port: `3001` (already in `docker-compose.yml`)
    - `nuxt.config.ts` `runtimeConfig.API_BASE_URL` same as frontend (both communicate directly with backend over Docker network)
    - `coding_standard.md` is identical to frontend (same Nuxt 4 standards)
    - Dockerfile uses `--port 3001` in the serve command

### Phase D — Architecture Documentation

21. Create `backend-symfony-api/ARCHITECTURE.md` describing:
    - **Overview** — Symfony 6.4 API serving JSON responses at `/api/v1`
    - **Architecture pattern** — MVC with thin controllers, business logic in services, Doctrine ORM for persistence
    - **Directory structure** — the full tree from step 10 with one-line descriptions per directory
    - **Request flow** — HTTP request → `public/index.php` (front controller) → Kernel → Controller → Service → Repository → Database → Serializer → JSON response
    - **Database** — PostgreSQL via Doctrine ORM, migrations in `migrations/`, entities in `src/Entity/`, repositories in `src/Repository/`
    - **Security** — single firewall, JWT or session auth, voters for authorization, bcrypt/argon2 password hashing
    - **API conventions** — RESTful endpoints under `/api/v1`, proper HTTP status codes, serialization groups for response shape, input validation with Validator
    - **Communication with frontends** — front-ends call `http://backend-symfony-api:80/api/v1` directly over Docker network (no reverse proxy for API), CORS configured to allow front-end origins
    - **Testing** — PHPUnit in `tests/`, smoke tests for URLs, functional tests for controllers, unit tests for services
    - **Docker** — PHP 8.2 FPM/Apache, multi-stage build, non-root user, healthcheck
22. Create `frontend-nuxt/ARCHITECTURE.md` describing:
    - **Overview** — Nuxt 4 SSR application serving the public-facing front-end
    - **Architecture pattern** — Nuxt 4 with `app/` directory, file-based routing, auto-imports, SSR by default
    - **Directory structure** — the full tree from step 15 with one-line descriptions per directory
    - **Data flow** — user navigates → Nuxt router → page component → `useApi()` composable → `$fetch` to `http://backend-symfony-api:80/api/v1` → JSON response → render
    - **Backend communication** — direct HTTP calls over Docker network (`siu-network`), no reverse proxy for API calls, `runtimeConfig.API_BASE_URL` as single source of truth for API base URL
    - **State management** — `useState()` for simple state, Pinia for complex state
    - **Styling** — scoped styles, Tailwind CSS or design system
    - **Docker** — Node 22 Alpine, multi-stage build, SSR server output, non-root user, healthcheck
23. Create `backoffice-nuxt/ARCHITECTURE.md` — same as frontend with port `3001` and backoffice-specific description

### Phase E — Docker Compose and Nginx

24. Update `docker-compose.yml` if needed:
    - Ensure `backend-symfony-api` exposes port `8080:80`
    - Ensure `frontend-nuxt` exposes port `3000:3000`
    - Ensure `backoffice-nuxt` exposes port `3001:3001`
    - Add `API_BASE_URL` environment variable to both Nuxt services:
      ```yaml
      environment:
        - API_BASE_URL=http://backend-symfony-api:80/api/v1
      ```
    - All services on `siu-network` (already present)
25. Update `nginx/nginx.conf` — nginx serves only front-end HTML/assets, API calls go directly from browser to backend:
    - Keep `/` → `frontend-nuxt:3000`
    - Keep `/backoffice/` → `backoffice-nuxt:3001`
    - Remove `/api/` proxy (front-ends call backend directly, no reverse proxy for API)
    - Or keep `/api/` proxy only for browser-side direct calls if needed (document the choice in the trace)

### Phase F — Trace and Verification

26. Write the initialization trace to `docs/initializations/<timestamp>-init-projects.md` containing:
    - **Services initialized** — which services were set up
    - **Symfony packages installed** — list of composer packages
    - **Nuxt packages installed** — list of npm packages
    - **Files created** — list of all files created (coding_standard.md, ARCHITECTURE.md, composables, configs)
    - **Docker changes** — Dockerfile updates, docker-compose.yml changes, nginx.conf changes
    - **Direct communication setup** — how front-ends reach the backend (Docker network, no reverse proxy)
27. Include a `**Timestamp:** <ISO 8601 UTC>` line at the top of the trace file
28. Log the timestamp inline for each phase completed
29. Run `/verify-output` to check coherence of all created/modified files — if FAILED, fix critical issues before committing
30. Run `/git-commit` to commit all changes on the feature branch and merge back to `develop`

## Output
- `docs/initializations/<timestamp>-init-projects.md` — complete trace of initialization, with timestamp
- `backend-symfony-api/` — full Symfony 6.4 project with `composer.json`, `src/`, `config/`, `public/`, etc.
- `backend-symfony-api/coding_standard.md` — Symfony coding standards
- `backend-symfony-api/ARCHITECTURE.md` — backend architecture documentation
- `frontend-nuxt/` — full Nuxt 4 project with `app/`, `nuxt.config.ts`, `package.json`, etc.
- `frontend-nuxt/coding_standard.md` — Nuxt 4 coding standards
- `frontend-nuxt/ARCHITECTURE.md` — frontend architecture documentation
- `frontend-nuxt/app/composables/useApi.ts` — API composable for direct backend communication
- `backoffice-nuxt/` — full Nuxt 4 project (same structure as frontend)
- `backoffice-nuxt/coding_standard.md` — Nuxt 4 coding standards
- `backoffice-nuxt/ARCHITECTURE.md` — backoffice architecture documentation
- Updated `docker-compose.yml` — with `API_BASE_URL` environment variables
- Updated `Dockerfile` files — with best practices (multi-stage, non-root, healthcheck)
- Updated `nginx/nginx.conf` — API proxy removed or documented
