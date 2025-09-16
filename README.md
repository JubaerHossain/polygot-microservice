# Production-Ready Polyglot Microservices

## Architecture

- **API Gateway** (Node.js) - Request routing, rate limiting, authentication
- **User Service** (Go) - User management with PostgreSQL
- **Order Service** (Python/FastAPI) - Order processing with MongoDB
- **Notification Service** (Java/Spring Boot) - Event-driven notifications

## Quick Start

```bash
# Build and start all services
make build && make up

# Test the system
make test

# View logs
make logs

# Deploy to Kubernetes
make deploy
```

## Services

| Service | Port | Language | Database |
|---------|------|----------|----------|
| API Gateway | 3000 | Node.js | Redis |
| User Service | 8080 | Go | PostgreSQL |
| Order Service | 8000 | Python | MongoDB |
| Notification Service | 8090 | Java | RabbitMQ |

## Monitoring

- Prometheus: http://localhost:9090
- RabbitMQ Management: http://localhost:15672

## Production Features

- Multi-stage Docker builds
- Health checks and readiness probes
- Horizontal Pod Autoscaling
- Resource limits and requests
- Security headers and rate limiting
- Event-driven architecture with RabbitMQ
- Monitoring with Prometheus