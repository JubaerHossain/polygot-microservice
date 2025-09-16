#!/bin/bash
set -e

SERVICE=$1
REPLICAS=$2
NAMESPACE="microservices"

if [ -z "$SERVICE" ] || [ -z "$REPLICAS" ]; then
    echo "Usage: $0 <service-name> <replica-count>"
    echo "Example: $0 api-gateway 5"
    exit 1
fi

echo "Scaling $SERVICE to $REPLICAS replicas..."

# Scale deployment
kubectl scale deployment/$SERVICE --replicas=$REPLICAS -n $NAMESPACE

# Wait for scaling to complete
kubectl rollout status deployment/$SERVICE -n $NAMESPACE --timeout=300s

# Show current status
kubectl get pods -l app=$SERVICE -n $NAMESPACE

echo "Scaling completed!"