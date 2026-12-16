# Task integration repository

This repository owns Docker Compose, shared development commands, database documentation, and integration CI. The application code is pinned through the `backend/` and `frontend/` Git submodules.

## Work across repositories

- Run `git submodule update --init --recursive` after cloning or when the superproject pins change.
- Follow `backend/AGENTS.md` or `frontend/AGENTS.md` when working inside a component. Run component Git commands from that component so its code and history stay in its repository.
- Commit and push a component change before updating its gitlink here. Keep the two pins compatible and confirm both commits are reachable from their GitHub remotes.
- Keep shared environment overrides in the root `.env`. Compose build files and entrypoints live in `docker/`.

## Develop and verify

- Run `make dev` for the whole stack or `make dev-backend` for the API and PostgreSQL. The default UI and API ports are 5173 and 8080.
- Run `make check` for the backend and `make check-fe` for the frontend. The frontend check requires dependencies installed with `npm --prefix frontend ci`.
- After changing Doctrine mappings, run `make validate` and update `docs/database-schema.md` if the schema changes.
- Use `make phpunit TARGET=backend/tests/Auth` to run a backend test module. Install Chromium with `npm --prefix frontend exec -- playwright install chromium` and run `make playwright` against the running backend for browser tests.
- Keep the root CI wired to the component actions. The manual Playwright workflow starts the combined stack and runs the browser tests.

## Update the API contract

Run `make oas-be` and then `make oas-fe` from the root. Commit `backend/public/openapi.json` in the backend repository. Commit the copied `frontend/openapi.json` and regenerated `frontend/src/data/generated/` in the frontend repository. Update the gitlinks together in the integration repository.

## Collaborate

- Use the interactive dialog for necessary user questions when available. Resolve routine implementation choices using project context.
- Use short, descriptive commit subjects. In pull requests, summarize the behavior change and checks run, link related issues, and include screenshots for visible changes.
