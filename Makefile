.PHONY: bootstrap up prod-up down logs migrate test lint build verify package dev

bootstrap:
	./scripts/bootstrap.sh

up:
	docker compose up --build -d

prod-up:
	docker compose -f docker-compose.yml -f docker-compose.prod.yml up --build -d

down:
	docker compose down

logs:
	docker compose logs -f

migrate:
	docker compose run --rm migrate

test:
	cd backend && go test ./...
	cd frontend && npm test --if-present

lint:
	cd backend && go vet ./...
	cd frontend && npm run lint

build:
	cd backend && go build ./cmd/api
	cd frontend && npm run build

verify:
	./scripts/verify-release.sh

package:
	./scripts/package-release.sh 0.1.0

dev:
	docker compose -f docker-compose.yml -f docker-compose.dev.yml up -d postgres docker-proxy traefik
	@echo "Run backend and frontend locally using docs/DEVELOPMENT.md"
