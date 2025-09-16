#!/bin/bash
set -e

SERVICE=${1:-"all"}
IMAGE_TAG=${2:-"latest"}
NAMESPACE="microservices"

echo "Performing rolling update for $SERVICE with tag $IMAGE_TAG"

update_service() {
    local service=$1
    echo "Updating $service..."
    
    # Update deployment image
    kubectl set image deployment/$service $service=$ECR_REGISTRY/$service:$IMAGE_TAG -n $NAMESPACE
    
    # Wait for rollout to complete
    kubectl rollout status deployment/$service -n $NAMESPACE --timeout=300s
    
    # Verify deployment
    kubectl get pods -l app=$service -n $NAMESPACE
}

if [ "$SERVICE" = "all" ]; then
    for service in api-gateway user-service order-service notification-service; do
        update_service $service
    done
else
    update_service $SERVICE
fi

echo "Rolling update completed successfully!"