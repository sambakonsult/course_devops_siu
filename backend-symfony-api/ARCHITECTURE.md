# Architecture — backend-symfony-api

## Overview

Symfony 6.4 API serving JSON responses at `/api/v1`. The API is consumed directly by the Nuxt 4 frontends (`frontend-nuxt` and `backoffice-nuxt`) over the Docker network (`siu-network`).

## Architecture Pattern

MVC with thin controllers:
- **Controllers** — receive HTTP request, call services, return JSON response
- **Services** — contain business logic, interact with repositories
- **Repositories** — query the database via Doctrine ORM
- **Entities** — plain PHP objects mapped to database tables via Doctrine attributes

## Directory Structure

```
backend-symfony-api/
├─ bin/console              # CLI entry point
├─ config/                  # Configuration files
│  ├─ packages/             # Per-package config (doctrine.yaml, security.yaml, etc.)
│  ├─ routes/               # Route definitions
│  └─ services.yaml         # Service container config
├─ migrations/              # Database migrations (Doctrine)
├─ public/index.php         # HTTP front controller
├─ src/
│  ├─ Kernel.php            # Application kernel
│  ├─ Controller/           # API controllers
│  ├─ Entity/               # Doctrine entities
│  ├─ Repository/           # Doctrine repositories
│  ├─ Security/             # Security voters, authenticators
│  ├─ EventSubscriber/      # Event subscribers
│  └─ DataFixtures/         # Test data fixtures
├─ tests/                   # PHPUnit tests
├─ var/                     # Cache, logs (runtime generated)
└─ vendor/                  # Composer dependencies
```

## Request Flow

```
HTTP Request
  → public/index.php (front controller)
  → Kernel (boots application, loads bundles)
  → Router (matches URL to controller via attributes)
  → Controller (receives request, calls service)
  → Service (business logic, calls repository)
  → Repository (queries database via Doctrine ORM)
  → Database (PostgreSQL)
  → Serializer (transforms entity to JSON)
  → JsonResponse (HTTP response)
```

## Database

- **Engine:** PostgreSQL 16 (via `db-postgres` Docker service)
- **ORM:** Doctrine ORM with PHP attribute mapping
- **Migrations:** Doctrine migrations in `migrations/`
- **Connection string:** `postgresql://siu:siu@db-postgres:5432/siu?serverVersion=16&charset=utf8`
- **Entities:** `src/Entity/` — plain PHP objects with `#[ORM\Entity]` attribute
- **Repositories:** `src/Repository/` — custom query methods extend `ServiceEntityRepository`

## Security

- Single firewall in `config/packages/security.yaml`
- Password hashing: `auto` (bcrypt or argon2 depending on PHP version)
- Authorization: voters in `src/Security/` for fine-grained access control
- Secrets: environment variables in `.env`, Symfony secrets for production

## API Conventions

- RESTful endpoints under `/api/v1`
- Proper HTTP status codes (200, 201, 204, 400, 401, 403, 404, 422, 500)
- Serialization groups (`#[Groups]`) to control response shape
- Input validation with the Validator component
- Pagination for list endpoints

## Communication with Frontends

The front-ends call the backend directly over the Docker network:

```
frontend-nuxt  ──HTTP──→  backend-symfony-api:80/api/v1
backoffice-nuxt ──HTTP──→  backend-symfony-api:80/api/v1
```

- No reverse proxy for API calls — nginx only serves front-end HTML/assets
- `API_BASE_URL` environment variable: `http://backend-symfony-api:80/api/v1`
- CORS configured to allow front-end origins

## Testing

- **Framework:** PHPUnit
- **Unit tests:** `tests/` — test services and business logic
- **Functional tests:** `tests/Controller/` — test API endpoints
- **Smoke tests:** test that all URLs return expected status codes
- **Fixtures:** `src/DataFixtures/` — test data via Doctrine fixtures bundle

## Docker

- **Base image:** `php:8.2-apache` (or `php:8.2-fpm-alpine` with separate web server)
- **Multi-stage build:** composer install in builder, production image in final stage
- **Non-root user:** run as `www-data`
- **Healthcheck:** verify PHP-FPM or Apache is responding
- **Environment:** `APP_ENV=prod` in production image
- **Network:** `siu-network` (Docker bridge network)
