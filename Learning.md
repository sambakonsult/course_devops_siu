Topics I Would Like to Learn in the Vibe Coding Session

1. Fundamentals of Vibe Coding

* What vibe coding really is
* When to use AI and when not to
* Different AI coding tools and their strengths

<details>
<summary>Answers — Fundamentals of Vibe Coding</summary>

#### What vibe coding really is

Vibe coding is a term popularized by Andrej Karpathy in early 2025. It refers to a style of programming where you describe what you want in natural language and let AI generate the code for you. Instead of writing syntax manually, you focus on the **intent** — the "vibe" of what the application should do — and the AI handles the implementation.

Key characteristics:

- You act as a **director** rather than a typist — you guide the AI, review its output, and iterate
- The feedback loop is conversational: you describe a feature, the AI generates code, you test it, and you refine the prompt if needed
- It lowers the barrier to entry for non-developers while speeding up experienced developers
- It is **not** "blind acceptance" — good vibe coding requires understanding what the AI produces, spotting mistakes, and knowing when to take manual control

The core idea: **you think, the AI types** — but you remain responsible for the result.

#### When to use AI and when not to

**Use AI when:**

- You need to scaffold a new project quickly (boilerplate, folder structure, config files)
- You want to generate repetitive or boilerplate code (CRUD endpoints, form validation, migrations)
- You are exploring an unfamiliar framework or language and need examples
- You need to refactor or modernize existing code
- You want a first draft of a feature that you will then review and refine
- You are stuck on an error and need help interpreting a stack trace

**Do NOT use AI when:**

- You do not understand the problem well enough to evaluate whether the AI's solution is correct — if you cannot judge the output, you risk shipping broken or insecure code
- The task involves critical security logic (authentication, authorization, encryption) where subtle mistakes are dangerous and hard to spot
- You are making architectural decisions that require deep domain knowledge — AI can suggest patterns, but the final call should be informed by your project's specific constraints
- The code is too tightly coupled to a proprietary or niche codebase the AI has never seen
- You are fixing a bug you do not understand — AI may patch the symptom without addressing the root cause

**Rule of thumb:** Use AI as a fast junior developer. Review everything as a senior would.

#### Different AI coding tools and their strengths

| Tool | Type | Strengths |
|---|---|---|
| **GitHub Copilot** | IDE inline completion | Fast, integrates directly in VS Code / JetBrains, great for line-by-line completion and small functions |
| **Cursor** | AI-first IDE | Full-file edits, multi-file context, chat with codebase, agent mode for autonomous edits across files |
| **Windsurf (Cascade)** | AI-first IDE | Agentic workflows, parallel tool calls, deep codebase search, project-wide understanding |
| **Claude (Anthropic)** | Chat / API | Excellent at reasoning, long context window (200K tokens), strong at architecture and complex refactoring |
| **ChatGPT (OpenAI)** | Chat / API | Broad knowledge, good for quick questions and explanations, Code Interpreter for data tasks |
| **Gemini (Google)** | Chat / API | Large context window (1M+ tokens), good for analyzing entire codebases in one shot |
| **Aider** | CLI tool | Terminal-based, works directly with Git, auto-commits changes, good for developers who prefer the command line |
| **v0 (Vercel)** | UI generator | Generates React/Tailwind UI components from text descriptions, great for rapid prototyping of frontends |

**Choosing the right tool:**

- **Quick completions** → Copilot
- **Full-project AI development** → Cursor or Windsurf
- **Deep reasoning / architecture** → Claude
- **CLI / Git-centric workflow** → Aider
- **UI prototyping** → v0

The best approach is often combining tools: use an AI IDE (Cursor/Windsurf) for day-to-day coding, and a chat model (Claude/ChatGPT) for architectural discussions and debugging complex issues.

</details>

2. Writing Effective Prompts

* How to write prompts that generate high-quality code
* Providing context, requirements, and constraints
* Breaking large projects into smaller prompts
* Prompt refinement techniques

<details>
<summary>Answers — Writing Effective Prompts (Windsurf Method)</summary>

#### The Windsurf Prompting Method

Windsurf (Cascade) works best when you treat it as a **pair programmer with full codebase access**. Unlike chat-only tools, Cascade can search, read, and edit files directly — so your prompts should leverage that. Here is a proven 4-step method:

#### Step 1 — Context First, Ask Second

Before asking Cascade to write code, give it the context it needs. Cascade can search the codebase automatically, but you should point it in the right direction:

```
I'm working on a Symfony API project. Look at the docker-compose.yml and the backend-symfony-api/Dockerfile.
I need to add a health check endpoint at /api/health that returns a JSON response.
```

**Why this works:** Cascade uses `code_search` and `read_file` to understand your existing structure before generating code, so the output fits your conventions instead of being generic.

#### Step 2 — Be Explicit About Constraints

Vague prompts produce vague code. Always specify:

- **Language/framework version** (e.g., "PHP 8.2 with Symfony 6")
- **File location** (e.g., "create the file in `backend-symfony-api/src/Controller/`")
- **Style** (e.g., "follow the existing naming conventions in the project")
- **What NOT to do** (e.g., "do not install new dependencies, use only what's already in the project")

```
Create a HealthController in backend-symfony-api/src/Controller/.
Use the same structure as the existing index.php file.
Return JSON with status 200. Do not add any new composer dependencies.
```

#### Step 3 — Break Large Tasks Into Sequential Prompts

Never ask Cascade to build an entire feature in one prompt. Break it down and wait for each step to complete before moving to the next:

1. **Prompt 1:** "Create the HealthController class with a single `/health` route returning `{"status": "ok"}`"
2. **Prompt 2:** "Now add a database connectivity check to the health endpoint — test the PostgreSQL connection and include `db: "connected"` or `db: "error"` in the JSON response"
3. **Prompt 3:** "Add unit tests for the HealthController in `backend-symfony-api/tests/`"

**Why this works:** Each prompt builds on the previous result. Cascade can read what it just created and iterate. If something goes wrong, you catch it early instead of debugging a massive generated block.

#### Step 4 — Refine, Don't Restart

When the output is not quite right, **do not start over**. Reference the specific issue and ask for a targeted fix:

```
The health endpoint works but the JSON keys are uppercase (STATUS, DB).
Make them lowercase (status, db) to match REST conventions.
```

**Bad refinement:** "It doesn't work, try again" — this makes Cascade regenerate everything from scratch and may introduce new issues.

**Good refinement:** Be specific about what is wrong and what the expected result should be. Cascade will make a surgical edit instead of a full rewrite.

#### Quick Reference — Prompt Template for Windsurf

```
[CONTEXT] I'm working on <project>. Look at <file(s)> for reference.
[TASK] Create/modify <file> to <do what>.
[CONSTRAINTS] Use <tech stack>. Follow <convention>. Do not <thing>.
[OUTPUT] Write the code directly to <file path>.
```

Example:

```
I'm working on the SIU DevOps project. Look at docker-compose.yml and nginx/nginx.conf.
Add a new location block in nginx.conf for /health that proxies to backend-symfony-api:80/health.
Follow the same proxy_set_header pattern as the existing location blocks.
Write the change directly to nginx/nginx.conf.
```

#### Key Takeaways

- **Let Cascade explore your codebase** — mention files to look at instead of pasting code manually
- **Constraints are as important as the task** — tell Cascade what NOT to do
- **Sequential prompts > one big prompt** — build incrementally, verify each step
- **Refine surgically** — point to the exact problem, never say "try again"
- **Use file paths in prompts** — Cascade can edit files directly, so tell it where to write

#### Beyond Prompts: The Workflow Approach

Writing good prompts manually works, but it has a flaw: **you repeat the same context and constraints every time**. The workflow approach solves this.

**Principle:** Identify the recurring actions in your project, then codify each one into a Windsurf workflow file (`.windsurf/workflows/`). A workflow captures the context, constraints, and step-by-step instructions so you only write them once.

**When to use workflows vs ad hoc prompts:**

| Situation | Approach |
|---|---|
| Recurring action (create endpoint, add test, deploy, add Docker service) | **Workflow** |
| Unique or complex task (architecture decision, novel bug) | **Ad hoc prompt** |
| Exploration / brainstorming | **Free conversation** |

**How to build workflows for your project:**

1. **Audit** — list actions you have done 3+ times (create API endpoint, add Docker service, write test, fix lint, etc.)
2. **One workflow per action** — write a `.md` file in `.windsurf/workflows/` with the steps, constraints, and conventions specific to your project
3. **Review monthly** — update workflows when the project structure evolves
4. **Keep ad hoc prompts** for anything that does not fit a workflow

**Example workflow file** (`.windsurf/workflows/add-docker-service.md`):

```yaml
---
description: Add a new service to the Docker Compose stack
---
1. Read the existing docker-compose.yml to understand the current service structure
2. Read the target service's Dockerfile to understand its requirements
3. Add the new service to docker-compose.yml following the existing pattern:
   - Use `build: ./service-name` for local builds
   - Add `container_name: siu-service-name`
   - Set `restart: unless-stopped`
   - Map ports following the existing convention
   - Add the service to the `siu-network` network
   - Add `depends_on` if the service needs other services
4. If the service needs a volume, add it to the `volumes` section
5. Verify the service name matches the directory name
```

With this workflow, adding a new service becomes a one-liner: `/add-docker-service` — Cascade reads the workflow and executes it with full context, no need to re-explain the conventions each time.

**Critiques of the workflow approach:**

- **Rigidity risk** — workflows are designed for a pattern; if a task deviates, the workflow may produce incorrect results with confidence. Know when to bypass and write an ad hoc prompt.
- **Maintenance cost** — when the project evolves, workflows must be updated. An outdated workflow is worse than a hand-written prompt because it gives false assurance.
- **Initial investment** — writing and testing workflows takes time. Worth it for long-term projects, overkill for throwaway prototypes.
- **Illusion of understanding** — if workflows do everything well, you may stop reading the generated code. Always review what Cascade produces, even from a workflow.

</details>

3. Planning Before Coding

* Designing the application architecture
* Creating a project roadmap
* Defining features before asking AI to code
* Deciding on folders, files, and project structure

<details>
<summary>Answers — Planning Before Coding</summary>

#### Designing the application architecture

Before asking AI to write any code, you need a clear picture of the system. Architecture is not about choosing the fanciest pattern — it is about defining **what talks to what** and **where data flows**.

For this SIU project, the architecture is:

```
User → Nginx (port 80) → Frontend Nuxt (port 3000)     → user-facing pages
                        → Backoffice Nuxt (port 3001)  → admin pages
                        → Backend Symfony API (port 80)→ REST endpoints
                              ↓
                        PostgreSQL (port 5432)         → database
                        S3Mock (port 9090)             → file storage
```

**Key decisions made:**
- Nginx acts as a **reverse proxy** — single entry point, routes by URL path
- Backend is a **stateless API** — can be scaled horizontally
- Database and storage are **separate services** — can be swapped or scaled independently
- All services share a **Docker bridge network** — internal communication without exposing every port

#### Creating a project roadmap

A roadmap is an ordered list of milestones. Each milestone should be small enough to complete in one session. For this project:

1. **Milestone 1** — Docker infrastructure (Dockerfiles + docker-compose.yml) ✅
2. **Milestone 2** — Database schema and migrations
3. **Milestone 3** — Backend API endpoints (CRUD)
4. **Milestone 4** — Frontend pages consuming the API
5. **Milestone 5** — Backoffice admin panel
6. **Milestone 6** — File storage integration (S3)
7. **Milestone 7** — Nginx routing and production config
8. **Milestone 8** — Testing and deployment

**Rule:** Never start milestone N+1 until milestone N is tested and committed.

#### Defining features before asking AI to code

AI generates better code when the feature is **unambiguous**. Before prompting, write down:
- **What** the feature does (inputs, outputs, behavior)
- **Where** it lives (which file, which service)
- **How** it connects to existing code (dependencies, API contracts)
- **What it does NOT do** (scope boundaries)

Example for a health check endpoint:
- **What:** Returns JSON `{"status": "ok", "db": "connected"}` at `/api/health`
- **Where:** `backend-symfony-api/src/Controller/HealthController.php`
- **How:** Uses the existing PDO connection to test PostgreSQL
- **Does NOT:** Check S3, return detailed system info, require authentication

#### Deciding on folders, files, and project structure

The project uses a **service-per-directory** structure:

```
dev-ops-siu/
├── docker-compose.yml      # orchestrates all services
├── db-postgres/            # database service
│   ├── Dockerfile
│   └── secret_password
├── file-storage-s3/        # S3 mock service
│   └── Dockerfile
├── backend-symfony-api/    # PHP API
│   ├── Dockerfile
│   └── index.php
├── frontend-nuxt/          # user-facing Nuxt app
│   ├── Dockerfile
│   └── index.html
├── backoffice-nuxt/        # admin Nuxt app
│   ├── Dockerfile
│   └── index.html
└── nginx/                  # reverse proxy
    ├── Dockerfile
    └── nginx.conf
```

**Convention:** each directory = one Docker service. The directory name matches the service name in `docker-compose.yml`. This makes it trivial to find the Dockerfile and source for any service.

#### Workflow: /plan-feature

This section is backed by the workflow file `.windsurf/workflows/plan-feature.md`.

Usage: type `/plan-feature` in Cascade, describe your feature, and Cascade will:
1. Read the existing project structure
2. Produce a plan document with affected services, new files, modified files, dependencies, and step order
3. Write the plan to `plan-<feature-name>.md`
4. Ask you to review before implementation

This ensures every feature starts with a plan — no coding before knowing what you are building.

</details>

4. Building an Application Step by Step

* Developing one feature at a time
* Avoiding AI-generated spaghetti code
* Keeping the codebase organized

<details>
<summary>Answers — Building an Application Step by Step</summary>

#### Developing one feature at a time

The biggest mistake with AI is asking it to build everything at once. You get a massive block of code that is hard to review, hard to test, and hard to debug.

**The rule:** one feature = one prompt = one review cycle.

For this project, instead of "build the entire backend API", the progression should be:

1. **Prompt 1:** "Create the database schema for a users table"
2. **Prompt 2:** "Create a POST /api/users endpoint to create a user"
3. **Prompt 3:** "Create a GET /api/users endpoint to list users"
4. **Prompt 4:** "Create a GET /api/users/{id} endpoint to get a single user"
5. **Prompt 5:** "Add input validation to the POST endpoint"

Each prompt produces a small, reviewable change. If something breaks, you know exactly which step caused it.

#### Avoiding AI-generated spaghetti code

AI tends to produce spaghetti code when:

- **The prompt is too broad** — "build a user management system" produces a single 500-line file with everything mixed together
- **No file structure is specified** — AI dumps everything into one file because it does not know your project conventions
- **No separation of concerns is enforced** — AI mixes routing, business logic, and data access in the same function

**Prevention:**
- Always specify the file path in your prompt (e.g., "create `src/Controller/UserController.php`")
- Enforce separation: "put the database query in `src/Repository/UserRepository.php`, not in the controller"
- Use the `/build-feature` workflow which enforces one file per step with explanation

#### Keeping the codebase organized

Organization is enforced through **conventions**, not willpower. If the convention is clear, AI follows it.

**Conventions for this project:**
- Each Docker service has its own directory (already established)
- Backend follows Symfony structure: `src/Controller/`, `src/Repository/`, `src/Entity/`
- Frontend follows Nuxt structure: `pages/`, `components/`, `composables/`
- Configuration lives in the service directory (e.g., `nginx/nginx.conf`)
- All service names in `docker-compose.yml` match their directory names

**How to keep it organized with AI:**
- Always reference existing files as examples: "follow the same pattern as `HealthController.php`"
- Use the `/review-generated-code` workflow after each feature to verify organization
- Never let AI create files outside the expected directory structure

#### Workflow: /build-feature

This section is backed by `.windsurf/workflows/build-feature.md`.

Usage: type `/build-feature` in Cascade, describe the feature. Cascade will:
1. Read the existing codebase to understand conventions
2. Implement one file per step with explanation
3. Wait for your confirmation before each next step
4. Run linters and suggest tests after all files are done

This prevents the "generate 500 lines in one shot" problem by enforcing incremental development.

</details>

5. Reading AI-Generated Code

* Understanding code instead of blindly accepting it
* Identifying what each file does
* Recognizing dependencies between modules

<details>
<summary>Answers — Reading AI-Generated Code</summary>

#### Understanding code instead of blindly accepting it

When Cascade generates code, you should be able to answer three questions before accepting:

1. **What does this code do?** — Can you explain it in one sentence?
2. **Why does it do it this way?** — Is there an obvious alternative that would be simpler?
3. **What could go wrong?** — What are the edge cases, error paths, and security implications?

If you cannot answer any of these, **do not accept the code**. Ask Cascade to explain it, or simplify the prompt and regenerate.

**Practical test:** read the code line by line. If you hit a line you do not understand, ask Cascade "explain line X in file Y" — do not move on.

#### Identifying what each file does

Every file should have a **single responsibility**. When reviewing AI-generated code, check:

- **Can you describe the file's purpose in one sentence?** If not, the file is doing too much.
- **Does the file name match its content?** A file called `utils.php` that contains database queries, API responses, and HTML rendering is a red flag.
- **Are there unused functions?** AI often generates "helper" functions that are never called. Remove them.

For this project, each file has a clear role:
- `Dockerfile` — defines how to build the Docker image for one service
- `docker-compose.yml` — orchestrates all services and their relationships
- `nginx.conf` — defines routing rules for the reverse proxy
- `index.php` — entry point for the Symfony API
- `index.html` — placeholder for the Nuxt applications

#### Recognizing dependencies between modules

When AI creates a new file, it often imports or references other modules. You need to trace these dependencies to understand the full picture:

- **What does this file import?** — Are all imports from existing, valid modules?
- **Who imports this file?** — Will adding this file create circular dependencies?
- **What services does this file depend on at runtime?** — Does it need the database, S3, or another service to be running?

**Red flags:**
- AI imports a package that is not installed (hallucinated dependency)
- AI references a service name that does not match `docker-compose.yml`
- AI creates a circular import (file A imports file B which imports file A)

**How to verify:** use the `/review-generated-code` workflow — it produces a dependency map and flags suspicious imports automatically.

#### Workflow: /review-generated-code

This section is backed by `.windsurf/workflows/review-generated-code.md`.

Usage: type `/review-generated-code` after Cascade generates code. It will:
1. List all created/modified files
2. Summarize each file in one sentence
3. Map dependencies between new and existing files
4. Flag unused imports, missing error handling, hardcoded values, and security concerns
5. Ask if you want to fix flagged issues before proceeding

This ensures you never blindly accept AI output — every generated file is reviewed and documented.

</details>

6. Debugging AI-Generated Code

* Reading error messages effectively
* Finding the root cause of an error
* Debugging systematically instead of guessing
* Using browser developer tools
* Backend debugging
* Logging techniques
* Common mistakes made by AI

<details>
<summary>Answers — Debugging AI-Generated Code</summary>

#### Reading error messages effectively

An error message is not noise — it is a map. Most error messages contain three pieces of information:

1. **What went wrong** — the error type (e.g., `PDOException`, `TypeError`, `ConnectionRefusedError`)
2. **Where it went wrong** — file name and line number
3. **Why it went wrong** — a description of the specific failure

**How to read an error with AI:**
- Paste the **full** error message, not a paraphrase. AI needs the exact error type and stack trace.
- Include the file and line number. Cascade can read the file and understand the context.
- Do not paste screenshots of errors — paste the text. Cascade cannot read images (unless explicitly using the read_file tool on an image path).

**Example for this project:**
```
PDO exception: SQLSTATE[08006] [7] could not connect to server:
Connection refused Is the server running on host "db-postgres" (172.18.0.2)
and accepting TCP/IP connections on port 5432?
```
This tells you: the backend cannot reach PostgreSQL. The fix is likely in `docker-compose.yml` (missing `depends_on`) or in the connection string (wrong host/port).

#### Finding the root cause of an error

**Anti-pattern:** "The page shows an error, let me ask AI to fix it."
**Correct approach:** trace the error from symptom to cause.

1. **Symptom:** what the user sees (error page, blank screen, wrong data)
2. **Surface:** where the error manifests (which endpoint, which page, which file)
3. **Direct cause:** the line of code that throws or produces the wrong result
4. **Root cause:** the underlying reason (wrong config, missing data, race condition, wrong assumption)

Example:
- **Symptom:** `/api/users` returns 500
- **Surface:** `UserController.php` line 42
- **Direct cause:** `PDOException` — query fails
- **Root cause:** the `users` table does not exist because the migration was never run

Fixing the direct cause (wrapping the query in a try-catch) hides the problem. Fixing the root cause (running the migration) solves it.

#### Debugging systematically instead of guessing

**The wrong way:** "Maybe it's the port? Let me change it. Maybe it's the password? Let me change that too."
**The right way:** change ONE thing, test, observe, conclude.

1. **Reproduce** — confirm you can trigger the error consistently
2. **Isolate** — narrow down the smallest piece of code that triggers the error
3. **Hypothesize** — state what you think the cause is, out loud or in writing
4. **Test** — change exactly one thing that would prove or disprove the hypothesis
5. **Observe** — did the error change, disappear, or stay the same?
6. **Conclude** — if fixed, commit. If not, form a new hypothesis with the new data.

#### Using browser developer tools

For frontend issues (Nuxt apps in this project):

- **Network tab** — check if API calls reach the backend and what status codes come back. If `/api/users` returns 404, the Nginx routing is wrong.
- **Console tab** — JavaScript errors, missing imports, CORS issues
- **Elements tab** — inspect rendered HTML to see if components mounted correctly
- **Application tab** — check cookies, local storage, and session storage

**With AI:** paste the network request URL, status code, and response body. Cascade can determine if the issue is frontend, Nginx, or backend.

#### Backend debugging

For the Symfony API:

- **Check container logs:** `docker compose logs backend-symfony-api` — shows PHP errors and Apache access logs
- **Check if the service is running:** `docker compose ps` — is the container up?
- **Check connectivity:** `docker compose exec backend-symfony-api ping db-postgres` — can the backend reach the database?
- **Check PHP errors:** look for `PHP Fatal error`, `Uncaught Exception`, or `Warning` in the logs

**With AI:** paste the output of `docker compose logs <service-name>` and Cascade can identify the issue.

#### Logging techniques

Add strategic logging to narrow down issues:

```php
error_log("Attempting DB connection to: " . $host . ":" . $port);
error_log("Query: " . $sql);
error_log("Params: " . json_encode($params));
```

- Log **before** risky operations (DB queries, API calls, file operations)
- Log **what you are about to do**, not just what happened
- Remove debug logs once the issue is fixed — do not leave them in production code

**With AI:** ask Cascade to "add logging to the UserRepository to trace the query execution" — it will add targeted logs without cluttering the codebase.

#### Common mistakes made by AI

| Mistake | Example | How to catch it |
|---|---|---|
| **Hallucinated function** | Calls `PDO::fetchArray()` which does not exist (it is `fetchAll()` or `fetch()`) | Check the official documentation for every function call |
| **Wrong import path** | `use Symfony\Component\HttpFoundation\Request;` when the project does not have Symfony installed | Check `composer.json` for installed packages |
| **Wrong env var name** | Uses `POSTGRES_HOST` instead of the actual variable defined in `docker-compose.yml` | Cross-reference with `docker-compose.yml` environment section |
| **Missing await/async** | Calls an async function without awaiting the result | Review the control flow for promises/async |
| **Type mismatch** | Passes a string to a function expecting an int | Run a type checker or linter |
| **Assumed file exists** | References `config/database.php` that was never created | Check if the file exists before referencing it |

#### Workflow: /debug-issue

This section is backed by `.windsurf/workflows/debug-issue.md`.

Usage: type `/debug-issue` in Cascade, paste the error message. Cascade will:
1. Parse the error and identify the type
2. Read the file(s) involved
3. Form a hypothesis about the root cause (stated explicitly)
4. Propose a minimal fix
5. Suggest verification steps
6. If the fix does not work, ask for new error output instead of guessing again

This enforces systematic debugging — no random changes, no guessing.

</details>

7. Working with AI During Errors

* How to ask AI to fix bugs correctly
* Sharing the right context
* Providing stack traces effectively
* Preventing AI from creating new problems while fixing old ones

<details>
<summary>Answers — Working with AI During Errors</summary>

#### How to ask AI to fix bugs correctly

**Bad prompt:** "It doesn't work, fix it."
**Good prompt:** "The /api/users endpoint returns a 500 error. Here is the error message: [paste error]. The error is in UserController.php line 42. I expected a JSON list of users but got an internal server error."

The difference: the good prompt gives Cascade **what happened**, **where it happened**, and **what was expected**. This allows Cascade to form a hypothesis instead of guessing.

**Template for bug-fix prompts:**
```
[ERROR] <full error message or stack trace>
[FILE] <file name and line number>
[EXPECTED] <what should happen>
[ACTUAL] <what actually happens>
[REPRODUCE] <steps to trigger the error>
```

#### Sharing the right context

When asking Cascade to fix a bug, provide:

- **The error output** — full text, not paraphrased
- **The file(s) involved** — Cascade can read them, but tell it which ones to look at
- **The relevant config** — if the bug involves Docker, paste the relevant service from `docker-compose.yml`
- **What changed recently** — "I just added the S3 service and now the backend cannot connect to the database"

**What NOT to share:**
- The entire codebase — Cascade can search it, just point to the relevant files
- Unrelated logs — filter to the timeframe of the error
- Your guesses about the cause — let Cascade form its own hypothesis first, then compare

#### Providing stack traces effectively

A stack trace is a timeline of function calls leading to the error. When sharing with AI:

- **Paste the full trace** — do not truncate. The root cause is often at the bottom, not the top.
- **Highlight the project files** — AI should focus on your code, not framework internals.
- **Include the error type** — `PDOException`, `TypeError`, `RuntimeException` — each has different causes.

**Example:**
```
TypeError: Argument 1 of App\Controller\UserController::index()
must be of type PDO, null given
  at /var/www/html/src/Controller/UserController.php:42
  at /var/www/html/index.php:15
```
This tells Cascade: the `PDO` dependency is not being injected. The fix is likely in the DI configuration, not in `UserController.php` itself.

#### Preventing AI from creating new problems while fixing old ones

This is the most important discipline. AI can fix bug A while introducing bug B if you are not careful.

**Rules:**
1. **One fix at a time** — do not ask Cascade to fix multiple bugs in one prompt. Fix one, test, then fix the next.
2. **Minimal changes** — the fix should touch the fewest lines possible. If Cascade rewrites an entire file to fix a one-line bug, reject it and ask for a targeted fix.
3. **No refactoring during fixes** — do not let Cascade rename variables, restructure functions, or "improve" code while fixing a bug. Refactoring and bug fixing are separate activities.
4. **Test after each fix** — verify the fix works AND verify nothing else broke. Run existing tests if available.
5. **Commit before fixing** — if you have a working state, commit it. If the fix makes things worse, you can revert instantly.

**With the workflow:** use `/fix-bug-with-context` — it enforces these rules by design. Cascade will state the root cause, describe the fix, list side effects, and apply a minimal change.

#### Workflow: /fix-bug-with-context

This section is backed by `.windsurf/workflows/fix-bug-with-context.md`.

Usage: type `/fix-bug-with-context` in Cascade, paste the error and context. Cascade will:
1. Read the file(s) involved
2. State the root cause in one sentence
3. Describe the fix and list potential side effects
4. Apply the minimal fix — no refactoring, no new dependencies
5. List exactly what changed (file, line, before/after)
6. Suggest a verification test

This prevents the "fix one bug, create two more" cycle.

</details>

8. Version Control

* Using Git confidently
* Git Flow methodology
* Making meaningful commits
* Rolling back broken code
* Creating branches with Git Flow
* Recovering from mistakes
* Script-based branch management for workflows

<details>
<summary>Answers — Version Control</summary>

#### Using Git confidently

Git is your safety net when working with AI. AI can generate broken code, and without Git, you have no way to undo. The key operations you need to master:

- **`git status`** — what files changed? Always run this before and after AI generates code.
- **`git diff`** — what exactly changed? Review every line Cascade modified before committing.
- **`git add` + `git commit`** — save a working state. Commit frequently — every feature, every fix.
- **`git log --oneline`** — see the history of your project. Each commit should tell a story.
- **`git checkout .`** — discard all uncommitted changes. Use this when AI made a mess and you want to start over.

**Golden rule with AI:** commit before every AI prompt. If the output is bad, `git checkout .` and you are back to a clean state in seconds.

#### Git Flow methodology

Git Flow is a branching model that brings structure to AI-assisted development. Instead of committing directly to `main`, every change flows through a typed branch, gets reviewed, and is merged back. This prevents broken AI code from reaching production and gives you a clear audit trail.

**Branch structure:**

```
main          ────●────────────────●────────────────●────────
                    \              / \              /
develop       ────●──●────●───●───●───●────●───●──●────────
                        \      /       \      /
feature/auth  ───────────●──●──●         │
feature/api              ─────────●──●──●──●
                                   \
hotfix/db-port            ─────────●──●──── (from main, merged to main + develop)
```

**Branch types and their purpose:**

| Branch | From | Merge to | Purpose | Workflow |
|---|---|---|---|---|
| `develop` | `main` | — | Integration branch — all features land here first | Base for feature/bugfix branches |
| `feature/<name>` | `develop` | `develop` | New functionality | `/plan-feature`, `/build-feature`, `/add-docker-service`, `/add-test` |
| `bugfix/<name>` | `develop` | `develop` | Non-urgent bug fix | `/debug-issue`, `/fix-bug-with-context` |
| `hotfix/<name>` | `main` | `main` + `develop` | Urgent production fix | `/fix-bug-with-context` (urgent) |
| `refactor/<name>` | `develop` | `develop` | Code restructuring (no behavior change) | `/refactor-code` |
| `release/<version>` | `develop` | `main` + `develop` | Release preparation | Manual (not a workflow) |

**Rules enforced by workflows:**
1. **No workflow starts if the working tree is dirty** — uncommitted changes must be committed or stashed first
2. **No feature starts if another feature is in progress** — the previous feature must be committed and merged to `develop` before starting a new one
3. **Every workflow creates its own branch** — no direct commits to `develop` or `main`
4. **Every workflow merges back after completion** — the branch is merged to the correct target and deleted
5. **Hotfixes branch from `main`** and merge back to both `main` and `develop`

#### Making meaningful commits

Bad commit messages: "fix", "update", "changes", "wip".
Good commit messages: `feat(backend): add POST /api/users endpoint`, `fix(docker): correct PostgreSQL port mapping`, `refactor(nginx): extract proxy headers into shared snippet`.

**Conventional commits format:**
```
<type>(<scope>): <description>

types: feat, fix, refactor, docs, test, chore, ci, perf
scope: the service or module (backend, frontend, nginx, docker, db)
description: imperative mood, lowercase, no period, max 72 chars
```

**With AI:** use the `/git-commit` workflow. Cascade reads `git diff`, categorizes the changes, and generates a conventional commit message automatically. You review and approve.

#### Rolling back broken code

When AI generates code that breaks everything:

1. **`git log --oneline -5`** — find the last working commit
2. **`git checkout <commit-hash> .`** — restore files to that commit (keeps history intact)
3. **`git checkout .`** — discard all current uncommitted changes

If you already committed the broken code:
- **`git revert <commit-hash>`** — creates a new commit that undoes the changes (safe for shared branches)
- **`git reset --hard <commit-hash>`** — moves the branch pointer back (use only on local branches)

**Rule:** never use `git push --force` on shared branches. Always use `git revert` instead.

#### Creating branches with Git Flow

Every workflow that modifies code must operate on a Git Flow branch. The branch type is determined by the workflow's purpose:

```bash
# Feature: new functionality
git checkout develop
git checkout -b feature/user-auth

# Bugfix: non-urgent fix
git checkout develop
git checkout -b bugfix/db-connection-timeout

# Hotfix: urgent production fix
git checkout main
git checkout -b hotfix/api-500-error

# Refactor: code restructuring
git checkout develop
git checkout -b refactor/user-controller-cleanup
```

**After the work is done and committed:**
```bash
# Feature/bugfix/refactor → merge to develop
git checkout develop
git merge --no-ff feature/user-auth
git branch -d feature/user-auth

# Hotfix → merge to both main and develop
git checkout main
git merge --no-ff hotfix/api-500-error
git checkout develop
git merge --no-ff hotfix/api-500-error
git branch -d hotfix/api-500-error
```

**`--no-ff` (no fast-forward)** preserves the branch history, making it clear which commits belong to which feature/fix.

#### Recovering from mistakes

Common mistakes and how to recover:

| Mistake | Recovery |
|---|---|
| Committed to wrong branch | `git reset --soft HEAD~1` (undo commit, keep changes), then `git stash`, `git checkout <correct-branch>`, `git stash pop` |
| Accidentally deleted a file | `git checkout HEAD -- <file-path>` |
| Hard reset too far back | `git reflog` to find the commit hash, then `git reset --hard <hash>` |
| Merged wrong branch | `git reset --hard ORIG_HEAD` (undoes the merge) |
| AI overwrote a file you needed | `git diff HEAD -- <file>` to see what changed, `git checkout HEAD -- <file>` to restore |
| Merged feature to develop before it was ready | `git reset --hard ORIG_HEAD` on develop, continue work on the feature branch |

**The ultimate safety net:** `git reflog` tracks every operation. Even after a hard reset, you can recover any state as long as the commit was created within the last ~90 days.

#### Script-based branch management for workflows

To keep workflows focused on their action (building, testing, debugging) rather than Git mechanics, branch management is handled by two bash scripts:

**`scripts/git-flow-check.sh`** — pre-flight check called at the start of every workflow:
- Verifies the working tree is clean (no uncommitted changes)
- Verifies no other feature/bugfix/hotfix branch is in progress (unmerged)
- Verifies the current branch is `develop` or `main` (not a feature branch)
- Returns exit code 0 if safe to proceed, exit code 1 with an error message if not

**`scripts/git-flow-branch.sh`** — branch creation called after the pre-flight check passes:
- Takes a workflow type (`feature`, `bugfix`, `hotfix`, `refactor`, `test`, `docs`) and a branch name
- Creates the branch from the correct base (`develop` for most, `main` for hotfixes)
- Switches to the new branch
- Returns the branch name for the workflow to use

**How workflows use them:**
```
1. Run: bash scripts/git-flow-check.sh
   → If exit code 1: STOP, report the blocking issue
   → If exit code 0: continue
2. Run: bash scripts/git-flow-branch.sh <type> <name>
   → Creates and switches to the correct branch
3. Execute the workflow's core action
4. Run: /git-commit
   → Commits the changes on the feature branch
5. Merge the branch back to develop (or main for hotfixes)
6. Delete the feature branch
```

This separation ensures that Git Flow rules are enforced consistently across all workflows without duplicating Git logic in each workflow file. If the rules change, you update the scripts — not the workflows.

#### Workflow: /git-commit

This section is backed by `.windsurf/workflows/git-commit.md`.

Usage: type `/git-commit` in Cascade. It will:
1. Run `git status` and `git diff` to review changes
2. Categorize the changes (feat, fix, refactor, docs, test, chore)
3. Generate a conventional commit message with scope and description
4. If changes span multiple topics, suggest splitting into multiple commits
5. Stage and commit with the generated message

This ensures every commit is meaningful and traceable — no more "wip" commits.

</details>

9. Testing

* Testing each feature before moving on
* Unit testing basics
* Integration testing
* Manual testing strategies

<details>
<summary>Answers — Testing</summary>

#### Testing each feature before moving on

The rule is simple: **never move to the next feature until the current one is tested**. AI-generated code often looks correct but has subtle bugs. Testing is how you catch them.

**Testing checklist for each feature:**
1. Does the happy path work? (e.g., POST /api/users with valid data creates a user)
2. Does it handle errors gracefully? (e.g., POST /api/users with invalid data returns 400, not 500)
3. Does it handle edge cases? (e.g., empty strings, very long strings, special characters, null values)
4. Does it work with the other services? (e.g., can the backend actually reach PostgreSQL in Docker?)

**With AI:** after Cascade builds a feature, immediately ask it to write tests. Use the `/add-test` workflow so tests follow a consistent structure.

#### Unit testing basics

Unit tests verify a single function or class in isolation. They are fast, focused, and catch logic errors.

**For the Symfony backend (PHPUnit):**
```php
public function testCreateUserReturnsValidJson(): void
{
    $controller = new UserController();
    $response = $controller->create(/* mock request */);

    $this->assertEquals(201, $response->getStatusCode());
    $this->assertJson($response->getContent());
    $this->assertArrayHasKey('id', json_decode($response->getContent(), true));
}
```

**Key principles:**
- **One assertion per test** (or a small group of related assertions)
- **Mock external dependencies** — do not hit the real database in unit tests
- **Name tests descriptively** — `testCreateUserReturns201OnValidData` not `test1`
- **Arrange-Act-Assert** — set up the data, call the function, verify the result

#### Integration testing

Integration tests verify that multiple components work together. They are slower but catch wiring issues that unit tests miss.

**For this project, integration tests should verify:**
- The backend can connect to PostgreSQL and execute queries
- The Nginx reverse proxy correctly routes requests to the backend
- The backend can upload and retrieve files from S3Mock
- The frontend can call the backend API through Nginx

**With Docker:**
```bash
# Start the full stack
docker compose up -d

# Run integration tests against the running services
docker compose exec backend-symfony-api php bin/phpunit --testsuite=integration
```

#### Manual testing strategies

Not everything needs automated tests. For early-stage projects, manual testing is valid and fast.

**Manual testing checklist for this project:**
1. `docker compose up -d` — all services start without errors
2. `curl http://localhost/api/health` — backend responds through Nginx
3. `curl http://localhost/api/users` — API returns data
4. Open `http://localhost` in a browser — frontend loads
5. Open `http://localhost/backoffice/` in a browser — backoffice loads
6. `docker compose logs <service>` — no errors in any service logs
7. `docker compose down` — all services stop cleanly

**With AI:** ask Cascade to generate a manual testing checklist for each feature. It will produce step-by-step instructions tailored to your project.

#### Workflow: /add-test

This section is backed by `.windsurf/workflows/add-test.md`.

Usage: type `/add-test` in Cascade, specify the feature and test type (unit, integration, manual). Cascade will:
1. Read the code to test
2. Write test cases covering happy path, edge cases, and error cases
3. Place tests in the correct directory following project conventions
4. Use the existing testing framework (no new dependencies)
5. Run the tests and report results

This ensures every feature is tested before moving on — no untested code in the codebase.

</details>

10. Code Quality

* Writing maintainable code
* Keeping files modular
* Naming conventions
* Code organization
* Refactoring AI-generated code

<details>
<summary>Answers — Code Quality</summary>

#### Writing maintainable code

AI-generated code is often **correct but unmaintainable**. It works, but no human can easily modify it later. Maintainable code has these qualities:

- **Readable** — a developer who has never seen the code can understand it in under 5 minutes
- **Modifiable** — changing one feature does not require touching 10 files
- **Testable** — each function can be tested in isolation
- **Consistent** — follows the same patterns as the rest of the codebase

**How to enforce with AI:**
- Always ask Cascade to follow existing conventions: "use the same pattern as `HealthController.php`"
- Reject code that mixes concerns (e.g., a controller that contains SQL queries)
- Ask for explanations: "why did you use a static method here instead of an instance method?"

#### Keeping files modular

**Rules for modularity:**
- **One file = one responsibility** — a controller handles HTTP requests, a repository handles database queries, never both in the same file
- **Small files** — if a file exceeds 200 lines, it probably does too much. Split it.
- **Small functions** — if a function exceeds 40 lines, extract sub-functions. AI tends to write long functions because it generates everything in one pass.
- **Clear interfaces** — each module should have a clear input and output. If you cannot describe what a module takes in and returns, it is not modular enough.

**For this project:**
- `backend-symfony-api/src/Controller/` — HTTP handlers only (receive request, return response)
- `backend-symfony-api/src/Repository/` — database queries only
- `backend-symfony-api/src/Entity/` — data models only
- `frontend-nuxt/components/` — reusable UI components
- `frontend-nuxt/composables/` — reusable logic functions

#### Naming conventions

Consistent naming is the easiest way to improve code quality. AI follows naming conventions well when they are stated explicitly.

**For this project:**

| Context | Convention | Example |
|---|---|---|
| PHP classes | PascalCase | `UserController`, `UserRepository` |
| PHP methods | camelCase | `findById`, `createUser` |
| PHP variables | camelCase | `$userId`, `$responseData` |
| JavaScript/Nuxt | camelCase for variables, PascalCase for components | `userList`, `UserCard.vue` |
| Docker services | kebab-case | `db-postgres`, `backend-symfony-api` |
| Docker containers | kebab-case with prefix | `siu-db-postgres`, `siu-backend-symfony-api` |
| Files | match the class name for PHP, kebab-case for config | `UserController.php`, `nginx.conf` |

**With AI:** include naming rules in your prompt or workflow: "use PascalCase for class names and camelCase for methods, following Symfony conventions."

#### Code organization

Organization is about **where things live**. A well-organized project lets you find any file in seconds.

**This project's organization:**
```
dev-ops-siu/
├── docker-compose.yml          # single source of truth for infrastructure
├── README.md                   # project documentation
├── .windsurf/workflows/        # AI workflow definitions
├── db-postgres/                # one directory per service
├── file-storage-s3/
├── backend-symfony-api/
│   ├── Dockerfile
│   └── src/                    # application code in standard Symfony structure
│       ├── Controller/
│       ├── Repository/
│       └── Entity/
├── frontend-nuxt/
│   ├── Dockerfile
│   ├── pages/                  # Nuxt page routes
│   └── components/             # reusable components
├── backoffice-nuxt/
│   ├── Dockerfile
│   ├── pages/
│   └── components/
└── nginx/
    ├── Dockerfile
    └── nginx.conf
```

**Principles:**
- **Service-per-directory** — each Docker service is self-contained
- **Config lives with the service** — `nginx.conf` is in `nginx/`, not in a root `config/` folder
- **No cross-service imports** — the backend does not import from the frontend; they communicate via HTTP
- **Workflows separate from code** — `.windsurf/workflows/` is tooling, not application code

#### Refactoring AI-generated code

AI code often needs refactoring because it is generated in one pass without considering long-term maintainability.

**When to refactor:**
- A file is longer than 200 lines
- A function is longer than 40 lines
- The same logic is duplicated in 2+ places
- Naming is inconsistent with the rest of the codebase
- A single file handles multiple concerns (e.g., HTTP + database + business logic)

**How to refactor with AI:**
1. Use the `/refactor-code` workflow
2. Cascade identifies code smells and proposes a plan
3. Changes are applied **one at a time** with explanation
4. After each change, verify behavior is unchanged (run tests)
5. Commit after each successful refactoring step

**Critical rule:** refactoring must NOT change behavior. If tests break after refactoring, the refactoring changed behavior — revert and try again.

#### Workflow: /refactor-code

This section is backed by `.windsurf/workflows/refactor-code.md`.

Usage: type `/refactor-code` in Cascade, point to the file(s) to refactor. Cascade will:
1. Read the file(s) and identify code smells (long functions, duplication, mixed concerns, inconsistent naming)
2. Propose a refactoring plan ordered from lowest to highest risk
3. Apply one change at a time with explanation
4. Wait for your confirmation before each next change
5. Verify no behavior changed (run tests or suggest manual verification)
6. Summarize all changes made

This ensures refactoring is safe, incremental, and reviewable — no big-bang rewrites.

</details>

11. Choosing the Right Tech Stack

* When to use React, Flutter, Python, Node.js, etc.
* Selecting databases
* Understanding APIs
* Authentication basics

<details>
<summary>Answers — Choosing the Right Tech Stack</summary>

#### When to use React, Flutter, Python, Node.js, etc.

The tech stack determines what you can build and how fast you can build it. With AI, the stack also determines how well the AI can help — some languages have better AI training data than others.

**For this project (dev-ops-siu), the stack is already chosen:**
- **Backend:** PHP 8.2 with Symfony on Apache — mature, well-documented, excellent AI support
- **Frontend:** Nuxt.js (Vue.js) — SSR-capable, good AI support, simpler than React for small teams
- **Database:** PostgreSQL — robust, relational, excellent for structured data
- **File storage:** S3-compatible (s3mock in dev) — industry standard
- **Reverse proxy:** Nginx — battle-tested, minimal config

**General guidance for choosing a stack with AI:**

| Need | Recommended | Why |
|---|---|---|
| Web app with SSR | Nuxt.js / Next.js | AI generates clean Vue/React code; SSR built-in |
| Mobile app (cross-platform) | Flutter | Single codebase, strong AI support for Dart |
| API-only backend | Node.js (Express) or PHP (Symfony) | Both have excellent AI training data |
| Data processing / ML | Python | AI is best at Python — it is the lingua franca of ML |
| Real-time app | Node.js (Socket.io) | Event-driven, AI handles the patterns well |
| Enterprise backend | PHP (Symfony) or Java (Spring) | Structured, typed, well-documented |

**Rule:** choose a stack that AI knows well. Obscure frameworks produce hallucinated code. Popular frameworks (React, Vue, Express, Symfony, Laravel, Django) have vast training data and produce reliable AI output.

#### Selecting databases

**PostgreSQL (this project):** relational, ACID-compliant, great for structured data with relationships. Use when:
- Data has clear relationships (users → posts → comments)
- You need transactions and data integrity
- You need advanced queries (joins, aggregations)

**Other options:**

| Database | When to use | When NOT to use |
|---|---|---|
| MySQL | Simple web apps, read-heavy workloads | When you need advanced features (JSON queries, CTEs) |
| MongoDB | Schema-less data, rapid prototyping, document storage | When data has complex relationships |
| Redis | Caching, sessions, real-time leaderboards | As a primary data store |
| SQLite | Local development, small apps, embedded | Concurrent writes, network access needed |

**With AI:** ask Cascade to design the schema. Always review the schema — AI tends to over-normalize or under-normalize. Verify foreign keys, indexes, and constraints are correct.

#### Understanding APIs

An API (Application Programming Interface) defines how services communicate. The three types you will encounter:

- **REST** — HTTP endpoints mapped to CRUD operations (GET=read, POST=create, PUT=update, DELETE=delete). This project uses REST.
- **GraphQL** — Single endpoint, client specifies exactly what data to fetch. Better for complex frontends with nested data.
- **gRPC** — Binary protocol, high-performance microservices. Overkill for most web apps.

**REST conventions for this project:**
```
GET    /api/users          → list users
GET    /api/users/{id}     → get one user
POST   /api/users          → create a user
PUT    /api/users/{id}     → update a user
DELETE /api/users/{id}     → delete a user
```

**With AI:** always specify the API style in your prompt: "Create a REST endpoint following Symfony conventions" — not just "create an API".

#### Authentication basics

Authentication answers "who are you?" — authorization answers "what can you do?".

**Common methods:**

| Method | How it works | When to use |
|---|---|---|
| Session-based | Server stores session, cookie sent with each request | Traditional web apps with server-rendered pages |
| JWT (JSON Web Token) | Token contains claims, signed by server, sent in Authorization header | APIs, SPAs, mobile apps |
| OAuth 2.0 | Third-party provider (Google, GitHub) authenticates the user | When you do not want to manage passwords |
| API Key | Static key sent in header or query param | Service-to-service communication |

**For this project:** JWT is the natural choice for a Symfony API consumed by Nuxt frontends. The flow is:
1. User sends credentials to `POST /api/auth/login`
2. Server validates and returns a JWT
3. Frontend stores the JWT and sends it in `Authorization: Bearer <token>` on every request
4. Server validates the JWT on each protected route

**With AI:** never ask AI to implement auth from scratch without specifying the method. AI will mix patterns (session + JWT + cookies) and produce insecure code. Use a proven library (LexikJWTAuthenticationBundle for Symfony).

</details>

12. Working with Databases

* Database design
* CRUD operations
* Database migrations
* Handling relationships
* Fixing database-related errors

<details>
<summary>Answers — Working with Databases</summary>

#### Database design

Good database design prevents bugs. With AI, the risk is that AI creates a schema that "works" but has no constraints, no indexes, and no relationships.

**Design checklist:**
- **Primary keys** — every table has an auto-incrementing or UUID primary key
- **Foreign keys** — relationships are enforced with FK constraints, not just naming conventions
- **Indexes** — add indexes on columns used in WHERE, JOIN, and ORDER BY clauses
- **NOT NULL constraints** — columns that must have a value are marked NOT NULL
- **UNIQUE constraints** — columns that must be unique (email, username) are enforced
- **Timestamps** — every table has `created_at` and `updated_at` columns
- **Soft delete** — use `deleted_at` (nullable) instead of hard DELETE for audit trails

**Example schema for this project:**
```sql
CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    email VARCHAR(255) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role VARCHAR(50) NOT NULL DEFAULT 'user',
    created_at TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP NOT NULL DEFAULT NOW(),
    deleted_at TIMESTAMP NULL
);

CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_deleted_at ON users(deleted_at);
```

**With AI:** ask Cascade to generate the SQL schema, then review it for missing constraints, indexes, and relationships. AI often forgets indexes on foreign keys.

#### CRUD operations

CRUD = Create, Read, Update, Delete. These are the four operations every resource needs.

**For this project (Symfony + PostgreSQL):**

| Operation | HTTP | Endpoint | SQL |
|---|---|---|---|
| Create | POST | `/api/users` | `INSERT INTO users ...` |
| Read (list) | GET | `/api/users` | `SELECT * FROM users ...` |
| Read (one) | GET | `/api/users/{id}` | `SELECT * FROM users WHERE id = ?` |
| Update | PUT/PATCH | `/api/users/{id}` | `UPDATE users SET ... WHERE id = ?` |
| Delete | DELETE | `/api/users/{id}` | `UPDATE users SET deleted_at = NOW() WHERE id = ?` (soft delete) |

**With AI:** ask Cascade to create one CRUD resource at a time (e.g., "Create CRUD for the users table"). Do not ask for all resources at once — you will get spaghetti code.

#### Database migrations

Migrations are version-controlled schema changes. They let you evolve the database without losing data.

**Migration rules:**
- **One change per migration** — do not combine multiple unrelated schema changes
- **Always include a down migration** — every `up()` must have a reversible `down()`
- **Never edit a migration that has been run in production** — create a new migration instead
- **Test both up and down** — run `migrate` then `migrate:rollback` to verify reversibility

**With Symfony (Doctrine migrations):**
```bash
# Generate a migration from entity changes
php bin/console make:migration

# Run migrations
php bin/console doctrine:migrations:migrate

# Rollback last migration
php bin/console doctrine:migrations:execute --down <version>
```

**With AI:** ask Cascade to generate the migration after you create or modify an entity. Always review the generated SQL — AI sometimes generates destructive operations (DROP TABLE) without warning.

#### Handling relationships

**Relationship types:**

| Type | Example | SQL implementation |
|---|---|---|
| One-to-one | User → Profile | `user_id` FK in `profiles` table with UNIQUE constraint |
| One-to-many | User → Posts | `user_id` FK in `posts` table |
| Many-to-many | User → Roles | Junction table `user_roles` with `user_id` + `role_id` FKs |

**Common mistakes AI makes:**
- Forgetting to index foreign keys (always add an index on every FK column)
- Creating circular relationships (A references B, B references A — usually a design smell)
- Not handling cascade deletes properly (use `ON DELETE CASCADE` or `ON DELETE SET NULL` deliberately)
- N+1 query problem — fetching a list of users then querying posts for each user individually instead of using a JOIN

**With AI:** when asking Cascade to create relationships, specify the cascade behavior: "Create a one-to-many relationship from User to Posts with cascade delete" — not just "add a relationship".

#### Fixing database-related errors

**Common database errors and fixes:**

| Error | Cause | Fix |
|---|---|---|
| `connection refused` | Database service not running or wrong port | Check `docker compose ps`, verify port mapping in `docker-compose.yml` |
| `permission denied` | Wrong credentials or user lacks privileges | Check `POSTGRES_USER` and `POSTGRES_PASSWORD` in docker-compose.yml |
| `relation does not exist` | Table not created or migration not run | Run `php bin/console doctrine:migrations:migrate` |
| `foreign key constraint violation` | Trying to delete/update a row referenced by another | Delete dependent rows first or use `ON DELETE CASCADE` |
| `duplicate key value` | UNIQUE constraint violation | Check for existing records before INSERT, or use `INSERT ... ON CONFLICT DO NOTHING` |
| `column does not exist` | Column not added or typo in query | Check the schema, run migrations, verify column name spelling |
| `N+1 query performance` | Loading related entities in a loop | Use `JOIN` or Doctrine's `fetch="EAGER"` or query builder with `addSelect` |

**With AI:** paste the exact error message and the SQL or ORM query. Use the `/debug-issue` workflow with an error report file in `docs/errors/`.

</details>

13. APIs

* Building REST APIs
* Consuming APIs
* Authentication with APIs
* API testing
* Debugging API requests

<details>
<summary>Answers — APIs</summary>

#### Building REST APIs

**REST API design principles:**
- **Resource-based URLs** — `/api/users` not `/api/getUsers`
- **HTTP methods convey intent** — GET (read), POST (create), PUT (full update), PATCH (partial update), DELETE (remove)
- **Status codes are meaningful** — 200 (OK), 201 (Created), 204 (No Content), 400 (Bad Request), 401 (Unauthorized), 403 (Forbidden), 404 (Not Found), 422 (Validation Error), 500 (Server Error)
- **Consistent response format** — always return JSON with a predictable structure

**Response format for this project:**
```json
// Success
{ "data": { "id": 1, "email": "user@example.com" }, "message": "User created" }

// Error
{ "error": "Validation failed", "details": { "email": "Email is required" } }
```

**With AI:** ask Cascade to create one endpoint at a time. Specify the HTTP method, URL, request body, and expected response. Use the `/plan-feature` workflow for multi-endpoint features.

#### Consuming APIs

**From Nuxt frontend (this project):**
```javascript
// Using $fetch (Nuxt 3 built-in)
const users = await $fetch('/api/users', {
  headers: { Authorization: `Bearer ${token}` }
})

// With error handling
try {
  const user = await $fetch(`/api/users/${id}`)
} catch (error) {
  console.error('API error:', error.statusCode, error.message)
}
```

**Best practices:**
- **Always handle errors** — network failures, 4xx, 5xx
- **Set timeouts** — do not let requests hang indefinitely
- **Use a base URL** — configure `API_BASE_URL` as an environment variable
- **Type the responses** — use TypeScript interfaces even in JS projects for documentation

**With AI:** ask Cascade to create a composable (e.g., `useUsers()`) that wraps the API calls. This keeps API logic in one place and reusable across components.

#### Authentication with APIs

**JWT flow for this project:**
1. **Login:** `POST /api/auth/login` with `{ email, password }` → returns `{ token: "..." }`
2. **Store token:** frontend stores the JWT in an HTTP-only cookie or localStorage
3. **Authenticated requests:** send `Authorization: Bearer <token>` header
4. **Token refresh:** if token expires, call `POST /api/auth/refresh` to get a new one
5. **Logout:** clear the token from storage

**Security rules:**
- Never store JWT in localStorage if you can use HTTP-only cookies (XSS protection)
- Always use HTTPS in production
- Set short expiration times (15 min for access token, 7 days for refresh token)
- Never put sensitive data in the JWT payload — it is base64 encoded, not encrypted

**With AI:** use a proven library (LexikJWTAuthenticationBundle for Symfony). Never ask AI to implement JWT from scratch — the crypto is too easy to get wrong.

#### API testing

**Three levels of API testing:**

**1. Manual testing with curl (fastest):**
```bash
# Login
curl -X POST http://localhost/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"admin@example.com","password":"secret"}'

# Get users with token
curl http://localhost/api/users \
  -H "Authorization: Bearer <token>"
```

**2. Automated integration tests (PHPUnit):**
```php
public function testGetUsersReturns200(): void
{
    $client = static::createClient();
    $client->request('GET', '/api/users');
    $this->assertEquals(200, $client->getResponse()->getStatusCode());
    $this->assertJson($client->getResponse()->getContent());
}
```

**3. Manual testing checklist (for each new endpoint):**
- Does it return the correct status code?
- Does it return the correct response format?
- Does it handle missing authentication?
- Does it handle invalid input?
- Does it handle non-existent resources?

**With AI:** use the `/add-test` workflow to generate tests for each endpoint.

#### Debugging API requests

**Common API errors and how to debug:**

| Symptom | Check first |
|---||
| 404 Not Found | URL spelling, route definition, Nginx proxy config |
| 401 Unauthorized | Token expired, missing Authorization header, wrong token format |
| 403 Forbidden | User role lacks permission, route access control misconfigured |
| 400 Bad Request | Request body format, Content-Type header, validation rules |
| 500 Internal Server Error | Server logs (`docker compose logs backend-symfony-api`), PHP error log |
| CORS error | Nginx headers, Symfony CORS bundle configuration |
| Timeout | Database query performance, network between containers |

**Debugging steps:**
1. Check the request: method, URL, headers, body — use browser DevTools Network tab
2. Check the response: status code, body, headers
3. Check the server logs: `docker compose logs <service>`
4. Check the route: `php bin/console debug:router` (Symfony)
5. Check the proxy: is Nginx forwarding correctly? Check `nginx.conf`

**With AI:** paste the full request (curl command or DevTools screenshot) and the server logs. Use the `/debug-issue` workflow.

</details>

14. AI-Assisted Automation

* Automating repetitive tasks
* Building scripts
* File automation
* Data processing
* Email automation
* Report generation

<details>
<summary>Answers — AI-Assisted Automation</summary>

#### Automating repetitive tasks

AI excels at repetitive tasks that follow a pattern. If you do something more than 3 times, automate it.

**Examples for this project:**
- Adding a new Docker service → `/add-docker-service` workflow
- Creating a new CRUD endpoint → `/plan-feature` + `/build-feature` workflow
- Writing tests for a new endpoint → `/add-test` workflow
- Committing changes with a good message → `/git-commit` workflow

**The automation test:** if you can describe the task as "always do X, then Y, then Z", it is automatable. If each instance requires unique creative decisions, it is not.

**With AI:** use the `/propose-workflow` workflow to detect repetitive patterns in your chat history and propose new workflows automatically.

#### Building scripts

Scripts are the simplest form of automation. This project already uses two:
- `scripts/git-flow-check.sh` — verifies repository state before a workflow
- `scripts/git-flow-branch.sh` — creates the correct Git Flow branch

**Script guidelines:**
- **One script = one responsibility** — do not combine unrelated functions
- **Clear exit codes** — 0 for success, 1 for error, with error messages on stderr
- **No hidden side effects** — the script should do what its name says
- **Idempotent** — running twice should not break anything
- **Documented** — header comment with usage, arguments, and exit codes

**With AI:** describe the task precisely: "Create a bash script that checks if all Docker services are running and returns exit 0 if yes, exit 1 with a list of stopped services if no." Cascade will generate a clean, documented script.

#### File automation

Common file automation tasks:
- **Batch renaming** — `rename 's/old/new/' *.php`
- **Format conversion** — CSV to JSON, XML to YAML
- **Template generation** — create a new controller with boilerplate
- **File validation** — check that all Dockerfiles have an EXPOSE instruction

**With AI:** ask Cascade to write a script that processes files. Always specify the input format, output format, and edge cases (empty files, missing fields, encoding issues).

#### Data processing

Data processing scripts transform data from one form to another.

**Typical pipeline:**
1. Read data (from file, database, or API)
2. Validate and clean (remove duplicates, fix types, handle nulls)
3. Transform (filter, aggregate, join, calculate)
4. Output (write to file, database, or API)

**With AI:** describe the input, the desired output, and the transformation rules. AI is excellent at data processing because the logic is deterministic. Use Python for complex transformations (pandas) and bash for simple file operations.

#### Email automation

Email automation is common in web apps: welcome emails, password resets, notifications.

**For this project (Symfony):**
```php
// Using Symfony Mailer
$email = (new Email())
    ->from('noreply@example.com')
    ->to($user->getEmail())
    ->subject('Welcome!')
    ->html($this->renderView('emails/welcome.html.twig', ['user' => $user]));

$mailer->send($email);
```

**With AI:** ask Cascade to create an email template and the sending logic. Always specify: trigger condition, recipient, subject, template variables, and whether it is HTML or plain text.

**In development:** use a service like Mailtrap or Mailhog (Docker container) to catch emails without sending real ones.

#### Report generation

Reports summarize data for humans. Common types:
- **Usage reports** — API calls per day, active users, error rates
- **Financial reports** — revenue, costs, projections
- **Audit reports** — who did what and when

**With AI:** describe the data source, the grouping, the calculations, and the output format (PDF, CSV, HTML table). AI can generate the SQL queries, the data aggregation logic, and the formatting code. Always review the SQL — report queries often have complex JOINs that AI can get wrong.

</details>

15. Security

* Protecting API keys
* Environment variables
* Authentication
* Authorization
* Common security mistakes AI makes

<details>
<summary>Answers — Security</summary>

#### Protecting API keys

**Rules:**
- **Never commit secrets to git** — use `.gitignore` for `.env`, `secret_password`, and similar files
- **Never hardcode API keys in source code** — always read from environment variables
- **Use Docker secrets or vaults in production** — not environment variables in docker-compose.yml
- **Rotate keys regularly** — if a key leaks, it should be easy to replace

**For this project:**
- `db-postgres/secret_password` is in `.gitignore` and used via `POSTGRES_PASSWORD_FILE`
- Environment variables are set in `docker-compose.yml` but should be overridden in production with real secrets management

**With AI:** never ask Cascade to "add an API key" — ask it to "read the API key from the `API_KEY` environment variable". AI will hardcode secrets if you do not explicitly tell it to use env vars.

#### Environment variables

**Convention for this project:**
```
# Database
POSTGRES_USER=siu_user
POSTGRES_DB=siu
POSTGRES_PASSWORD_FILE=/run/secrets/secret_password

# Backend
DATABASE_URL=postgresql://siu_user:password@db-postgres:5432/siu
JWT_SECRET=<generated-secret>

# Frontend
API_BASE_URL=http://localhost/api
```

**Rules:**
- **`.env` files are for development only** — never use `.env` in production
- **`.env.example` or `.env.dist` should be committed** — it documents what variables are needed without containing real values
- **Never put secrets in docker-compose.yml** — use Docker secrets or external env files
- **Validate env vars at startup** — the app should fail fast with a clear message if a required variable is missing

**With AI:** ask Cascade to "add a new environment variable `MAILER_DSN` and read it in the config". Always specify the variable name and where it should be used.

#### Authentication

Authentication verifies identity. For this project, JWT is the standard.

**Authentication checklist:**
- Passwords are hashed with bcrypt or argon2 — never MD5 or SHA1
- Login endpoint returns a JWT with expiration
- JWT is validated on every protected route
- Token refresh mechanism exists
- Logout invalidates the token (or relies on short expiration)
- Rate limiting on login endpoint (prevent brute force)

**With AI:** use proven libraries. For Symfony: LexikJWTAuthenticationBundle for JWT, Symfony PasswordHasher for hashing. Never let AI implement crypto from scratch.

#### Authorization

Authorization determines what an authenticated user can do.

**Role-based access control (RBAC) for this project:**
- **`ROLE_USER`** — can read their own data
- **`ROLE_ADMIN`** — can read/write all data, access backoffice
- **`ROLE_SUPER_ADMIN`** — can manage users and system config

**In Symfony:**
```php
#[IsGranted('ROLE_ADMIN')]
public function deleteUser(int $id): Response
{
    // Only admins can reach this
}
```

**Rules:**
- **Deny by default** — everything requires explicit permission
- **Check authorization on the server** — never trust frontend-only checks
- **Log access to sensitive operations** — who deleted what and when
- **Separate authentication from authorization** — knowing who you are ≠ what you can do

**With AI:** specify the roles and permissions in the prompt: "Create an admin-only endpoint to delete users, require ROLE_ADMIN". AI will add the appropriate guard.

#### Common security mistakes AI makes

| Mistake | Example | Prevention |
|---|---|---|
| Hardcoded secrets | `$apiKey = "sk-1234567890"` | Always ask for env var usage |
| SQL injection | `"SELECT * FROM users WHERE email = '" . $email . "'"` | Use parameterized queries or ORM |
| XSS | `echo $userInput` without escaping | Use template engines that auto-escape |
| Mass assignment | `$user->fill($request->all())` without field whitelist | Explicitly list allowed fields |
| Insecure CORS | `Access-Control-Allow-Origin: *` | Specify exact origins |
| Weak password hashing | `md5($password)` | Use bcrypt or argon2 |
| Missing rate limiting | No limit on login attempts | Add rate limiter on auth endpoints |
| Trusting client-side validation | Only validating in frontend | Always validate on server |
| Exposing error details | `return $exception->getMessage()` in production | Return generic error, log details server-side |
| Insecure JWT | Storing JWT in localStorage with no expiration | Use HTTP-only cookies, short expiration |

**With AI:** always use the `/review-generated-code` workflow after AI generates code that handles authentication, database queries, or user input. The review workflow flags these security issues automatically.

</details>

16. Deployment

* Deploying web applications
* Environment configuration
* Production debugging
* Handling deployment errors

<details>
<summary>Answers — Deployment</summary>

#### Deploying web applications

**Deployment options for this project:**

| Option | Best for | Complexity |
|---|---|---|
| Docker Compose on a VPS | Small projects, single server | Low |
| Docker Swarm | Multi-node, simple orchestration | Medium |
| Kubernetes | Large-scale, auto-scaling | High |
| PaaS (Render, Railway, Fly.io) | Fast deployment, no infra management | Low |
| Bare metal (no Docker) | Legacy, specific requirements | Medium |

**For this project (Docker Compose on a VPS):**
1. Build production images (not dev images — use multi-stage Dockerfiles)
2. Push images to a registry (Docker Hub, GitHub Container Registry)
3. SSH into the server, clone the repo, create `.env` with production secrets
4. Run `docker compose -f docker-compose.prod.yml up -d`
5. Configure Nginx with SSL (Let's Encrypt / Certbot)

**Production vs development differences:**
- **No dev servers** — use `nuxt build` + `nuxt start` instead of `nuxi dev`
- **No debug tools** — remove Xdebug, remove s3mock (use real S3)
- **HTTPS** — Nginx with SSL certificates
- **Resource limits** — set memory and CPU limits in docker-compose
- **Restart policies** — `restart: always` (not `unless-stopped`)

**With AI:** ask Cascade to create a `docker-compose.prod.yml` based on the existing `docker-compose.yml`. Specify what changes: no dev servers, real S3, SSL, resource limits.

#### Environment configuration

**Production environment checklist:**
- `APP_ENV=prod` — Symfony runs in production mode (no debug bar, cached config)
- `APP_DEBUG=false` — no stack traces exposed to users
- `DATABASE_URL` — points to production database (not Docker service name if external)
- `JWT_SECRET` — strong, randomly generated secret
- `MAILER_DSN` — real SMTP server
- `CORS_ALLOW_ORIGIN` — exact production domain (not `*`)
- `S3_ENDPOINT` — real S3 or S3-compatible service (not s3mock)

**Rules:**
- **Never use development `.env` in production**
- **Validate all required variables at startup** — fail fast if missing
- **Use Docker secrets for sensitive values** — not plain environment variables
- **Document required variables in `.env.example`** — commit this file, not `.env`

**With AI:** ask Cascade to create a `.env.example` file listing all required variables with descriptions and placeholder values.

#### Production debugging

**Debugging in production is harder because:**
- No debug bar or dev tools
- Stack traces are hidden from users
- You cannot easily add `var_dump()` and refresh
- Changes require a deployment

**Debugging tools:**
- **Logs** — `docker compose logs <service>` or `docker compose logs -f <service>` for real-time
- **Health check endpoint** — `GET /api/health` returns database connectivity, disk space, service status
- **Sentry or Bugsnag** — error tracking service that captures stack traces in production
- `docker compose exec <service> sh` — get a shell inside the container to inspect

**Debugging process:**
1. Check logs: `docker compose logs --tail=100 <service>`
2. Check service status: `docker compose ps`
3. Check health endpoint: `curl https://yourdomain.com/api/health`
4. Check resource usage: `docker stats`
5. If needed, exec into the container: `docker compose exec backend-symfony-api sh`

**With AI:** paste the production logs (anonymized — no secrets) and ask Cascade to diagnose. Use the `/debug-issue` workflow with an error report file.

#### Handling deployment errors

**Common deployment errors:**

| Error | Cause | Fix |
|---|---|---|
| Service won't start | Missing env var, wrong image, port conflict | Check logs: `docker compose logs <service>` |
| 502 Bad Gateway (Nginx) | Backend service not running or not responding | Check `docker compose ps`, verify backend is up |
| Database connection failed | Wrong DATABASE_URL, database not migrated | Run migrations: `docker compose exec backend php bin/console doctrine:migrations:migrate` |
| Frontend blank page | JS build failed, API URL wrong | Check browser console, verify `API_BASE_URL` |
| SSL certificate error | Certbot not configured, expired cert | Run `certbot renew`, check Nginx SSL config |
| Out of memory | Container memory limit too low | Increase `mem_limit` in docker-compose or optimize the app |
| Permission denied | Volume permissions, file ownership | `docker compose exec <service> chown -R www-data:www-data /var/www/html` |

**Rollback strategy:**
1. Keep the previous working image tagged in the registry
2. If deployment fails: `docker compose down`, update image tag to previous version, `docker compose up -d`
3. If database migration broke something: `php bin/console doctrine:migrations:execute --down <version>`
4. Always test the deployment on a staging environment first

**With AI:** paste the deployment error and the relevant logs. Use the `/debug-issue` workflow. Never let AI make changes directly to production — always test on staging first.

</details>

17. AI Limitations

* Knowing when AI is wrong
* Verifying AI-generated code
* Preventing hallucinations
* Recognizing poor architecture suggestions
* Metacognition in workflows — AI self-evaluation

<details>
<summary>Answers — AI Limitations</summary>

#### Knowing when AI is wrong

AI is wrong more often than it admits. The signs:

- **Code looks correct but uses functions that do not exist** — AI invents API methods that sound plausible
- **Imports reference packages that are not installed** — AI assumes dependencies that are not in `composer.json` or `package.json`
- **The code is too generic** — AI gives you a template instead of project-specific logic
- **AI avoids the hard part** — it writes the easy 80% and skips the edge cases with a `// TODO: handle errors`
- **AI contradicts itself** — it says one thing, then generates code that does the opposite

**The golden rule:** you must be able to identify what is wrong **before** it becomes a problem. The earlier you catch an error, the less work you have to redo. A bug caught at line 10 costs 1 minute. A bug caught after 200 lines of dependent code costs 1 hour.

**Practical approach:**
1. After each AI generation, read the code before running it
2. Check every function name against the actual API documentation
3. Verify every import exists in the project
4. If something looks suspicious, ask AI to explain it — if the explanation is vague, it is probably wrong

#### Verifying AI-generated code

Verification must happen **early and often**, not at the end. The worst workflow is: ask AI to build everything → run it → get 20 errors → try to fix them all at once.

**The right workflow:**
1. Ask AI to create **one file or one function**
2. Read it immediately — does it make sense?
3. Run it — does it work?
4. If yes → commit → move to the next step
5. If no → fix now while the context is small

This is why the `/build-feature` workflow enforces **one step at a time** and why `/review-generated-code` exists as a separate workflow to audit code after each build step.

**With AI:** use the `/review-generated-code` workflow after each build step, not just at the end of the project.

#### Preventing hallucinations

AI hallucinations are confident-sounding outputs that are factually wrong. They happen because AI predicts the next likely token — it does not "know" anything.

**Prevention techniques:**
- **Provide context files** — give AI the actual source code, not a description of it. If AI sees the real `docker-compose.yml`, it will not invent service names.
- **Use specific prompts** — "Create a POST endpoint at `/api/users` using Symfony 6.4 attributes" not "create an API"
- **Constrain the output** — "Use only the dependencies already in `composer.json`" not "add whatever you need"
- **Ask for references** — "Which Symfony method are you using for this?" — if AI cannot name it, it is hallucinating
- **Keep tasks small** — the bigger the task, the more room for hallucination. One function at a time.

#### Recognizing poor architecture suggestions

AI is good at writing code but bad at designing systems. Common poor suggestions:

| AI suggests | Why it is bad | What to do instead |
|---|---|---|
| "Put everything in one controller" | God class, hard to test, hard to maintain | Separate controllers by resource, use services for logic |
| "Use a global state / singleton" | Hidden dependencies, untestable | Use dependency injection |
| "Add a new package for this" | Dependency bloat, AI picks random packages | Check if the existing stack can do it first |
| "Store passwords in plain text / MD5" | Security disaster | Use bcrypt or argon2 |
| "Skip the database, use a JSON file" | No concurrency, no integrity, no queries | Use the database that is already configured |
| "Create a microservice for this" | Over-engineering for a small project | Keep it monolithic until you need to scale |

**Rule:** when AI suggests an architecture, ask "why?" — if the answer is "because it is a best practice" without project-specific reasoning, it is generic advice, not a good suggestion.

#### Metacognition in workflows — AI self-evaluation

**The problem:** AI does what you ask, but never checks if what it did is correct. It generates code, writes files, and moves on — without verifying its own output. This leads to accumulating errors that are expensive to fix later.

**The solution:** add a **metacognition step** to every workflow — a self-evaluation that happens **before** declaring the task done. This is the `/verify-output` workflow.

**What `/verify-output` does:**
1. Reads the trace file produced by the workflow
2. Reads every file that was created or modified
3. Checks for coherence:
   - Do the files reference each other correctly (imports, namespaces)?
   - Are there any hallucinated function names or API methods?
   - Do the service names match `docker-compose.yml`?
   - Are there unused imports or variables?
   - Does the code follow the project conventions?
4. Writes a verification report to `docs/verifications/<timestamp>-<workflow-name>.md`
5. If critical issues are found, the workflow is marked as **FAILED** and must be re-run

**How it is integrated:**
- Every workflow's last step before `/git-commit` is: `Run /verify-output`
- The verification is automatic — no user interaction
- If verification fails, the workflow does NOT commit — it reports the issues and stops

**This is metacognition:** the AI evaluates its own work before declaring it done. It catches errors while the context is still fresh, before they propagate to other parts of the codebase.

**Workflow: /verify-output**

This section is backed by `.windsurf/workflows/verify-output.md`.

Usage: called automatically at the end of every workflow. It will:
1. Read the trace file from the workflow that just ran
2. Read all files created or modified by that workflow
3. Check for coherence, hallucinations, convention violations
4. Write a verification report
5. Return pass/fail status

This ensures no workflow commits code that has not been self-verified.

</details>

18. Building Complete Projects

* Starting from an idea
* Planning
* Development
* Testing
* Deployment
* Maintenance

<details>
<summary>Answers — Building Complete Projects</summary>

#### À voir en atelier

Cette section sera traitée en atelier pratique. L'objectif est de couvrir le cycle complet :

1. **Transformer une idée en projet** — définir le périmètre, les utilisateurs, les fonctionnalités minimales (MVP)
2. **Planifier** — utiliser le workflow `/plan-feature` pour produire un plan structuré (services affectés, fichiers à créer, ordre des étapes)
3. **Développer** — utiliser `/build-feature` étape par étape, avec `/verify-output` après chaque étape
4. **Tester** — utiliser `/add-test` pour chaque endpoint ou fonctionnalité
5. **Déployer** — créer un `docker-compose.prod.yml`, configurer SSL, déployer sur un VPS
6. **Maintenir** — utiliser `/debug-issue` et `/fix-bug-with-context` pour les bugs en production, `/refactor-code` pour la dette technique

L'atelier démontrera comment les workflows enchaînés (`/plan-feature` → `/build-feature` → `/verify-output` → `/add-test` → `/git-commit`) créent un pipeline de développement structuré et traçable.

</details>

19. Productivity Techniques

* Keyboard shortcuts
* AI workflows
* Documentation
* Managing project context
* Saving prompts
* Organizing conversations with AI

<details>
<summary>Answers — Productivity Techniques</summary>

#### Keyboard shortcuts

- **Ctrl/Cmd + S** — save (triggers format-on-save in most IDEs)
- **Ctrl/Cmd + Z** — undo (your best friend with AI)
- **Ctrl/Cmd + Shift + P** — command palette (Windsurf / VS Code)
- **Ctrl/Cmd + P** — quick file open
- **Alt + ↑/↓** — move line up/down
- **Ctrl/Cmd + D** — select next occurrence (multi-cursor)
- **Ctrl/Cmd + /** — toggle comment

#### AI workflows

Les workflows (ce projet en a 12) éliminent la répétition. Au lieu de retaper le même contexte à chaque prompt, tu invoques un slash command qui contient déjà les règles, la structure, et les conventions.

**Gain réel :** un workflow de 30 lignes remplace 5 minutes de prompt engineering à chaque utilisation. Sur 10 utilisations, c'est 50 minutes économisées.

#### Documentation

- Documente **pour ton futur toi**, pas pour les autres
- Les fichiers de trace dans `/docs/` sont ta documentation automatique — chaque workflow produit une trace traçable et horodatée
- Un `README.md` à jour vaut mieux que 10 commentaires dans le code

#### Managing project context

- Donne à AI **les fichiers pertinents**, pas une description vague
- Utilise `@file` pour référencer un fichier dans Windsurf
- Garde le contexte petit : 3-5 fichiers max par prompt
- Si AI perd le contexte, utilise les traces dans `/docs/` pour le restaurer

#### Saving prompts

- Les workflows **sont** tes prompts sauvegardés — ils vivent dans `.windsurf/workflows/`
- Un bon workflow capture un prompt qui fonctionne et le rend réutilisable
- Utilise `/propose-workflow` pour détecter les prompts répétitifs et les convertir en workflows

#### Organizing conversations with AI

- **Une tâche = une conversation** — ne mélange pas 3 features dans le même chat
- **Commence par le contexte** — fichiers, conventions, contraintes — avant de demander du code
- **Si la conversation devient confuse, recommence** — il vaut mieux repartir propre que débugger un AI confus
- **Utilise les traces** — les fichiers dans `/docs/` te permettent de reprendre où tu as arrêté dans une nouvelle session

</details>

20. Best Practices

* How professional developers use AI
* Avoiding dependency on AI
* Learning while using AI
* Building confidence to debug independently

<details>
<summary>Answers — Best Practices</summary>

#### How professional developers use AI

- AI est un **assistant**, pas un remplaçant — le dev valide, corrige, et prend les décisions
- **Petits incréments** — une tâche à la fois, vérifier, commit, passer à la suivante
- **Contexte explicite** — fournir les fichiers, les conventions, les contraintes — ne pas laisser AI deviner
- **Vérification systématique** — utiliser `/verify-output` après chaque workflow
- **Traces pour tout** — chaque action est documentée dans `/docs/` pour audit et amélioration

#### Avoiding dependency on AI

- **Comprends le code que AI génère** — si tu ne peux pas l'expliquer, ne le commit pas
- **Apprends les fondamentaux** — HTTP, SQL, Git, Docker — AI ne remplace pas ces connaissances
- **Débogue sans AI d'abord** — essaie de trouver le problème toi-même avant de demander à AI
- **Utilise AI pour le volume, pas pour les décisions** — AI écrit le boilerplate, tu choisis l'architecture

#### Learning while using AI

- **Lis le code généré** — chaque génération est une occasion d'apprendre un pattern
- **Demande des explications** — "pourquoi tu as utilisé cette approche ?" — AI explique, tu apprends
- **Compare avec la doc** — vérifie les fonctions que AI utilise dans la documentation officielle
- **Note les erreurs récurrentes** — garde une liste des hallucinations ou erreurs que tu vois souvent

#### Building confidence to debug independently

- **Commence petit** — débogue une erreur de syntaxe toi-même avant de demander à AI
- **Utilise les logs** — `docker compose logs`, `var_dump`, `console.log` — avant AI
- **Garde un journal** — note comment tu as résolu chaque bug — tu reconnaîtras les patterns
- **Le workflow `/debug-issue` te guide** — il structure ta démarche sans faire le travail à ta place

</details>

Practical Exercises I Would Like

* Build a complete application from scratch using AI.
* Intentionally introduce bugs and learn how to debug them.
* Learn how to continue a project after AI loses context.
* Learn how to recover a broken project.
* Learn how to refactor messy AI-generated code.
* Learn how to deploy a completed project.

<details>
<summary>Answers — Practical Exercises</summary>

#### Build a complete application from scratch using AI

**Exercice :** construire une API REST complète pour gérer une bibliothèque (livres, emprunts, utilisateurs).

**Étapes :**
1. `/plan-feature` avec un fichier `docs/feature-requests/library-api.md` décrivant les besoins
2. `/build-feature` étape par étape : entité Book → migration → controller → tests
3. `/verify-output` après chaque étape
4. `/add-test` pour chaque endpoint
5. `/git-commit` après chaque étape validée

**Objectif :** démontrer le pipeline complet de workflows enchaînés sur un projet réel.

#### Intentionally introduce bugs and learn how to debug them

**Exercice :** casser volontairement le code (mauvais nom de service, port incorrect, import manquant) et utiliser `/debug-issue` pour diagnostiquer.

**Objectif :** apprendre à lire les erreurs, formuler des hypothèses, et utiliser les logs Docker avant de demander à AI.

#### Learn how to continue a project after AI loses context

**Exercice :** démarrer une feature dans une session, puis reprendre dans une nouvelle session en utilisant uniquement les traces dans `/docs/`.

**Objectif :** démontrer que les traces horodatées permettent de restaurer le contexte sans rejouer toute la conversation.

#### Learn how to recover a broken project

**Exercice :** casser le projet (git reset, merge conflict, migration cassée) et le restaurer avec Git (`git reflog`, `git revert`, `git reset`).

**Objectif :** maîtriser les commandes Git de récupération et comprendre que Git est la sécurité ultime.

#### Learn how to refactor messy AI-generated code

**Exercice :** prendre un fichier généré rapidement (sans workflows) et utiliser `/refactor-code` pour le nettoyer.

**Objectif :** voir la différence entre du code généré avec et sans workflow, et apprendre les patterns de refactoring.

#### Learn how to deploy a completed project

**Exercice :** créer un `docker-compose.prod.yml`, configurer SSL avec Certbot, déployer sur un VPS.

**Objectif :** passer de `docker compose up` en local à un déploiement production réel avec HTTPS.

</details>
* Build a real-world automation script.