# DevOps SIU — Quiz

This quiz is designed to challenge your understanding of the Dockerized SIU project.
Answer each question before checking the answer key at the bottom.

---

## Questions

### 1 — Project Structure

How many services are defined in the `docker-compose.yml` file, and what are their names?

### 2 — Docker Compose Version

What version of the Docker Compose file format is used in this project, and where is it specified?

### 3 — Dockerfile Basics

Which Dockerfile uses `php:8.2-apache` as its base image, and why is Apache used instead of a process manager like Supervisor?

### 4 — Secret Management

In the `db-postgres` service, the password is not set directly as an environment variable value. Instead, a file is used. What is the name of the environment variable that points to this file, and what is the path of the file inside the container?

### 5 — Port Mapping

The `backend-symfony-api` container exposes port 80 internally but maps it to a different host port. What is the host port, and where is this mapping defined?

### 6 — Nginx Reverse Proxy

In the `nginx.conf` file, three `location` blocks are defined. What URL path is routed to the `backoffice-nuxt` container, and what upstream URL does Nginx proxy to?

### 7 — Docker Network

All services are connected to a shared network. What is the name of this network, and what driver is used for it?

### 8 — Service Dependencies

The `nginx` service uses `depends_on` to declare dependencies. List the three services it depends on and explain what `depends_on` guarantees (and what it does **not** guarantee).

### 9 — Volume Persistence

Which service uses a named volume, what is the volume name, and what directory inside the container is mounted to it?

### 10 — Nuxt Dev Server

Both `frontend-nuxt` and `backoffice-nuxt` use `npx nuxi dev` to start the application. Why is the `--host 0.0.0.0` flag necessary in a Docker container?

### 11 — PHP Extensions

The `backend-symfony-api` Dockerfile installs several PHP extensions via `docker-php-ext-install`. Which extension is required to connect to the PostgreSQL database, and which one provides internationalization support?

### 12 — S3 Mock

The `file-storage-s3` Dockerfile is based on `adobe/s3mock`. What is the purpose of S3Mock, and why would you use it in a development environment instead of a real AWS S3 bucket?

### 13 — Restart Policy

Every service in the `docker-compose.yml` uses `restart: unless-stopped`. Explain the difference between `unless-stopped`, `always`, and `on-failure` restart policies.

### 14 — Nginx Configuration Placement

In the `nginx/Dockerfile`, the custom `nginx.conf` is copied to `/etc/nginx/conf.d/default.conf`. Why is it placed in the `conf.d` directory rather than replacing `/etc/nginx/nginx.conf` directly?

### 15 — Proxy Headers

The `nginx.conf` sets several `proxy_set_header` directives (`Host`, `X-Real-IP`, `X-Forwarded-For`, `X-Forwarded-Proto`). Explain the purpose of `X-Forwarded-For` and why these headers matter when using a reverse proxy.

### 16 — Build Context

Each service in the `docker-compose.yml` specifies a `build` field with a path like `./backend-symfony-api`. Explain what the build context is, how Docker uses it, and what would happen if a service had no Dockerfile in its build context directory.

---

## Answer Key

<details>
<summary>Click to reveal answers</summary>

### Answer 1
Six services: `db-postgres`, `file-storage-s3`, `backend-symfony-api`, `frontend-nuxt`, `backoffice-nuxt`, and `nginx`.

### Answer 2
Version `3.8`, specified at the top of `docker-compose.yml` with `version: "3.8"`.

### Answer 3
The `backend-symfony-api/Dockerfile`. Apache is used because the `php:8.2-apache` image bundles PHP with the Apache web server, which is a common setup for serving Symfony applications without needing a separate process manager.

### Answer 4
The environment variable is `POSTGRES_PASSWORD_FILE` and the file path inside the container is `/tmp/secret_password`. Using `POSTGRES_PASSWORD_FILE` instead of `POSTGRES_PASSWORD` avoids exposing the password as a plain-text environment variable.

### Answer 5
The host port is `8080`. The mapping `"8080:80"` is defined in the `ports` section of the `backend-symfony-api` service in `docker-compose.yml`.

### Answer 6
The URL path `/backoffice/` is routed to the `backoffice-nuxt` container. Nginx proxies to `http://backoffice-nuxt:3001/`.

### Answer 7
The network is named `siu-network` and uses the `bridge` driver, which is the default Docker network driver for single-host communication between containers.

### Answer 8
The three dependencies are `frontend-nuxt`, `backoffice-nuxt`, and `backend-symfony-api`. `depends_on` guarantees that the dependency containers are **started** before the dependent container, but it does **not** guarantee that the service inside the container is **ready** to accept connections (e.g., PostgreSQL may still be initializing).

### Answer 9
The `db-postgres` service uses a named volume called `db-postgres-data`, which is mounted to `/var/lib/postgresql/data` inside the container. This ensures database data persists across container restarts.

### Answer 10
By default, Nuxt's dev server binds to `localhost` (127.0.0.1), which means it is only accessible from inside the container. Using `--host 0.0.0.0` binds the server to all network interfaces, making it accessible from outside the container (and from other containers on the Docker network).

### Answer 11
`pdo_pgsql` is the extension required to connect to PostgreSQL. `intl` provides internationalization support (used by Symfony for locale-aware features such as date/number formatting and translations).

### Answer 12
S3Mock is a lightweight service that emulates the AWS S3 API locally. It is used in development to avoid needing real AWS credentials, to eliminate cloud costs, and to allow offline testing of file storage functionality.

### Answer 13
- **`always`**: The container always restarts, even if manually stopped.
- **`unless-stopped`**: The container restarts automatically, but if it was manually stopped, it stays stopped (even after Docker daemon restart).
- **`on-failure`**: The container restarts only when it exits with a non-zero (error) exit code.

### Answer 14
The main `/etc/nginx/nginx.conf` includes all files in `/etc/nginx/conf.d/` via an `include` directive. Placing the custom config in `conf.d/default.conf` allows it to be loaded automatically without modifying the main Nginx configuration, keeping the base image's defaults intact.

### Answer 15
`X-Forwarded-For` carries the original client IP address through the reverse proxy so the backend knows the real client IP. Without these headers, the backend would only see the proxy's IP. They are essential for logging, rate limiting, and security checks behind a reverse proxy.

### Answer 16
The build context is the directory passed to `build` (e.g., `./backend-symfony-api`). Docker sends this entire directory to the daemon as the context for the build, and the `Dockerfile` inside it is used to build the image. If no `Dockerfile` exists in that directory, the build would fail with an error.

</details>
