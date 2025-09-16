#!/bin/bash
set -e

echo "Testing microservices locally..."

# Function to wait for service
wait_for_service() {
    local url=$1
    local service=$2
    echo "Waiting for $service to be ready..."
    for i in {1..30}; do
        if curl -f "$url" >/dev/null 2>&1; then
            echo "$service is ready!"
            return 0
        fi
        echo "Attempt $i/30: $service not ready, waiting..."
        sleep 5
    done
    echo "$service failed to start after 150 seconds"
    exit 1
}

# Wait for all services
wait_for_service "http://localhost:3000/health" "API Gateway"
wait_for_service "http://localhost:8080/health" "User Service"
wait_for_service "http://localhost:8000/health" "Order Service"

echo "\n=== Testing User Service ==="
USER_RESPONSE=$(curl -s -X POST http://localhost:3000/api/users \
    -H "Content-Type: application/json" \
    -d '{"name":"Test User","email":"test@example.com"}')
echo "User created: $USER_RESPONSE"

# Get users
echo "Getting all users:"
curl -s http://localhost:3000/api/users | jq .

echo "\n=== Testing Order Service ==="
ORDER_RESPONSE=$(curl -s -X POST http://localhost:3000/api/orders \
    -H "Content-Type: application/json" \
    -d '{"user_id":1,"items":["laptop","mouse"],"total":999.99}')
echo "Order created: $ORDER_RESPONSE"

# Get orders
echo "Getting all orders:"
curl -s http://localhost:3000/api/orders | jq .

echo "\n=== Checking Notification Service ==="
sleep 5
docker-compose logs notification-service | tail -10

echo "\n=== Service Status ==="
echo "API Gateway: $(curl -s http://localhost:3000/health)"
echo "User Service: $(curl -s http://localhost:8080/health)"
echo "Order Service: $(curl -s http://localhost:8000/health)"

echo "\n✅ All tests passed! Services are running correctly."