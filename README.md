# Task

[![Integration CI](https://github.com/janmikolas/task/actions/workflows/ci.yml/badge.svg)](https://github.com/janmikolas/task/actions/workflows/ci.yml)

Task is a workspace-based task tracker. Teams can manage tasks in numbered series, assign workspace roles, and review changes over time.

## Repositories

| Repository                                                   | What it contains                                                                              |
| ------------------------------------------------------------ | --------------------------------------------------------------------------------------------- |
| [Task](https://github.com/janmikolas/task)                   | Docker Compose, local development commands, database documentation, and integration workflows |
| [Task Frontend](https://github.com/janmikolas/task-frontend) | React, TypeScript, Vite, and browser tests, checked out at `frontend/`                        |
| [Task Backend](https://github.com/janmikolas/task-backend)   | Symfony API, PostgreSQL migrations, and the OpenAPI contract, checked out at `backend/`       |

## Quick start

Install Git, Make, and Docker with the Compose plugin. Clone the stack with both submodules and start it.

```sh
git clone --recurse-submodules https://github.com/janmikolas/task.git
cd task
make dev
```

Open the [frontend](http://localhost:5173) or check the [API health endpoint](http://localhost:8080/api/health). Compose starts PostgreSQL 17, generates local JWT keys, and applies migrations. PostgreSQL data and JWT keys use Docker volumes.

| Command            | Purpose                                  |
| ------------------ | ---------------------------------------- |
| `make dev-backend` | Start the API and PostgreSQL             |
| `make dev-status`  | Show the running services                |
| `make dev-logs`    | Follow service logs                      |
| `make dev-down`    | Stop services and keep their volumes     |
| `make help`        | List development and maintenance targets |

The default Compose project is `task`. To reuse volumes created under another project name, set `COMPOSE_PROJECT_NAME` and the matching database and JWT settings in the root `.env`. The [Compose file](compose.yaml) lists the available settings. The [PHP configuration](docker/backend-php.ini) sets the development memory limit and OPcache options.

Task lists, task history, and workspace members default to 20 items per page with a maximum of 100. The backend defines these defaults in `backend/.env`. To override them locally, set `TASK_PAGE_SIZE` and `TASK_MAX_PAGE_SIZE` in `backend/.env.local`.

The backend defaults to 5 registration requests per IP every 15 minutes. Each account can send 30 task creation requests and 20 task deletion requests per minute. Override `AUTH_REGISTRATION_LIMIT`, `TASK_CREATION_LIMIT`, and `TASK_DELETION_LIMIT` in `backend/.env.local`.

## Work with submodules

After pulling changes to this repository, run `git submodule update --init --recursive` to check out the pinned frontend and backend commits.

Commit and push component changes to their own repositories first. Then stage the updated `frontend` or `backend` gitlink in this repository. A fresh clone and integration CI both use those pinned commits.

## Update the API contract

With the backend running and frontend dependencies installed via `npm --prefix frontend ci`, run:

```sh
make oas-be
make oas-fe
```

Commit `public/openapi.json` in the backend. Commit `openapi.json` and `src/data/generated/` in the frontend. Update both submodule pins together when the API change affects both repositories.

## Run checks

| Command           | Checks                                                   |
| ----------------- | -------------------------------------------------------- |
| `make check`      | Backend style, static analysis, and PHPUnit              |
| `make validate`   | Doctrine mappings                                        |
| `make check-fe`   | Frontend lint, formatting, TypeScript, and Jest coverage |
| `make playwright` | Chromium tests against the running backend               |

For Playwright, set `AUTH_REGISTRATION_LIMIT=100` in `backend/.env.local` and start the backend with `make dev-backend`. The higher limit lets the test suite register its accounts from one IP. Install frontend dependencies and run `npm --prefix frontend exec -- playwright install chromium`. Set `API_PROXY_TARGET` if the backend uses a port other than 8080. Playwright builds the frontend and starts Vite preview on port 4173. Failed tests save traces under `frontend/tmp/playwright/`.

Each component runs its own CI on pushes and pull requests. The [root CI](.github/workflows/ci.yml) runs both sets of checks at the pinned revisions and compares their OpenAPI files. Run the full-stack browser tests from **Actions → Playwright → Run workflow** on GitHub. Failed runs upload the `playwright-results` artifact. [Playwright workflow](.github/workflows/playwright.yml)

The root workflows check out submodules recursively. If a submodule becomes private, provide the root repository with a `SUBMODULES_READ_TOKEN` Actions secret that has read access to the root and both submodule repositories.

See the [database schema](docs/database-schema.md) for relationships, indexes, and migration details.
