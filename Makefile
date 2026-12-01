.DEFAULT_GOAL := help

API_DIR := apps/api
WEB_DIR := apps/web
# Prefer the project virtualenv interpreter across Unix and Windows Git Bash.
API_PYTHON := $(shell if [ -x $(API_DIR)/venv/bin/python ]; then echo $(API_DIR)/venv/bin/python; elif [ -x $(API_DIR)/venv/Scripts/python.exe ]; then echo $(API_DIR)/venv/Scripts/python.exe; else echo python3; fi)

.PHONY: help infra-up infra-down dev-api dev-web test lint typecheck check

help: ## Show available targets
	@awk 'BEGIN {FS = ":.*##"; printf "\nUsage:\n  make \033[36m<target>\033[0m\n\nTargets:\n"} /^[a-zA-Z_-]+:.*?##/ { printf "  \033[36m%-14s\033[0m %s\n", $$1, $$2 }' $(MAKEFILE_LIST)

infra-up: ## Start local MongoDB and Qdrant containers
	docker compose up -d

infra-down: ## Stop local MongoDB and Qdrant containers
	docker compose down

dev-api: ## Run the FastAPI development server on :8000
	cd $(API_DIR) && $(patsubst $(API_DIR)/%,%,$(API_PYTHON)) -m uvicorn app.main:app --reload --host 0.0.0.0 --port 8000

dev-web: ## Run the Next.js development server on :3000
	cd $(WEB_DIR) && npm run dev

test: ## Run the backend pytest suite
	cd $(API_DIR) && $(patsubst $(API_DIR)/%,%,$(API_PYTHON)) -m pytest -q

lint: ## Run backend flake8 and frontend ESLint
	cd $(API_DIR) && $(patsubst $(API_DIR)/%,%,$(API_PYTHON)) -m flake8 app/ --select=F,E9
	cd $(WEB_DIR) && npm run lint

typecheck: ## Run TypeScript typechecking for the web app
	cd $(WEB_DIR) && npx tsc --noEmit

check: lint typecheck test ## Run all CI verification gates locally
