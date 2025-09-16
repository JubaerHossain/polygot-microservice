#!/bin/bash
set -e

# AWS Deployment Script
REGION=${AWS_REGION:-us-west-2}
CLUSTER_NAME=${CLUSTER_NAME:-microservices}
ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)

echo "Deploying to AWS EKS..."

# Create EKS cluster if not exists
if ! eksctl get cluster --name $CLUSTER_NAME --region $REGION >/dev/null 2>&1; then
    echo "Creating EKS cluster..."
    eksctl create cluster --name $CLUSTER_NAME --region $REGION --nodes 3
fi

# Update kubeconfig
aws eks update-kubeconfig --region $REGION --name $CLUSTER_NAME

# Create ECR repositories
for service in api-gateway user-service order-service notification-service; do
    aws ecr describe-repositories --repository-names $service --region $REGION >/dev/null 2>&1 || \
    aws ecr create-repository --repository-name $service --region $REGION
done

# Login to ECR
aws ecr get-login-password --region $REGION | docker login --username AWS --password-stdin $ACCOUNT_ID.dkr.ecr.$REGION.amazonaws.com

# Build and push images
for service in api-gateway user-service order-service notification-service; do
    echo "Building $service..."
    docker build -t $ACCOUNT_ID.dkr.ecr.$REGION.amazonaws.com/$service:latest ./services/$service
    docker push $ACCOUNT_ID.dkr.ecr.$REGION.amazonaws.com/$service:latest
done

# Update Kubernetes manifests
sed -i "s|api-gateway:latest|$ACCOUNT_ID.dkr.ecr.$REGION.amazonaws.com/api-gateway:latest|g" k8s/api-gateway-deployment.yaml

# Deploy to Kubernetes
kubectl apply -f k8s/

echo "Deployment complete! Check status with: kubectl get pods -n microservices"