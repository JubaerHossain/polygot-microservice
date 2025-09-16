.PHONY: build up down logs clean deploy test aws-deploy gcp-deploy local-test update scale status dev

# Local Development
build:
	docker-compose build

up:
	docker-compose up -d

dev:
	docker-compose up

down:
	docker-compose down

logs:
	docker-compose logs -f

clean:
	docker-compose down -v
	docker system prune -f

# Testing
test: local-test

local-test:
	@echo "Starting comprehensive local tests..."
	./scripts/local-test.sh

# Quick health check
health:
	@echo "Checking service health..."
	@curl -s http://localhost:3000/health && echo " ✅ API Gateway"
	@curl -s http://localhost:8080/health && echo " ✅ User Service"
	@curl -s http://localhost:8000/health && echo " ✅ Order Service"

# Database access
db-postgres:
	docker-compose exec postgres psql -U postgres -d users

db-mongo:
	docker-compose exec mongo mongosh orders

db-redis:
	docker-compose exec redis redis-cli

# Production Deployment
deploy:
	kubectl apply -f k8s/

aws-deploy:
	./scripts/aws-deploy.sh

gcp-deploy:
	./scripts/gcp-deploy.sh

# Zero-downtime update
update:
	./scripts/rolling-update.sh all latest

# Manual scaling
scale:
	@echo "Usage: make scale SERVICE=api-gateway REPLICAS=5"
	@if [ -n "$(SERVICE)" ] && [ -n "$(REPLICAS)" ]; then \
		./scripts/scale.sh $(SERVICE) $(REPLICAS); \
	fi

# Check deployment status
status:
	kubectl get pods,svc,hpa -n microservices

# Help
help:
	@echo "Available commands:"
	@echo "  make build     - Build all services"
	@echo "  make up        - Start services in background"
	@echo "  make dev       - Start services with logs"
	@echo "  make test      - Run comprehensive tests"
	@echo "  make health    - Quick health check"
	@echo "  make logs      - View all service logs"
	@echo "  make clean     - Clean up containers and volumes"