# Coding Standard — backend-symfony-api

Based on [Symfony 6.4 Best Practices](https://symfony.com/doc/6.4/best_practices.html).

## Directory Structure

Follow the default Symfony directory structure:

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

## Controllers

- Extend `AbstractController`
- Use PHP attributes for routing: `#[Route('/api/v1/users', methods: ['GET'])]`
- Use dependency injection (type-hint constructor or action arguments)
- Keep controllers thin — glue code only, no business logic
- Return `JsonResponse` or use `Serializer` for API responses

## Routing

- Use PHP attributes (`#[Route]`) — not YAML or XML
- Prefix all API routes with `/api/v1`
- Use HTTP method verbs in route definitions
- Use plural resource names: `/api/v1/users`, `/api/v1/users/{id}`

## Business Logic

- Do NOT create bundles for application logic — use PHP namespaces
- Put business logic in services (not controllers)
- Make services private whenever possible
- Use autowiring and autoconfiguration
- Use YAML format to configure services in `config/services.yaml` when manual config is needed

## Doctrine Entities

- Use PHP attributes for mapping (not YAML or XML)
- Entities go in `src/Entity/`
- Repositories go in `src/Repository/`
- Use `#[ORM\Entity]` and `#[ORM\Table]` attributes
- Use `#[ORM\Column]`, `#[ORM\Id]`, `#[ORM\GeneratedValue]` for fields
- Use `#[ORM\ManyToOne]`, `#[ORM\OneToMany]`, `#[ORM\ManyToMany]` for relations

## Configuration

- Use environment variables for infrastructure config (`DATABASE_URL`, `APP_SECRET`)
- Use Symfony secrets for sensitive values in production
- Use parameters for application config in `config/services.yaml`
- Use constants for options that rarely change

## Security

- Define a single firewall
- Use the `auto` password hasher
- Use voters for fine-grained security restrictions
- Never hardcode secrets
- Validate all user inputs with the Validator component

## Forms

- Define forms as PHP classes (in `src/Form/`)
- Add form buttons in templates (not in form classes)
- Define validation constraints on the underlying object

## Templates

- Use snake_case for template names and variables
- Prefix template fragments with underscore (`_fragment.html.twig`)

## Tests

- Smoke test all URLs
- Hard-code URLs in functional tests
- Use PHPUnit
- Put tests in `tests/` following the same structure as `src/`
- Use MakerBundle's `make:test` command to generate test stubs

## Naming Conventions

- **PascalCase** for classes: `UserController`, `UserRepository`
- **camelCase** for methods and variables: `getUserById`, `$userRepository`
- **UPPER_SNAKE** for constants: `MAX_ITEMS_PER_PAGE`
- **snake_case** for template names: `user_profile.html.twig`

## API Conventions

- Return JSON responses using `JsonResponse` or `Serializer`
- Use proper HTTP status codes:
  - `200` — OK
  - `201` — Created
  - `204` — No Content
  - `400` — Bad Request
  - `401` — Unauthorized
  - `403` — Forbidden
  - `404` — Not Found
  - `422` — Unprocessable Entity (validation error)
  - `500` — Internal Server Error
- Use `#[Groups]` serialization groups to control response shape
- Validate input with the Validator component
- Use pagination for list endpoints (`?page=1&limit=20`)

## CORS

- Configure CORS via `nelmio/cors-bundle` if needed
- Allow origins from front-end services (`http://frontend-nuxt:3000`, `http://backoffice-nuxt:3001`)
- Allow standard methods: `GET`, `POST`, `PUT`, `DELETE`, `OPTIONS`
- Allow `Content-Type` and `Authorization` headers
