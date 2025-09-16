# Local Development Setup

## Prerequisites
```bash
docker --version          # >= 20.10
docker-compose --version  # >= 2.0
make --version            # Any version
curl --version            # For testing
jq --version              # For JSON formatting (optional)
```

## Quick Start
```bash
# 1. Start all services
make build && make up

# 2. Wait for services (takes ~2-3 minutes)
docker-compose logs -f

# 3. Test the system
make test

# 4. Access services
open http://localhost:3000/health    # API Gateway
open http://localhost:9090           # Prometheus
open http://localhost:15672          # RabbitMQ (admin/admin)
```

## Manual Testing

### Create User
```bash
curl -X POST http://localhost:3000/api/users \
  -H "Content-Type: application/json" \
  -d '{"name":"John Doe","email":"john@example.com"}'
```

### Get Users
```bash
curl http://localhost:3000/api/users | jq .
```

### Create Order
```bash
curl -X POST http://localhost:3000/api/orders \
  -H "Content-Type: application/json" \
  -d '{"user_id":1,"items":["laptop","mouse"],"total":999.99}'
```

### Get Orders
```bash
curl http://localhost:3000/api/orders | jq .
```

## Service URLs
- **API Gateway**: http://localhost:3000
- **User Service**: http://localhost:8080
- **Order Service**: http://localhost:8000
- **Notification Service**: http://localhost:8090
- **Prometheus**: http://localhost:9090
- **RabbitMQ Management**: http://localhost:15672

## Troubleshooting

### Check Service Status
```bash
docker-compose ps
```

### View Logs
```bash
# All services
make logs

# Specific service
docker-compose logs -f user-service
```

### Restart Services
```bash
make down && make up
```

### Clean Reset
```bash
make clean  # Removes volumes and containers
make build && make up
```

## Development Workflow

1. **Make code changes** in `services/` directory
2. **Rebuild specific service**:
   ```bash
   docker-compose build user-service
   docker-compose up -d user-service
   ```
3. **Test changes**:
   ```bash
   make test
   ```

## Database Access

### PostgreSQL
```bash
docker-compose exec postgres psql -U postgres -d users
```

### MongoDB
```bash
docker-compose exec mongo mongosh orders
```

### Redis
```bash
docker-compose exec redis redis-cli
```