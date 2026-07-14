# Quality Reference — ISO Standards for Workflows

This document maps international ISO quality standards to the workflow system. Every workflow references this document to apply the relevant quality criteria.

## ISO/IEC 25010 — Software Product Quality Model

8 characteristics that define software quality. Each workflow applies the relevant subset.

| Characteristic | Sub-characteristics | Applied in |
|---|---|---|
| **Functional Suitability** | Completeness, Correctness, Appropriateness | `plan-feature`, `build-feature`, `verify-output` |
| **Performance Efficiency** | Time behavior, Resource utilization, Capacity | `add-docker-service`, `build-feature`, `verify-output` |
| **Compatibility** | Co-existence, Interoperability | `add-docker-service`, `verify-output` |
| **Usability** | Learnability, Operability, User error protection, UI aesthetics, Accessibility | `build-feature` (UI), `review-generated-code` |
| **Reliability** | Maturity, Availability, Fault tolerance, Recoverability | `debug-issue`, `fix-bug-with-context`, `add-docker-service`, `verify-output` |
| **Security** | Confidentiality, Integrity, Non-repudiation, Accountability, Authenticity | `plan-feature`, `review-generated-code`, `verify-output`, `add-docker-service` |
| **Maintainability** | Modularity, Reusability, Analysability, Modifiability, Testability | `refactor-code`, `build-feature`, `review-generated-code`, `verify-output` |
| **Portability** | Adaptability, Installability, Replaceability | `add-docker-service`, `verify-output` |

## ISO/IEC 12207 — Software Life Cycle Processes

| Process | Applied in |
|---|---|
| Requirements analysis | `plan-feature` |
| Architectural design | `plan-feature` |
| Coding (implementation) | `build-feature`, `add-docker-service` |
| Integration | `build-feature` |
| Verification | `verify-output` |
| Quality assurance | `review-generated-code`, `verify-output` |
| Maintenance (problem resolution) | `debug-issue`, `fix-bug-with-context` |
| Configuration management | `git-commit` |
| Change management | `update-workflows` |

## ISO/IEC 29119 — Software Testing

| Concept | Applied in |
|---|---|
| Test levels (unit, integration, system, acceptance) | `add-test` |
| Test design techniques (equivalence partitioning, boundary value, error guessing, state transition) | `add-test` |
| Test coverage criteria (statement, branch, path) | `add-test` |
| Regression testing | `add-test`, `fix-bug-with-context` |

## ISO/IEC 27001 — Information Security Management

| Control | Applied in |
|---|---|
| Risk assessment | `plan-feature` (security risks section) |
| Access control | `review-generated-code`, `verify-output` |
| Cryptography (password hashing, JWT) | `review-generated-code`, `verify-output` |
| Operations security (Docker hardening) | `add-docker-service` |
| Incident management | `debug-issue`, `fix-bug-with-context` |
| Secure development | `build-feature`, `verify-output` |

## ISO 9001 — Quality Management Principles

| Principle | Applied in |
|---|---|
| Customer focus | `plan-feature` (requirements from stakeholders) |
| Process approach | All workflows (structured process with steps) |
| Continuous improvement | `propose-workflow`, `update-workflows` |
| Risk-based thinking | `plan-feature` (risks section), `verify-output` (critical issues) |
| Evidence-based decision making | All workflows (traces in `/docs/`) |
| Change management | `update-workflows` |

## Quality Gate Criteria (used by `/verify-output`)

Every file produced by a workflow is checked against these criteria, derived from ISO/IEC 25010:

### CRITICAL (blocks commit)
- **Functional Correctness** — code references real functions, services, and imports (no hallucinations)
- **Security** — no hardcoded secrets, no SQL injection, no missing auth on protected routes
- **Reliability** — error handling present for operations that can fail (DB, network, file I/O)
- **Functional Completeness** — all files listed in the plan were created, no missing steps

### WARNING (does not block, but must be documented)
- **Maintainability — Analysability** — function names are descriptive, no magic numbers
- **Maintainability — Modularity** — single responsibility per file, no god classes
- **Maintainability — Testability** — code is structured to be testable (dependency injection, no static state)
- **Performance Efficiency** — no N+1 queries, no unnecessary loops, no blocking I/O in async code
- **Compatibility** — service names match `docker-compose.yml`, port mappings are correct
- **Portability** — no hardcoded paths, no environment-specific assumptions

### INFO (suggestions for improvement)
- **Maintainability — Reusability** — duplicated logic that could be extracted
- **Usability** — API response format consistency, error message clarity
- **Security — Accountability** — missing audit logging on sensitive operations
