# Feature Request: init-projects

## Summary
Initialize the Symfony 6.4 API backend and both Nuxt 4 frontends (frontend-nuxt and backoffice-nuxt) with community best practices, architecture documentation, and coding standards. Front-ends communicate directly with the backend over the Docker network without a reverse proxy for API calls.

## Requirements
- Initialize backend-symfony-api with Symfony 6.4 skeleton + API bundles (Doctrine, Security, Serializer, Validator, Maker, PHPUnit, Fixtures)
- Initialize frontend-nuxt with Nuxt 4 project structure (app/ directory)
- Initialize backoffice-nuxt with Nuxt 4 project structure (app/ directory)
- Configure direct backend communication via runtimeConfig.API_BASE_URL (http://backend-symfony-api:80/api/v1)
- Create coding_standard.md for each service
- Create ARCHITECTURE.md for each service
- Update Dockerfiles with best practices (multi-stage, non-root, healthcheck)
- Update docker-compose.yml with API_BASE_URL environment variables
- Update nginx.conf to remove /api/ proxy (direct communication)

## Constraints
- Must use existing PostgreSQL database (db-postgres service)
- Must preserve existing docker-compose.yml service names and ports
- Must use Docker network siu-network for inter-service communication
- No reverse proxy for API calls — fronts call backend directly

## Goals
- All three services initialized with proper framework structure
- Each service has coding_standard.md and ARCHITECTURE.md
- Front-ends can reach backend via Docker network without nginx proxy
- Dockerfiles follow ISO 27001 security and ISO 25010 reliability best practices

## Non-Goals
- Does not create any business logic or endpoints
- Does not configure CI/CD pipelines
- Does not set up production deployment

## Affected Services
- backend-symfony-api
- frontend-nuxt
- backoffice-nuxt
- nginx (config update only)

## Notes
- API base URL pattern: /api/v1
- PostgreSQL connection: postgresql://siu:siu@db-postgres:5432/siu?serverVersion=16&charset=utf8
- Frontend port: 3000, Backoffice port: 3001, Backend port: 8080:80
