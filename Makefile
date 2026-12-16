.DEFAULT_GOAL := help

COMPOSE ?= docker compose
COMPOSE_DEV = $(COMPOSE) --profile frontend
BACKEND = $(COMPOSE) exec -T backend
CONSOLE = $(BACKEND) php bin/console
FRONTEND_NPM = npm --prefix frontend
OPENAPI_SPEC = backend/public/openapi.json
OPENAPI_EXPORT = $(CONSOLE) nelmio:apidoc:dump --format=json
TARGETS = $(patsubst backend/%,%,$(TARGET))

export TASK_UID ?= $(shell id -u)
export TASK_GID ?= $(shell id -g)

.PHONY: help dev dev-backend dev-down dev-restart dev-logs dev-status up down restart logs status openapi \
	oas-be oas-fe \
	php php-tester phpabout composer-install check phplint phpcs phpcsfix phpecs phpecsfix phpstan deptrac \
	phpunit phpunit-coverage \
	check-fe jest playwright eslint prettier prettierfix typecheck \
	validate dsu dsd migrate migration-diff migration-status sql cache clear

help:
	@printf '%s\n' \
		'make dev               Start the backend, PostgreSQL, and frontend' \
		'make dev-backend       Start the backend and PostgreSQL' \
		'make dev-down          Stop the project and preserve its data' \
		'make dev-restart       Recreate the project containers' \
		'make dev-logs          Follow the project logs' \
		'make dev-status        Show container status' \
		'make php               Open a shell in the backend container' \
		'make check             Run all backend checks' \
		'make phpunit           Run the backend tests' \
		'make phpunit-coverage  Write the PHPUnit HTML report to backend/tmp/phpunit-coverage' \
		'make phpcs, make phpecs                  Check PHP code style' \
		'make phpcsfix, make phpecsfix            Fix PHP code style' \
		'make phplint, make phpstan, make deptrac Run individual checks' \
		'make check-fe          Run frontend lint, formatting, type checks, and Jest' \
		'make jest              Run the frontend unit tests' \
		'make playwright        Run the browser tests against the local backend' \
		'make eslint            Lint frontend files' \
		'make prettier          Check frontend formatting' \
		'make prettierfix       Apply frontend formatting' \
		'make typecheck         Check frontend TypeScript types' \
		'make openapi           Print the OpenAPI specification as JSON' \
		'make oas-be            Write the OpenAPI specification to backend/public/openapi.json' \
		'make oas-fe            Generate the TypeScript client and models' \
		'make validate          Validate the Doctrine schema' \
		'make dsu               Apply Doctrine schema changes directly' \
		'make dsd               Drop the Doctrine schema and its data' \
		'make migrate           Apply database migrations' \
		'make migration-diff    Generate a migration from mapping changes' \
		'make migration-status  Show migration status' \
		'make sql               Open the PostgreSQL console'

up: dev
down: dev-down
restart: dev-restart
logs: dev-logs
status: dev-status

dev:
	$(COMPOSE_DEV) up --build --wait

dev-backend:
	$(COMPOSE) up --build --wait backend

dev-down:
	$(COMPOSE_DEV) down

dev-restart:
	$(COMPOSE_DEV) up --force-recreate --wait

dev-logs:
	$(COMPOSE_DEV) logs -f

dev-status:
	$(COMPOSE_DEV) ps

php:
	$(COMPOSE) exec backend sh

php-tester:
	$(COMPOSE) exec -e APP_ENV=test backend sh

phpabout:
	$(CONSOLE) about

openapi:
	@$(OPENAPI_EXPORT)

oas-be:
	@set -eu; \
		tmp=$$(mktemp "$(OPENAPI_SPEC).XXXXXX"); \
		trap 'rm -f "$$tmp"' EXIT; \
		$(OPENAPI_EXPORT) > "$$tmp"; \
		chmod 644 "$$tmp"; \
		mv "$$tmp" "$(OPENAPI_SPEC)"; \
		printf 'Wrote the OpenAPI specification to %s\n' "$(OPENAPI_SPEC)"

oas-fe:
	cp "$(OPENAPI_SPEC)" frontend/openapi.json
	$(FRONTEND_NPM) run api:generate

check-fe: eslint prettier typecheck jest

jest:
	$(FRONTEND_NPM) test -- --runInBand --coverage

playwright:
	$(FRONTEND_NPM) run test:e2e

eslint:
	$(FRONTEND_NPM) run lint

prettier:
	$(FRONTEND_NPM) run format:check

prettierfix:
	$(FRONTEND_NPM) run prettify

typecheck:
	$(FRONTEND_NPM) run typecheck

composer-install:
	$(BACKEND) composer install

check phplint deptrac:
	$(BACKEND) composer $@

phpstan:
	$(BACKEND) composer phpstan -- $(TARGETS)

phpunit:
	$(BACKEND) composer phpunit -- $(TARGETS)

phpunit-coverage:
	$(BACKEND) composer phpunit:coverage -- $(TARGETS)

phpcs:
	$(BACKEND) composer phpcs -- $(TARGETS)

phpcsfix:
	$(BACKEND) composer phpcs:fix -- $(TARGETS)

phpecs:
	$(BACKEND) composer ecs -- $(TARGETS)

phpecsfix:
	$(BACKEND) composer ecs:fix -- $(TARGETS)

validate:
	$(BACKEND) composer doctrine:validate

dsu:
	$(CONSOLE) doctrine:schema:update --force

dsd:
	$(CONSOLE) doctrine:schema:drop --force

migrate:
	$(CONSOLE) doctrine:migrations:migrate --no-interaction

migration-diff:
	$(CONSOLE) doctrine:migrations:diff

migration-status:
	$(CONSOLE) doctrine:migrations:status

sql:
	$(COMPOSE) exec database sh -c 'exec psql -U "$$POSTGRES_USER" -d "$$POSTGRES_DB"'

cache: clear

clear:
	$(CONSOLE) cache:clear
	$(BACKEND) vendor/bin/phpstan clear-result-cache --configuration phpstan.neon
