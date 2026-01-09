.PHONY: help build deploy test clean logs status restart scale

# Colors for help text
YELLOW := \033[1;33m
GREEN := \033[0;32m
NC := \033[0m

help: ## Show this help message
	@echo "$(GREEN)SDE Backend - Kubernetes Commands$(NC)"
	@echo ""
	@echo "$(YELLOW)Usage:$(NC)"
	@echo "  make [target]"
	@echo ""
	@echo "$(YELLOW)Targets:$(NC)"
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  $(GREEN)%-15s$(NC) %s\n", $$1, $$2}'

build: ## Build Docker image
	@echo "$(YELLOW)Building Docker image...$(NC)"
	docker build -t sde-backend:latest .
	@if kubectl config current-context | grep -q "minikube"; then \
		echo "$(YELLOW)Loading image into Minikube...$(NC)"; \
		minikube image load sde-backend:latest; \
	fi
	@echo "$(GREEN)✅ Build complete$(NC)"

deploy: ## Deploy to Kubernetes
	@echo "$(YELLOW)Deploying to Kubernetes...$(NC)"
	@./deploy.sh

test: ## Run API tests
	@echo "$(YELLOW)Testing API endpoints...$(NC)"
	@./test-api.sh

clean: ## Delete all Kubernetes resources
	@echo "$(YELLOW)Cleaning up...$(NC)"
	@./cleanup.sh

logs: ## View backend logs
	@kubectl logs -l app=sde-backend -f

logs-db: ## View database logs
	@kubectl logs -l app=postgres -f

status: ## Show all resources
	@echo "$(YELLOW)Kubernetes Resources:$(NC)"
	@kubectl get all
	@echo ""
	@echo "$(YELLOW)Persistent Volumes:$(NC)"
	@kubectl get pvc

describe: ## Describe all pods
	@echo "$(YELLOW)Backend Pods:$(NC)"
	@kubectl describe pods -l app=sde-backend
	@echo ""
	@echo "$(YELLOW)Database Pods:$(NC)"
	@kubectl describe pods -l app=postgres

restart: ## Restart backend deployment
	@echo "$(YELLOW)Restarting backend...$(NC)"
	@kubectl rollout restart deployment/sde-backend
	@kubectl rollout status deployment/sde-backend
	@echo "$(GREEN)✅ Restart complete$(NC)"

scale: ## Scale backend (use REPLICAS=N)
	@echo "$(YELLOW)Scaling backend to $(or $(REPLICAS),2) replicas...$(NC)"
	@kubectl scale deployment sde-backend --replicas=$(or $(REPLICAS),2)
	@echo "$(GREEN)✅ Scaled to $(or $(REPLICAS),2) replicas$(NC)"

shell-backend: ## Open shell in backend pod
	@kubectl exec -it $$(kubectl get pod -l app=sde-backend -o jsonpath="{.items[0].metadata.name}") -- /bin/sh

shell-db: ## Open shell in database pod
	@kubectl exec -it $$(kubectl get pod -l app=postgres -o jsonpath="{.items[0].metadata.name}") -- /bin/bash

port-forward: ## Forward backend port to localhost:8080
	@echo "$(GREEN)Forwarding http://localhost:8080 -> backend$(NC)"
	@echo "Press Ctrl+C to stop"
	@kubectl port-forward service/sde-backend 8080:80

get-url: ## Get service URL
	@if kubectl config current-context | grep -q "minikube"; then \
		echo "$(GREEN)Service URL:$(NC)"; \
		minikube service sde-backend --url; \
	else \
		echo "$(GREEN)Service Info:$(NC)"; \
		kubectl get service sde-backend; \
	fi

dev: ## Run in development mode (local)
	@echo "$(YELLOW)Starting development server...$(NC)"
	npm run dev

install: ## Install dependencies
	@echo "$(YELLOW)Installing dependencies...$(NC)"
	npm install
	npx prisma generate
	@echo "$(GREEN)✅ Dependencies installed$(NC)"

migrate: ## Run database migrations (local)
	@echo "$(YELLOW)Running migrations...$(NC)"
	npx prisma migrate dev
	@echo "$(GREEN)✅ Migrations complete$(NC)"

docker-compose-up: ## Start local environment with docker-compose
	docker-compose up -d
	@echo "$(GREEN)✅ PostgreSQL running on localhost:5432$(NC)"

docker-compose-down: ## Stop local environment
	docker-compose down
	@echo "$(GREEN)✅ Stopped$(NC)"

watch: ## Watch pod status
	@watch -n 1 kubectl get pods

events: ## Show recent events
	@kubectl get events --sort-by=.metadata.creationTimestamp

top: ## Show resource usage
	@kubectl top pods 2>/dev/null || echo "$(YELLOW)Metrics not available. Enable with: minikube addons enable metrics-server$(NC)"

redeploy: build restart ## Rebuild image and restart deployment

full-deploy: build deploy test ## Build, deploy, and test

.DEFAULT_GOAL := help
