---
description: Add a new Docker service — Dockerfile, config, and docker-compose.yml entry
---

## Input
- `docs/feature-requests/<name>.md` — service description with: service name, base image, required ports, dependencies on other services, environment variables, volumes needed

## Context
- `docs/WORKFLOW-CONVENTION.md` — workflow conventions
- `docs/QUALITY-REFERENCE.md` — ISO quality criteria reference
- `scripts/git-flow-check.sh` — pre-flight check script
- `scripts/git-flow-branch.sh` — branch creation script
- `docker-compose.yml` — current service architecture and conventions to follow
- All existing `Dockerfile` files — to follow the same structural pattern
- All existing service directories — to match naming and structure conventions

## Process
1. Run `bash scripts/git-flow-check.sh` — if exit code 1, STOP and report the blocking issue
2. Run `bash scripts/git-flow-branch.sh feature <service-name>` — creates and switches to `feature/<service-name>` branch
3. Read the input service description file
4. Read `docker-compose.yml` to understand the existing service pattern (build, container_name, restart, ports, networks, depends_on, volumes)
5. Read an existing Dockerfile (e.g., `backend-symfony-api/Dockerfile`) to match the structural convention
6. Create the service directory at the project root with the same name as the service
7. Create `Dockerfile` in the new directory:
   - Use the base image specified in the input
   - Install required dependencies
   - Copy source code or config files
   - Expose the specified ports
   - Set the appropriate CMD or ENTRYPOINT
   - **Security (ISO 27001)** — run as non-root user, use multi-stage build to minimize attack surface, pin base image version (not `latest`)
   - **Reliability (ISO 25010)** — set healthcheck, configure graceful shutdown
   - **Performance (ISO 25010)** — use `.dockerignore` to exclude unnecessary files, minimize layer count
8. Create any additional config files specified in the input (e.g., `.conf`, `.env`, secret files)
9. Add the new service to `docker-compose.yml` following the existing pattern:
   - `build: ./<service-name>`
   - `container_name: siu-<service-name>`
   - `restart: unless-stopped`
   - Map ports as specified
   - Add to `siu-network` network
   - Add `depends_on` if the service needs other services
   - Add volumes if specified
   - **Security (ISO 27001)** — use Docker secrets for sensitive values, do not expose unnecessary ports to host
   - **Reliability (ISO 25010)** — set resource limits (`mem_limit`, `cpus`), add healthcheck
   - **Compatibility (ISO 25010)** — verify no port conflicts with existing services
10. Include a `**Timestamp:** <ISO 8601 UTC>` line at the top of the trace file
11. Log the timestamp inline for each file created and each docker-compose.yml modification
12. Write the trace to `docs/docker-services/<timestamp>-<service-name>.md`
13. Run `/verify-output` to check coherence of all created files and docker-compose.yml changes — if FAILED, fix critical issues before committing
14. Run `/git-commit` to commit all new files and docker-compose.yml changes on the feature branch and merge back to `develop`

## Output
- `docs/docker-services/<timestamp>-<service-name>.md` — service added, Dockerfile content, docker-compose.yml diff, files created, with timestamp
- New `<service-name>/Dockerfile`
- Any additional config files in `<service-name>/`
- Updated `docker-compose.yml`
