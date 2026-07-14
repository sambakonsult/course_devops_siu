# Module 1 Questionnaire — Docker Images, Deployment, Network Isolation & Cloud Architecture

**25 questions with hidden answers. Click "Show answer" to reveal.**

---

## Section A — Docker Image Production (Questions 1–6)

### Q1. Multi-Stage Build Fundamentals

A developer writes the following Dockerfile for a Node.js API:

```dockerfile
FROM node:latest
WORKDIR /app
COPY . .
RUN npm install
RUN npm test
CMD ["node", "index.js"]
```

List **four** production-grade problems with this Dockerfile and explain how to fix each one.

<details>
<summary>Show answer</summary>

1. **`latest` tag** — Unpredictable base image. Fix: pin to a specific version, e.g. `node:20.11-alpine`.
2. **`COPY . .` before dependency install** — Invalidates the layer cache on every code change and copies unwanted files (`.git`, `.env`, secrets). Fix: copy `package*.json` first, run `npm ci`, then copy source. Add a `.dockerignore` file.
3. **No multi-stage build** — Build tools and dev dependencies remain in the final image, inflating its size and attack surface. Fix: use a builder stage for install + test, then copy only production artifacts to a minimal final stage.
4. **Running as root** — A compromised container gives the attacker root access. Fix: create a non-root user (`adduser -S appuser`) and add `USER appuser` before `CMD`.
5. **No `HEALTHCHECK`** — The orchestrator cannot detect a container that is running but not serving traffic. Fix: add a `HEALTHCHECK` instruction that calls the `/health` endpoint.
6. **`npm install` instead of `npm ci`** — Non-reproducible installs. Fix: use `npm ci` for deterministic builds.

</details>

---

### Q2. Layer Caching Strategy

You are building a Docker image for a Node.js application. The source code changes frequently but `package.json` rarely changes. Explain **why** you should copy `package*.json` and run `npm ci` **before** copying the application source code. What happens to the build cache if you reverse this order?

<details>
<summary>Show answer</summary>

Docker builds images layer by layer. Each instruction creates a layer, and Docker caches layers based on the input state. If `package*.json` is copied and `npm ci` is run first, that layer is cached and reused on every subsequent build as long as `package.json` does not change — even when source code changes. Only the `COPY . .` layer and layers after it are invalidated.

If you reverse the order (`COPY . .` first, then `npm ci`), every source code change invalidates the `COPY` layer, which in turn invalidates the `npm ci` layer. The dependency install step — the slowest part of the build — runs on every build, even when dependencies have not changed. This can add minutes to every build for no reason.

**Correct order:**
```dockerfile
COPY package*.json ./
RUN npm ci
COPY . .
```

</details>

---

### Q3. Secret Management in Docker Images

A developer hardcodes a database password in a Dockerfile using `ENV DB_PASSWORD=s3cr3t`, then removes the line in a later commit. Explain why the password is **still recoverable** and describe the correct approach to inject secrets.

<details>
<summary>Show answer</summary>

Docker images are built as a stack of immutable layers. Even if a line is removed in a later commit, the layer that contained `ENV DB_PASSWORD=s3cr3t` still exists in the image history. Running `docker history <image>` reveals the instruction and the secret value. The layer is never deleted — it is simply not part of the final filesystem view.

**Correct approaches:**
- **Runtime injection via environment variables** — Pass secrets through `docker run -e DB_PASSWORD=...` or Docker Compose `environment:` referencing a `.env` file that is never committed to Git.
- **Build args for build-time-only secrets** — Use `ARG` for values needed during build (e.g., `NEXT_PUBLIC_API_URL`). These are not persisted in the final image's runtime environment, though they still appear in build history. For truly sensitive build-time secrets, use Docker BuildKit's `--mount=type=secret`.
- **Docker Secrets / external secret managers** — In production, use Docker Swarm secrets, Kubernetes secrets, or tools like Vault.

</details>

---

### Q4. Practical Case: Frontend Dockerfile Analysis

The Gros Bras frontend is a Next.js application that is built to static files and served by NGINX in production. Explain **why** the production stage uses `nginx:1.25-alpine` instead of `node:20.11-alpine`. What are the concrete benefits in terms of image size, security, and runtime performance?

<details>
<summary>Show answer</summary>

Once a Next.js application is statically exported (`npm run build` produces static HTML/CSS/JS in the `out/` directory), Node.js is no longer needed at runtime. The files are served as static assets.

**Benefits of using NGINX instead of Node.js:**
- **Image size**: `nginx:1.25-alpine` is approximately 7–10 MB. `node:20.11-alpine` is approximately 150–180 MB. The production image is drastically smaller, reducing pull time, storage cost, and attack surface.
- **Security**: NGINX runs as the `nginx` user by default (non-root). Fewer installed packages means fewer potential CVEs. No Node.js runtime means no risk of server-side JavaScript injection.
- **Performance**: NGINX is a dedicated static file server and reverse proxy optimized for serving static content. It handles concurrent connections more efficiently than Node.js for this purpose.
- **Attack surface**: No `node_modules`, no package manager, no JavaScript runtime — nothing for an attacker to exploit beyond the static file server itself.

</details>

---

### Q5. .dockerignore File Design

You are containerizing a Node.js application. List the **minimum set of entries** that must appear in the `.dockerignore` file and explain the purpose of each one.

<details>
<summary>Show answer</summary>

```text
node_modules       # Installed locally; would overwrite the clean install inside the container and bloat the build context
.env               # Contains live secrets (API keys, DB passwords) — must never enter the image
.env.*             # Covers .env.local, .env.production, etc.
.git               # Version control metadata — not needed at runtime, adds megabytes to the context
*.test.*           # Test files — not needed in the production image
*.spec.*           # Spec files — same reason
Dockerfile         # The Dockerfile itself is not needed inside the image
README.md          # Documentation — not needed at runtime
```

The `.dockerignore` file serves two purposes: (1) it reduces the build context size, speeding up `docker build`, and (2) it prevents secrets and unnecessary files from leaking into image layers.

</details>

---

### Q6. Practical Case: Image Validation

You have built an image tagged `swe313-api:v1`. Write the **exact commands** to verify the following four production requirements:
1. The image runs as a non-root user.
2. No secrets are leaked in any layer.
3. The final image is under 200 MB.
4. The health check reports a healthy status when the container is running.

<details>
<summary>Show answer</summary>

```bash
# 1. Verify non-root user
docker inspect swe313-api:v1 | grep User
# Expected: "User": "appuser" (not empty, not "root")

# 2. Check layer history for leaked secrets
docker history swe313-api:v1 --no-trunc
# Inspect every layer for ENV, ARG, or COPY instructions that might contain secrets

# 3. Verify image size
docker images swe313-api:v1
# Check the SIZE column — must be under 200 MB

# 4. Run the container and check health status
docker run -d -p 3000:3000 --name api-test swe313-api:v1
docker inspect --format='{{.State.Health.Status}}' api-test
# Expected: "healthy" (may take a few seconds after start-period)
```

</details>

---

## Section B — Container Networking & Isolation (Questions 7–11)

### Q7. Docker Network Modes

Name the **four** Docker network modes and explain when each should be used. For each mode, state whether DNS-based service discovery works.

<details>
<summary>Show answer</summary>

| Mode | Description | DNS Resolution | Use Case |
|------|-------------|----------------|----------|
| **bridge** (default) | Each container gets a private IP on a virtual bridge network. | Only on **user-defined** bridge networks (not the default `bridge`). | Multi-container applications on a single host. Always create custom bridge networks for multi-container setups. |
| **host** | The container shares the host's network stack. No isolation. | N/A (uses host networking directly). | Performance-sensitive workloads where network isolation is not required. Rarely used in production. |
| **none** | No network interface. The container is completely isolated. | No. | Security-sensitive tasks that require no network access (e.g., offline data processing). |
| **overlay** | Multi-host networking. Connects containers across different machines. | Yes. | Container orchestration with Docker Swarm or multi-host deployments. |

**Key point**: On the default `bridge` network, Docker does **not** provide DNS resolution by service name. You must create a user-defined bridge network (`docker network create my-net`) for containers to reach each other by name.

</details>

---

### Q8. Practical Case: Broken docker-compose.yml Diagnosis

A team has the following `docker-compose.yml`. The frontend container cannot reach the backend. Diagnose **all three errors** and provide the corrected file.

```yaml
version: '3.8'
services:
  frontend:
    image: nginx:1.25-alpine
    ports:
      - '8080:80'
    environment:
      - API_URL=http://localhost:3000
    networks:
      - frontend-net
  backend:
    image: swe313-api:v1
    ports:
      - '3000:3000'
    networks:
      - backend-net
networks:
  frontend-net:
  backend-net:
```

<details>
<summary>Show answer</summary>

**Error 1: `API_URL` uses `localhost`**
Inside a container, `localhost` refers to the container itself, not another service. The frontend's `localhost:3000` points to the frontend container's own port 3000, where nothing is listening. The correct value is the service name: `http://backend:3000`.

**Error 2: Services are on different isolated networks**
`frontend-net` and `backend-net` are separate networks with no bridge between them. The frontend and backend cannot communicate because they share no common network. Both services must be attached to at least one shared network.

**Error 3 (bonus): No health-check dependency**
The frontend may start and attempt to reach the backend before the backend is ready. A `depends_on` with `condition: service_healthy` ensures correct startup order.

**Corrected file:**
```yaml
version: '3.8'
services:
  frontend:
    image: nginx:1.25-alpine
    ports:
      - '8080:80'
    environment:
      - API_URL=http://backend:3000   # Fixed: use service name, not localhost
    networks:
      - app-net                        # Fixed: shared network
    depends_on:
      backend:
        condition: service_healthy     # Fixed: wait for backend health

  backend:
    image: swe313-api:v1
    ports:
      - '3000:3000'
    networks:
      - app-net                        # Fixed: shared network
    healthcheck:
      test: ['CMD-SHELL', 'wget -qO- http://localhost:3000/health || exit 1']
      interval: 15s
      timeout: 5s
      retries: 3

networks:
  app-net:                             # Single shared network
```

</details>

---

### Q9. Three-Network Isolation Architecture

In the Gros Bras workshop, the Docker Compose stack uses **three isolated networks**: `proxy-net`, `app-net`, and `data-net`. For each container below, state which network(s) it is connected to and explain **why** the database is unreachable from the NGINX proxy.

| Container | Network(s) |
|-----------|-----------|
| proxy (NGINX) | ? |
| frontend | ? |
| backoffice | ? |
| backend (functions) | ? |
| database | ? |

<details>
<summary>Show answer</summary>

| Container | Network(s) | Rationale |
|-----------|-----------|-----------|
| **proxy (NGINX)** | `proxy-net` only | The proxy is the single public entry point. It only needs to reach the frontend and backend, both of which are also on `proxy-net`. |
| **frontend** | `proxy-net` + `app-net` | Must be reachable from the proxy (public traffic) and must communicate with the backoffice and backend on the internal network. |
| **backoffice** | `app-net` only | Internal-only. Never reachable from `proxy-net`, so the proxy cannot route external traffic to it. The NGINX config blocks `/admin` with `deny all`. |
| **backend (functions)** | `proxy-net` + `app-net` + `data-net` | The only container that bridges all three networks. It receives API requests from the proxy, serves the frontend/backoffice on `app-net`, and queries the database on `data-net`. |
| **database** | `data-net` only | Isolated. Only the backend can reach it. No other container and no host port mapping exists. |

**Why the database is unreachable from the proxy:**
The proxy is on `proxy-net` only. The database is on `data-net` only. These two networks have no container in common that bridges them. Docker networks are isolated L2 segments — a container on one network cannot reach a container on another network unless it is connected to both. Since no path exists from `proxy-net` to `data-net`, the database is completely invisible to the proxy. Additionally, `data-net` is marked `internal: true`, which blocks external routing entirely.

</details>

---

### Q10. Practical Case: Network Troubleshooting Commands

A colleague reports that the frontend container in a Docker Compose stack cannot reach the backend. List the **diagnostic commands** you would run, in order, to identify the root cause. For each command, state what information it reveals.

<details>
<summary>Show answer</summary>

```bash
# Step 1: List all Docker networks and verify both services share at least one
docker network ls

# Step 2: Inspect which network each container is attached to
docker inspect <frontend_container> | grep -A20 Networks
docker inspect <backend_container> | grep -A20 Networks
# Reveals: whether the two containers share a common network.

# Step 3: Attempt DNS resolution from inside the frontend container
docker exec frontend nslookup backend
# Reveals: whether Docker's embedded DNS can resolve the service name.
# If this fails, the containers are likely on different networks.

# Step 4: Attempt a direct HTTP request from frontend to backend by name
docker exec frontend curl http://backend:3000/health
# Reveals: whether the application layer can reach the backend.
# If DNS resolves but curl fails, check security groups or firewall rules.

# Step 5: Attempt to ping by IP (bypass DNS)
docker exec frontend ping <backend_IP>
# Reveals: whether there is network connectivity at all.
# Find the backend IP with: docker inspect <backend_container> | grep IPAddress

# Step 6: Inspect the network configuration in detail
docker network inspect <network_name>
# Reveals: all containers attached to the network, subnet, gateway, and IPAM config.
```

</details>

---

### Q11. VPC and Subnet Design for Isolation

Design a three-tier cloud network for an e-commerce platform with the following requirements:
- A public-facing web application (two instances for redundancy)
- A backend API that must not be directly accessible from the internet
- A PostgreSQL database that must not be reachable from outside the private subnet
- All instances must pull software updates from the internet
- The architecture must tolerate the failure of a single availability zone
- Budget constraint: minimize the number of NAT gateways

Provide the **subnet layout** (CIDR ranges, type, and what each hosts) and explain how the NAT gateway budget constraint is satisfied.

<details>
<summary>Show answer</summary>

**VPC**: `10.0.0.0/16`

| AZ | Subnet CIDR | Type | Hosts |
|----|-------------|------|-------|
| AZ-1 | `10.0.1.0/24` | Public | Load Balancer, NAT Gateway |
| AZ-1 | `10.0.11.0/24` | Private (App) | Web/API instance 1 |
| AZ-1 | `10.0.21.0/24` | Private (Data) | PostgreSQL primary |
| AZ-2 | `10.0.2.0/24` | Public | Load Balancer (second node) |
| AZ-2 | `10.0.12.0/24` | Private (App) | Web/API instance 2 |
| AZ-2 | `10.0.22.0/24` | Private (Data) | PostgreSQL replica (optional) |

**Network components:**
- **Internet Gateway (IGW)**: Attached to the VPC. Routes traffic for public subnets.
- **NAT Gateway**: Placed in `AZ-1` public subnet only. Both private subnets in AZ-1 route outbound traffic through it. Private subnets in AZ-2 also route through this single NAT Gateway (cross-AZ traffic incurs a small data transfer charge but saves the cost of a second NAT Gateway).
- **Route Tables**:
  - Public subnets: `0.0.0.0/0 → IGW`
  - Private subnets: `0.0.0.0/0 → NAT Gateway`
- **Security Groups**:
  - Load Balancer SG: inbound 80/443 from `0.0.0.0/0`, outbound to App SG on application port.
  - App SG: inbound from Load Balancer SG only, outbound to Data SG on 5432 and to `0.0.0.0/0` on 443 (for updates).
  - Data SG: inbound from App SG on 5432 only, outbound none (or restricted).

**Budget constraint**: A single NAT Gateway in AZ-1 serves all private subnets. This avoids the cost of a second NAT Gateway in AZ-2 (~$32/month per NAT Gateway plus data processing charges). The trade-off is that if AZ-1 fails, instances in AZ-2 lose internet access for pulling updates. For the workshop/budget scenario, this is acceptable. In a production environment with a higher budget, a second NAT Gateway in AZ-2 would provide cross-AZ resilience.

</details>

---

## Section C — Deployment & Production Readiness (Questions 12–15)

### Q12. EC2 Security Group Design

You are deploying the Gros Bras five-container stack on an AWS EC2 instance. The stack exposes only NGINX (ports 80 and 443) to the public internet. All other containers communicate on internal Docker networks.

Write the **inbound security group rules** and explain why ports 3000, 3001, 5042, and 5432 must **never** be opened.

<details>
<summary>Show answer</summary>

| Port | Protocol | Source | Purpose |
|------|----------|--------|---------|
| 22 | TCP | My IP only | SSH access for instance management. Never `0.0.0.0/0`. |
| 80 | TCP | `0.0.0.0/0` | HTTP — NGINX receives and redirects to HTTPS. |
| 443 | TCP | `0.0.0.0/0` | HTTPS — The application entry point. |
| All | All | — (outbound) | All outbound traffic allowed (pull images, install packages). |

**Why internal ports must never be opened:**
- **Port 3000** (frontend): NGINX already proxies traffic to the frontend on the internal `proxy-net`. Opening it would allow direct access, bypassing the reverse proxy and its TLS termination.
- **Port 3001** (backoffice): The backoffice is internal-only by design. Opening it would expose the admin dashboard to the public internet, which is explicitly forbidden by the architecture.
- **Port 5042** (backend API): The backend should only receive traffic routed by NGINX. Direct access bypasses the proxy's rate limiting, TLS, and access control.
- **Port 5432** (PostgreSQL): The database contains sensitive data. It must only be reachable from the backend container on `data-net`. Opening it to the internet would be a critical security breach.

The principle: **only the reverse proxy is exposed. All other services are reachable exclusively through internal Docker networks.**

</details>

---

### Q13. Practical Case: Smoke Testing a Live Deployment

After deploying the Gros Bras stack on an EC2 instance with public IP `203.0.113.42`, write the **exact smoke test commands** and the expected result for each. What does a passing smoke test prove about the security posture?

<details>
<summary>Show answer</summary>

```bash
# Test 1: Health endpoint (must succeed)
curl http://203.0.113.42/health
# Expected: 200 OK

# Test 2: Backoffice blocked (must be forbidden)
curl http://203.0.113.42/admin
# Expected: 403 Forbidden

# Test 3: Backend port unreachable (must time out)
curl http://203.0.113.42:5042
# Expected: connection timed out (port not in security group)

# Test 4: Database port unreachable (must time out)
curl http://203.0.113.42:5432
# Expected: connection timed out (database not exposed)

# Test 5: Backoffice port unreachable (must time out)
curl http://203.0.113.42:3001
# Expected: connection timed out (backoffice not exposed)
```

**What a passing smoke test proves:**
1. The reverse proxy (NGINX) is the **single public entry point** — only ports 80 and 443 are open.
2. The backoffice is **inaccessible from the internet** (403 on `/admin`).
3. Backend, database, and backoffice ports are **not reachable** from outside the EC2 instance — they exist only on internal Docker networks.
4. All secrets were **injected at runtime** via `.env` and are not present in any image layer.
5. The security posture **matches the architecture design** — the deployment enforces the isolation constraints defined in the Compose file.

</details>

---

### Q14. Docker Compose Startup Order and Health Checks

In the Gros Bras `docker-compose.yml`, the `backend` service has the following configuration:

```yaml
backend:
  depends_on:
    database:
      condition: service_healthy
  healthcheck:
    test: ['CMD-SHELL', 'wget -qO- http://localhost:5042/health || exit 1']
    interval: 15s
    timeout: 5s
    retries: 3
```

Explain the **complete startup sequence** for the entire stack (all five services) and what happens if the database takes 30 seconds to become healthy.

<details>
<summary>Show answer</summary>

**Startup sequence (dependency order):**

1. **`database`** starts first. No `depends_on` — it is the root dependency. Docker Compose starts the PostgreSQL container. The health check runs `pg_isready` every 10 seconds. The database is marked `healthy` once PostgreSQL accepts connections.

2. **`backend`** starts only after `database` reaches `service_healthy`. If the database takes 30 seconds to become healthy, the backend container is **not started** during those 30 seconds. Once the database is healthy, the backend starts and its own health check begins polling `http://localhost:5042/health` every 15 seconds.

3. **`frontend`** starts only after `backend` reaches `service_healthy`. It will not start until the backend's health check reports healthy (which may take 15–45 seconds after the backend container starts, depending on `start-period` and application boot time).

4. **`backoffice`** starts only after `backend` reaches `service_healthy` (same condition as frontend). It may start in parallel with the frontend since both depend on the same condition.

5. **`proxy`** starts only after **both** `frontend` and `backend` reach `service_healthy`. The proxy is the last service to start, ensuring that when it begins accepting traffic on ports 80/443, all upstream services are ready to serve.

**If the database takes 30 seconds:**
- The database container starts immediately.
- The backend, frontend, backoffice, and proxy containers are **not created** until the database health check passes (after ~30 seconds).
- Once the database is healthy, the chain proceeds: backend starts → backend health check passes → frontend and backoffice start → their health checks pass → proxy starts.
- Total startup time: approximately 30s (database) + 15–30s (backend boot + health check) + 15–30s (frontend/backoffice boot + health check) = ~60–90 seconds total.

This design prevents cascading failures: no service attempts to connect to an upstream dependency that is not yet ready.

</details>

---

### Q15. End-to-End Practical Case: From Dockerfile to Secure Deployment

You are given a Node.js API with `package.json`, `index.js`, and unit tests. You must containerize it and deploy it as part of a multi-container stack behind an NGINX reverse proxy on an AWS EC2 instance.

**Task**: Write a complete, production-grade multi-stage Dockerfile that satisfies ALL of the following requirements:
1. Pinned base image (not `latest`)
2. Builder stage installs all dependencies and runs tests
3. Production stage contains only runtime artifacts (no dev dependencies, no build tools)
4. Non-root user named `appuser`
5. `HEALTHCHECK` calling `/health` on port 3000
6. Final image must be under 200 MB

Then explain how you would verify that **no secret has leaked** into the image before pushing it to a container registry.

<details>
<summary>Show answer</summary>

**Dockerfile:**

```dockerfile
# ── Stage 1: builder ──────────────────────────────────────
FROM node:20.11-alpine AS builder
WORKDIR /app

# Copy manifests first to exploit layer caching
COPY package*.json ./
RUN npm ci

# Copy source and run tests
COPY . .
RUN npm test

# Remove dev dependencies — only production deps remain
RUN npm prune --production

# ── Stage 2: production image ─────────────────────────────
FROM node:20.11-alpine AS production

# Create non-root user
RUN addgroup -S appgroup && adduser -S appuser -G appgroup
WORKDIR /app

# Copy only production artifacts from the builder stage
COPY --from=builder --chown=appuser:appgroup /app/node_modules ./node_modules
COPY --from=builder --chown=appuser:appgroup /app/index.js ./

USER appuser
EXPOSE 3000

HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
  CMD wget -qO- http://localhost:3000/health || exit 1

CMD ["node", "index.js"]
```

**Accompanying `.dockerignore`:**
```text
node_modules
.env
.env.*
.git
*.test.*
*.spec.*
Dockerfile
README.md
```

**Verification that no secret has leaked:**

```bash
# 1. Inspect every layer in the image history (full, untruncated)
docker history swe313-api:v1 --no-trunc
# Manually review each layer for ENV, ARG, or COPY instructions containing secrets.
# Even if a secret was added and later removed, the intermediate layer persists.

# 2. Inspect the image configuration for environment variables
docker inspect swe313-api:v1 | grep -A50 "Env"
# Confirm no API keys, passwords, or tokens appear in the runtime environment.

# 3. Verify the user is non-root
docker inspect swe313-api:v1 | grep User
# Expected: "User": "appuser"

# 4. Verify image size
docker images swe313-api:v1
# Confirm SIZE column is under 200 MB

# 5. Run the container and inspect its runtime environment
docker run --rm swe313-api:v1 env
# Confirm no secrets are present in the container's environment
# (secrets should be injected at runtime via docker run -e or Compose environment)
```

If any secret is found in `docker history` output, the image must be **rebuilt from scratch** with the secret removed from all layers. Simply removing the line in a new build is not sufficient — the old image and its layers must be deleted from the local cache and the registry.

</details>

---

## Section D — Cloud Architecture & AWS Solutions (Questions 16–25)

### Q16. Choosing the Right Cloud Delivery Model

A startup team of 6 developers wants to deploy a Python web application quickly. They have no dedicated DevOps engineer and no time to manage operating systems, patching, or server scaling. However, they need full control over their application code and environment variables.

Which cloud delivery model (IaaS, PaaS, or SaaS) is the best fit? Justify your choice and name **two** concrete AWS services that implement this model for web applications.

<details>
<summary>Show answer</summary>

**PaaS (Platform as a Service)** is the best fit. The team wants to deploy application code without managing the underlying OS, patching, or scaling — exactly what PaaS provides. They retain control over their code and configuration (environment variables), while the provider handles infrastructure.

**Two AWS PaaS services for web applications:**
1. **AWS Elastic Beanstalk** — Upload code, AWS handles capacity provisioning, load balancing, auto-scaling, and application health monitoring.
2. **AWS App Runner** — Fully managed container application service. Deploy from source code or a container image; AWS handles scaling, load balancing, and TLS.

**Why not IaaS?** IaaS (e.g., EC2) would require the team to manage OS patching, security updates, scaling policies, and load balancer configuration — work they explicitly want to avoid.
**Why not SaaS?** SaaS is a finished product (e.g., Gmail, Jira). The team needs to run their own code, not consume a pre-built application.

</details>

---

### Q17. VPC Design for a Regulated Healthcare Application

A healthcare SaaS company must deploy its application on AWS. Regulatory requirements state:
- Patient data must never traverse the public internet.
- The database must be in a private subnet with no internet route.
- Application servers must download security patches from the internet.
- The application must be accessible to authorized clinicians via the internet on port 443 only.

Design the **VPC network topology**: list the subnets (type, CIDR, purpose), the network components needed, and the route table configuration for each subnet type.

<details>
<summary>Show answer</summary>

**VPC**: `10.1.0.0/16` (region: e.g., `eu-west-3`)

| Subnet | AZ | CIDR | Type | Purpose |
|--------|-----|------|------|---------|
| `public-a` | eu-west-3a | `10.1.1.0/24` | Public | Application Load Balancer, NAT Gateway |
| `public-b` | eu-west-3b | `10.1.2.0/24` | Public | ALB (second AZ), NAT Gateway (optional, for HA) |
| `app-a` | eu-west-3a | `10.1.11.0/24` | Private | Application servers (EC2/ECS) |
| `app-b` | eu-west-3b | `10.1.12.0/24` | Private | Application servers (second AZ) |
| `data-a` | eu-west-3a | `10.1.21.0/24` | Private | RDS PostgreSQL primary |
| `data-b` | eu-west-3b | `10.1.22.0/24` | Private | RDS PostgreSQL standby (Multi-AZ) |

**Network components:**
- **Internet Gateway (IGW)**: Attached to the VPC. Allows public subnets to reach the internet.
- **NAT Gateway**: Placed in `public-a`. Allows `app-a` and `app-b` to initiate outbound connections for security patches without being reachable from the internet.
- **Application Load Balancer (ALB)**: In public subnets. Terminates TLS on port 443, forwards traffic to application servers in private subnets.
- **VPC Endpoints (optional but recommended)**: Interface endpoints for SSM, Secrets Manager, and KMS — keeps management traffic off the public internet.

**Route tables:**

| Subnet type | Destination | Target |
|-------------|-------------|--------|
| Public | `10.1.0.0/16` | Local |
| Public | `0.0.0.0/0` | IGW |
| Private (App) | `10.1.0.0/16` | Local |
| Private (App) | `0.0.0.0/0` | NAT Gateway |
| Private (Data) | `10.1.0.0/16` | Local |
| Private (Data) | — (no default route) | No internet access at all |

**Key point**: The data subnet has **no route to the NAT Gateway or IGW**. The database is completely isolated from the internet. Only application servers in `app-a`/`app-b` can reach it via the security group rules.

</details>

---

### Q18. Security Group vs. NACL — When to Use Which

A junior cloud engineer asks you: "Why do I need both Security Groups and Network ACLs? They both filter traffic." Explain the **four key differences** between Security Groups and Network ACLs and give a concrete scenario where a NACL is necessary but a Security Group is not sufficient.

<details>
<summary>Show answer</summary>

| Aspect | Security Group (SG) | Network ACL (NACL) |
|--------|---------------------|---------------------|
| **Statefulness** | Stateful — return traffic is automatically allowed, regardless of rules. | Stateless — return traffic must be explicitly allowed by rules. |
| **Scope** | Applied to individual instances (ENI-level). | Applied to an entire subnet. |
| **Rule evaluation** | All rules are evaluated before deciding to allow or deny. | Rules are evaluated in order (by rule number); first match wins. |
| **Allow/Deny** | Only allow rules exist. You cannot explicitly deny a specific IP. | Both allow and deny rules exist. You can explicitly block a specific IP or range. |

**Scenario where a NACL is necessary:**
A malicious IP address `203.0.113.66` is repeatedly scanning your application. You want to block this IP at the network edge before it reaches any instance. Security Groups **cannot deny** — they can only allow. You would need a NACL with an explicit deny rule:

```
Rule # | Type | Protocol | Source | Action
100    | ALL  | ALL      | 203.0.113.66/32 | DENY
200    | ALL  | ALL      | 0.0.0.0/0       | ALLOW
```

This blocks the attacker at the subnet boundary, before traffic reaches any Security Group evaluation.

</details>

---

### Q19. Practical Case: High-Availability Architecture for an E-Commerce Platform

You are designing the AWS architecture for an e-commerce platform that processes 10,000 orders per day. Requirements:
- The web application must survive the loss of an entire Availability Zone
- The database must have automatic failover with no data loss
- The application must auto-scale during flash sales (traffic spikes of 10x)
- HTTPS only; all HTTP traffic must redirect to HTTPS
- Cost must be optimized for normal traffic (not just peak)

Design the architecture: list each AWS service used, its role, and how the auto-scaling and failover mechanisms work.

<details>
<summary>Show answer</summary>

**Architecture components:**

| AWS Service | Role | Configuration |
|-------------|------|---------------|
| **Route 53** | DNS | Hosted zone for the domain. Health checks on the ALB endpoint. |
| **Application Load Balancer (ALB)** | Traffic distribution | Multi-AZ (at least 2 subnets). Port 80 redirects to 443. Port 443 terminates TLS (ACM certificate). Forwards to the Auto Scaling Group. |
| **AWS Certificate Manager (ACM)** | TLS certificates | Provisioned and managed TLS certificate attached to the ALB. Auto-renewal enabled. |
| **Auto Scaling Group (ASG)** | Compute scaling | EC2 instances across 2 AZs. Min: 2, Max: 10, Desired: 2. Scaling policy: target tracking on 70% average CPU utilization. |
| **Amazon RDS (PostgreSQL)** | Database | Multi-AZ enabled. Primary in AZ-1, synchronous standby in AZ-2. Automatic failover: if the primary fails, RDS promotes the standby (typically 60–120 seconds). No data loss due to synchronous replication. |
| **ElastiCache (Redis)** | Session store & caching | Multi-AZ with automatic failover. Reduces database load during flash sales. |
| **Amazon S3** | Static assets | Stores product images, CSS, JS. Served via CloudFront. |
| **Amazon CloudFront** | CDN | Caches static assets at edge locations. Reduces load on the ALB during traffic spikes. |
| **NAT Gateway** | Outbound internet | One per AZ (for HA) or one in a single AZ (budget-constrained). Allows private subnet instances to pull updates. |

**How auto-scaling works during a flash sale:**
1. Traffic increases 10x. The ALB distributes requests across all healthy instances.
2. Average CPU utilization rises above the 70% target. CloudWatch triggers the ASG scaling policy.
3. The ASG launches new instances (up to Max: 10) in the least-utilized AZ.
4. New instances register with the ALB target group after passing health checks.
5. CloudFront absorbs most static asset traffic, so the new instances only handle dynamic API requests.
6. When traffic subsides, CPU drops below 70%, and the ASG terminates excess instances (cooldown period prevents thrashing).

**How AZ failover works:**
1. If AZ-1 becomes unavailable, the ALB automatically stops routing to instances in AZ-1 and sends all traffic to AZ-2 instances.
2. RDS detects the primary failure and promotes the standby in AZ-2 to primary. The connection string remains the same (CNAME updates automatically).
3. ElastiCache fails over to the replica in AZ-2.
4. The ASG launches replacement instances in AZ-2 to maintain the desired capacity.
5. Route 53 health checks continue to pass as long as the ALB has healthy targets.

</details>

---

### Q20. NAT Gateway vs. Internet Gateway — Cost and Use Case Analysis

A company has a VPC with two private subnets containing 20 EC2 instances that need to download software updates from the internet. The CFO asks why they are paying ~$32/month for a NAT Gateway when they already have an Internet Gateway attached to the VPC.

Explain the **functional difference** between an IGW and a NAT Gateway, why the IGW alone is not sufficient, and propose a **cost optimization** if the instances only need updates once a month.

<details>
<summary>Show answer</summary>

**Internet Gateway (IGW):**
- Attached at the VPC level.
- Allows **bidirectional** traffic: instances in public subnets can reach the internet AND the internet can reach them (if they have a public IP).
- Free — no per-hour or per-GB charges.
- Only useful for public subnets. Private subnets have no route to the IGW.

**NAT Gateway:**
- Placed in a public subnet.
- Allows **outbound-only** traffic: instances in private subnets can initiate connections to the internet, but the internet cannot initiate connections to them.
- Charged per-hour (~$0.045/hr = ~$32/month) plus per-GB data processing (~$0.045/GB).
- Required for private subnet instances to reach the internet.

**Why the IGW alone is not sufficient:**
The 20 EC2 instances are in **private subnets** — they have no public IP and no route to the IGW. Routing `0.0.0.0/0` directly to the IGW from a private subnet would make the instances reachable from the internet, violating the security requirement. The NAT Gateway sits in the public subnet, translates the private IPs to its own public IP, and forwards the traffic through the IGW — providing outbound access without inbound exposure.

**Cost optimization for monthly-only updates:**
- **Delete the NAT Gateway after updates and recreate it next month.** NAT Gateways are billed per-hour. If updates are only needed once a month, the team can:
  1. Create the NAT Gateway in the public subnet.
  2. Update the private subnet route table to point `0.0.0.0/0` to the NAT Gateway.
  3. Run updates on all 20 instances.
  4. Delete the NAT Gateway and remove the route.
  5. Cost: ~$0.045 × a few hours = a few cents per month instead of $32/month.
- **Alternative**: Use **AWS Systems Manager (SSM) Session Manager** with VPC endpoints to patch instances without any internet access. VPC endpoints for SSM are free (interface endpoints) or low-cost (Gateway endpoints). This eliminates the need for a NAT Gateway entirely for patching.

</details>

---

### Q21. Practical Case: Choosing Between EC2, ECS, and Lambda

A media processing company needs to run a workflow that:
- Receives video uploads (variable frequency: 0 to 500 uploads per hour)
- Transcodes each video into 3 formats (CPU-intensive, 2–5 minutes per video)
- Stores the output in S3
- Must be cost-efficient at low traffic but scale to handle spikes

Compare **EC2 with Auto Scaling**, **ECS (Fargate)**, and **Lambda** for this workload. Recommend the best option and justify your choice with at least **three** criteria.

<details>
<summary>Show answer</summary>

| Criterion | EC2 + ASG | ECS Fargate | Lambda |
|-----------|-----------|-------------|--------|
| **Scaling speed** | Minutes (boot EC2, start container) | Seconds (start Fargate task) | Milliseconds (invoke function) |
| **Cost at low traffic** | Pay for min instances 24/7 even with 0 uploads | Pay per task-second; 0 cost when idle | Pay per request + execution time; 0 cost when idle |
| **Max execution time** | Unlimited | Unlimited | 15 minutes max (video transcoding can take 2–5 min — within limit but close) |
| **CPU/memory control** | Full control (instance types) | Configurable per task (up to 4 vCPU / 30 GB) | Limited (up to 6 vCPU / 10 GB) |
| **Operational overhead** | High (OS patching, AMI updates, scaling config) | Medium (task definitions, no OS management) | Low (no servers, no containers to manage) |

**Recommendation: ECS Fargate**

**Justification:**
1. **Cost efficiency**: Fargate charges per-task-second. When there are 0 uploads, the cost is $0. EC2 with ASG requires a minimum of 1–2 instances running 24/7 ($30–60/month minimum). Lambda is also cost-efficient at low traffic but has a 15-minute timeout — risky for large videos.
2. **Execution time safety**: Video transcoding takes 2–5 minutes. Lambda's 15-minute limit is technically sufficient but leaves no margin for larger files. ECS Fargate has no execution time limit.
3. **Resource control**: Transcoding is CPU-intensive. Fargate allows configuring up to 4 vCPU and 30 GB memory per task. Lambda's 6 vCPU / 10 GB limit may be insufficient for high-resolution videos.
4. **Scaling**: ECS can scale from 0 to dozens of tasks in seconds using Service Auto Scaling with CloudWatch alarms or step scaling. EC2 ASG scaling takes minutes (AMI boot + container start).

**Architecture**: S3 upload event → EventBridge → ECS Fargate task (transcode) → S3 output bucket. The Fargate task starts on demand, processes the video, and terminates. No idle compute cost.

</details>

---

### Q22. RDS Multi-AZ vs. Read Replicas — Understanding the Difference

A product manager asks: "We have Multi-AZ enabled on our RDS database, so we can handle more read traffic by sending queries to the standby, right?" Explain why this is **incorrect** and describe the actual purpose of each feature. When should you use both?

<details>
<summary>Show answer</summary>

**This is incorrect.** Multi-AZ and Read Replicas serve fundamentally different purposes.

**RDS Multi-AZ:**
- **Purpose**: High availability and disaster recovery, not performance.
- **Mechanism**: Synchronous replication to a standby instance in a different AZ. The standby is **not readable** — it exists solely as a failover target.
- **Failover**: Automatic. If the primary fails, RDS promotes the standby (typically 60–120 seconds). The connection endpoint (CNAME) updates automatically, so applications reconnect without changing connection strings.
- **Cost**: You pay for both the primary and standby instance.
- **When to use**: Any production database that cannot tolerate downtime. Required for SLAs.

**RDS Read Replica:**
- **Purpose**: Read scaling and performance. Offloads read queries from the primary.
- **Mechanism**: Asynchronous replication to one or more readable replica instances. Each replica has its own endpoint. Applications must be modified to route read queries to the replica endpoint.
- **Failover**: Not automatic (can be promoted manually to become a standalone primary, but this requires application changes).
- **Cost**: You pay for each replica instance.
- **When to use**: Read-heavy workloads (e.g., analytics dashboards, reporting, search indexing) where the primary is bottlenecked by read traffic.

**When to use both:**
A production e-commerce platform with:
- **Multi-AZ** for the primary database — ensures the database survives an AZ failure (HA).
- **Read Replicas** (also Multi-AZ enabled) for reporting and analytics — offloads read traffic while also being individually highly available.

```
Primary (AZ-1, Multi-AZ) ←→ Standby (AZ-2, not readable)
       ↓ (async replication)
Read Replica 1 (AZ-1, Multi-AZ) ←→ Standby (AZ-2, not readable)
Read Replica 2 (AZ-2, Multi-AZ) ←→ Standby (AZ-1, not readable)
```

</details>

---

### Q23. Practical Case: Designing a Secure API Backend on AWS

A fintech startup needs to deploy a REST API with the following constraints:
- The API must be accessible from the internet via HTTPS
- The API servers must not have public IP addresses
- The API must authenticate requests using API keys stored in AWS
- Database credentials must never appear in application code or environment files
- All API traffic must be logged for audit compliance

Design the complete AWS architecture: list every service, its role, and how each security constraint is satisfied.

<details>
<summary>Show answer</summary>

**Architecture:**

| AWS Service | Role | Security Constraint Addressed |
|-------------|------|-------------------------------|
| **Route 53** | DNS resolution | Routes the custom domain to the ALB. |
| **Application Load Balancer (ALB)** | Public entry point | Placed in public subnets. Terminates TLS (HTTPS only). Forwards to private subnet targets. Health checks on `/health`. |
| **AWS Certificate Manager (ACM)** | TLS certificate management | Provisioned TLS certificate attached to the ALB. Auto-renewal. No manual cert handling. |
| **EC2 / ECS Fargate (in private subnets)** | API servers | No public IP. Only reachable from the ALB via the security group. |
| **API Gateway (optional)** | API key authentication and throttling | Validates API keys before forwarding requests to the ALB or Lambda. Provides per-key usage plans and throttling. |
| **AWS Secrets Manager** | Database credential storage | Stores DB credentials. API servers retrieve them at runtime via the Secrets Manager API. Credentials are rotated automatically. Never in code or `.env` files. |
| **IAM Role** | Instance/task permissions | Grants the API servers permission to read from Secrets Manager and write to CloudWatch. No long-lived access keys. |
| **Amazon RDS (PostgreSQL, Multi-AZ)** | Database | In private data subnets. No public access. Security group allows inbound only from the API server security group on port 5432. |
| **NAT Gateway** | Outbound internet for private subnets | Allows API servers to reach Secrets Manager, package repositories, and other AWS services without a public IP. |
| **VPC Endpoints** | Private AWS service access | Interface endpoints for Secrets Manager and CloudWatch — keeps traffic off the public internet. |
| **CloudWatch Logs** | Audit logging | All API requests logged via ALB access logs and application-level logging to CloudWatch Logs. Retention set per compliance requirements. |
| **CloudTrail** | API audit trail | Logs all AWS API calls (e.g., Secrets Manager access, security group changes) for compliance audit. |

**How each constraint is satisfied:**
1. **HTTPS from the internet**: ALB in public subnets with ACM TLS certificate. Route 53 routes the domain to the ALB.
2. **No public IPs on API servers**: EC2/ECS instances in private subnets. The ALB has the public IP; targets are private.
3. **API key authentication**: API Gateway validates API keys. Only authenticated requests reach the backend.
4. **Database credentials never in code**: Secrets Manager stores and rotates credentials. The application fetches them at runtime via the IAM role. No `.env` file contains the DB password.
5. **Audit logging**: ALB access logs + CloudWatch application logs + CloudTrail AWS API logs. All three provide a complete audit trail.

</details>

---

### Q24. S3 Bucket Security — A Common Misconfiguration

A company stores user-uploaded documents in an S3 bucket. The bucket policy currently allows `s3:GetObject` from `0.0.0.0/0` (public read). The security team has identified three requirements:
1. Objects must only be accessible through a CloudFront distribution (not directly from S3)
2. All objects must be encrypted at rest
3. Access must be logged

Describe the **four configuration changes** needed to satisfy these requirements.

<details>
<summary>Show answer</summary>

**Change 1: Replace the public bucket policy with an Origin Access Control (OAC) policy**

Remove the `s3:GetObject` permission for `0.0.0.0/0`. Instead, create a bucket policy that grants read access **only to the CloudFront distribution** via OAC:

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Service": "cloudfront.amazonaws.com"
      },
      "Action": "s3:GetObject",
      "Resource": "arn:aws:s3:::my-bucket/*",
      "Condition": {
        "StringEquals": {
          "AWS:SourceArn": "arn:aws:cloudfront::123456789012:distribution/EXAMPLE_ID"
        }
      }
    }
  ]
}
```

Enable "Block all public access" on the bucket. Users can now only access objects through the CloudFront URL, not directly from S3.

**Change 2: Enable default encryption (SSE-S3 or SSE-KMS)**

Set the bucket's default encryption to **SSE-S3** (server-side encryption with S3-managed keys) or **SSE-KMS** (with a customer-managed KMS key for stricter control). All new objects are automatically encrypted at rest. No application code changes needed.

```
Bucket → Properties → Default encryption → Enable → SSE-S3 (or SSE-KMS)
```

**Change 3: Enable S3 Server Access Logging**

Configure the bucket to log all access requests to a **separate logging bucket** (never log to the same bucket):

```
Source bucket: my-bucket
Target bucket: my-bucket-access-logs
Log prefix: logs/
```

Alternatively, use **S3 Access Logs → CloudWatch Logs** or **AWS CloudTrail data events** for more structured logging and alerting.

**Change 4: Enforce HTTPS-only access**

Add a bucket policy condition that denies any non-HTTPS request:

```json
{
  "Effect": "Deny",
  "Principal": "*",
  "Action": "s3:*",
  "Resource": "arn:aws:s3:::my-bucket/*",
  "Condition": {
    "Bool": {
      "aws:SecureTransport": "false"
    }
  }
}
```

This ensures all traffic to the bucket (including from CloudFront) uses HTTPS/TLS.

</details>

---

### Q25. End-to-End Case: Architecture Review for a Multi-Tier Application

A company submits the following AWS architecture for your review. The application is a customer-facing booking platform.

**Submitted architecture:**
- Single EC2 instance (t2.micro) running both the Node.js API and NGINX
- MySQL installed on the same EC2 instance
- Elastic IP attached to the EC2 instance
- Security group: inbound 22 (0.0.0.0/0), 80 (0.0.0.0/0), 443 (0.0.0.0/0), 3306 (0.0.0.0/0)
- No VPC configured (using default VPC)
- No backups configured
- No logging configured

Identify **at least seven critical problems** and provide the corrected architecture design.

<details>
<summary>Show answer</summary>

**Critical problems identified:**

1. **Single point of failure**: One EC2 instance running everything. If it fails, the entire platform is down. No high availability, no auto-scaling.
2. **Database on the same instance as the application**: MySQL shares CPU, memory, and disk with the Node.js API. A crash in one takes down both. No automated backups, no failover.
3. **SSH open to 0.0.0.0/0**: Anyone on the internet can attempt brute-force SSH attacks. Must be restricted to specific admin IPs or replaced with SSM Session Manager.
4. **Port 3306 open to 0.0.0.0/0**: The MySQL port is accessible from the entire internet. This is a critical security vulnerability — attackers can scan, exploit, and exfiltrate the database.
5. **No custom VPC**: The default VPC has all subnets public by default. There is no network isolation between tiers. Private subnets are needed for the database and application.
6. **No backups**: No RDS automated backups, no EBS snapshots, no S3 backups. Data loss is inevitable on instance failure.
7. **No logging or monitoring**: No CloudWatch alarms, no CloudTrail, no access logs. The team cannot detect incidents, diagnose issues, or meet compliance requirements.
8. **No TLS certificate management**: No ACM certificate. TLS is likely self-managed on the instance, prone to expiry and misconfiguration.
9. **No CDN**: Static assets are served directly from the EC2 instance, wasting bandwidth and increasing latency for global users.
10. **t2.micro is undersized**: Running Node.js + NGINX + MySQL on 1 vCPU / 1 GB RAM will not handle production traffic.

**Corrected architecture:**

| Component | Service | Configuration |
|-----------|---------|---------------|
| **DNS** | Route 53 | Custom domain, health checks on ALB |
| **CDN** | CloudFront | Caches static assets at edge locations. Origin = ALB for dynamic, S3 for static |
| **TLS** | ACM | Managed certificate on ALB and CloudFront. Auto-renewal |
| **Load Balancer** | ALB | Multi-AZ. Port 80 → redirect to 443. Port 443 → forward to ASG |
| **Compute** | EC2 ASG or ECS Fargate | Min 2 instances across 2 AZs. Auto-scaling on CPU/target tracking. Private subnets only |
| **Database** | RDS MySQL (Multi-AZ) | Private data subnets. Automated backups (7–35 day retention). Automated minor version upgrades. Security group: inbound 3306 from app SG only |
| **Static Assets** | S3 | Private bucket with CloudFront OAC. Default encryption (SSE-KMS). Versioning enabled |
| **Secrets** | Secrets Manager | DB credentials stored and rotated automatically. Retrieved at runtime by the application via IAM role |
| **VPC** | Custom VPC | 10.0.0.0/16. Public subnets (ALB, NAT Gateway). Private app subnets (EC2/ECS). Private data subnets (RDS). 2 AZs minimum |
| **Security Groups** | — | ALB SG: inbound 443 from 0.0.0.0/0. App SG: inbound from ALB SG only. DB SG: inbound 3306 from App SG only. SSH: replaced with SSM Session Manager (no port 22) |
| **Logging** | CloudWatch + CloudTrail | ALB access logs, application logs to CloudWatch Logs, CloudTrail for AWS API audit |
| **Monitoring** | CloudWatch Alarms | CPU > 80%, 5xx error rate > 1%, RDS CPU > 80%, ALB target health < 2 healthy hosts |

**Security group rules (corrected):**

| SG | Inbound | Source |
|----|---------|--------|
| ALB | 443/TCP | 0.0.0.0/0 |
| ALB | 80/TCP | 0.0.0.0/0 (redirect only) |
| App | 443/TCP | ALB SG only |
| DB | 3306/TCP | App SG only |
| — | 22/TCP | **Removed. Use SSM Session Manager.** |
| — | 3306/TCP (public) | **Removed entirely.** |

</details>

---

## Scoring Guide

| Score Range | Level |
|-------------|-------|
| 21–25 correct | Excellent — Production-ready knowledge across Docker, networking, deployment, and cloud architecture |
| 16–20 correct | Good — Solid understanding with minor gaps in advanced cloud scenarios |
| 11–15 correct | Fair — Core concepts understood but practical architecture design needs work |
| 6–10 correct | Below average — Review the module labs, AWS documentation, and retry the practical cases |
| 0–5 correct | Needs improvement — Revisit all module content and hands-on labs |
