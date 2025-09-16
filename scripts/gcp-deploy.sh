#!/bin/bash
set -e

# GCP Deployment Script
PROJECT_ID=${GCP_PROJECT_ID:-$(gcloud config get-value project)}
ZONE=${GCP_ZONE:-us-central1-a}
CLUSTER_NAME=${CLUSTER_NAME:-microservices}

echo "Deploying to Google Cloud GKE..."

# Create GKE cluster if not exists
if ! gcloud container clusters describe $CLUSTER_NAME --zone $ZONE >/dev/null 2>&1; then
    echo "Creating GKE cluster..."
    gcloud container clusters create $CLUSTER_NAME \
        --zone $ZONE \
        --num-nodes 3 \
        --enable-autoscaling \
        --min-nodes 1 \
        --max-nodes 10
fi

# Get credentials
gcloud container clusters get-credentials $CLUSTER_NAME --zone $ZONE

# Configure Docker for GCR
gcloud auth configure-docker

# Build and push images
for service in api-gateway user-service order-service notification-service; do
    echo "Building $service..."
    docker build -t gcr.io/$PROJECT_ID/$service:latest ./services/$service
    docker push gcr.io/$PROJECT_ID/$service:latest
done

# Update Kubernetes manifests
sed -i "s|api-gateway:latest|gcr.io/$PROJECT_ID/api-gateway:latest|g" k8s/api-gateway-deployment.yaml

# Deploy to Kubernetes
kubectl apply -f k8s/

echo "Deployment complete! Check status with: kubectl get pods -n microservices"