# Deployment Guide

## Local Development

### Prerequisites
```bash
docker --version          # >= 20.10
docker-compose --version  # >= 2.0
make --version            # Any version
```

### Quick Start
```bash
# Clone and navigate
cd micro-service

# Start all services
make build && make up

# Verify deployment
curl http://localhost:3000/health
```

### Testing Locally
```bash
# Create user
curl -X POST http://localhost:3000/api/users \
  -H "Content-Type: application/json" \
  -d '{"name":"John","email":"john@test.com"}'

# Create order (triggers notification)
curl -X POST http://localhost:3000/api/orders \
  -H "Content-Type: application/json" \
  -d '{"user_id":1,"items":["laptop"],"total":999.99}'

# Check logs for notification processing
docker-compose logs notification-service
```

### Local URLs
- API Gateway: http://localhost:3000
- Prometheus: http://localhost:9090
- RabbitMQ: http://localhost:15672 (guest/guest)

---

## AWS Deployment

### EKS Setup
```bash
# Install AWS CLI and eksctl
aws configure
eksctl create cluster --name microservices --region us-west-2 --nodes 3

# Configure kubectl
aws eks update-kubeconfig --region us-west-2 --name microservices
```

### Build and Push Images
```bash
# Create ECR repositories
aws ecr create-repository --repository-name api-gateway
aws ecr create-repository --repository-name user-service
aws ecr create-repository --repository-name order-service
aws ecr create-repository --repository-name notification-service

# Get login token
aws ecr get-login-password --region us-west-2 | docker login --username AWS --password-stdin <account-id>.dkr.ecr.us-west-2.amazonaws.com

# Build and push
docker build -t <account-id>.dkr.ecr.us-west-2.amazonaws.com/api-gateway:latest ./services/api-gateway
docker push <account-id>.dkr.ecr.us-west-2.amazonaws.com/api-gateway:latest

# Repeat for other services
```

### Deploy to EKS
```bash
# Update image references in k8s/*.yaml files
sed -i 's|api-gateway:latest|<account-id>.dkr.ecr.us-west-2.amazonaws.com/api-gateway:latest|g' k8s/api-gateway-deployment.yaml

# Deploy
kubectl apply -f k8s/
kubectl get pods -n microservices
```

### AWS Services Integration
```bash
# RDS for PostgreSQL
aws rds create-db-instance \
  --db-instance-identifier microservices-postgres \
  --db-instance-class db.t3.micro \
  --engine postgres \
  --master-username postgres \
  --master-user-password <password> \
  --allocated-storage 20

# DocumentDB for MongoDB
aws docdb create-db-cluster \
  --db-cluster-identifier microservices-docdb \
  --engine docdb \
  --master-username admin \
  --master-user-password <password>

# ElastiCache for Redis
aws elasticache create-cache-cluster \
  --cache-cluster-id microservices-redis \
  --cache-node-type cache.t3.micro \
  --engine redis \
  --num-cache-nodes 1

# Amazon MQ for RabbitMQ
aws mq create-broker \
  --broker-name microservices-rabbitmq \
  --broker-instance-type mq.t3.micro \
  --engine-type RabbitMQ \
  --users Username=admin,Password=<password>
```

---

## Google Cloud Deployment

### GKE Setup
```bash
# Install gcloud CLI
gcloud auth login
gcloud config set project <project-id>

# Create GKE cluster
gcloud container clusters create microservices \
  --zone us-central1-a \
  --num-nodes 3 \
  --enable-autoscaling \
  --min-nodes 1 \
  --max-nodes 10

# Get credentials
gcloud container clusters get-credentials microservices --zone us-central1-a
```

### Build and Push Images
```bash
# Configure Docker for GCR
gcloud auth configure-docker

# Build and push
docker build -t gcr.io/<project-id>/api-gateway:latest ./services/api-gateway
docker push gcr.io/<project-id>/api-gateway:latest

# Repeat for other services
```

### Deploy to GKE
```bash
# Update image references
sed -i 's|api-gateway:latest|gcr.io/<project-id>/api-gateway:latest|g' k8s/api-gateway-deployment.yaml

# Deploy
kubectl apply -f k8s/
kubectl get services -n microservices
```

### GCP Services Integration
```bash
# Cloud SQL for PostgreSQL
gcloud sql instances create microservices-postgres \
  --database-version POSTGRES_14 \
  --tier db-f1-micro \
  --region us-central1

# Firestore for MongoDB alternative
gcloud firestore databases create --region=us-central1

# Memorystore for Redis
gcloud redis instances create microservices-redis \
  --size=1 \
  --region=us-central1 \
  --redis-version=redis_6_x

# Cloud Pub/Sub for messaging
gcloud pubsub topics create order-notifications
gcloud pubsub subscriptions create notification-sub --topic order-notifications
```

---

## Production Considerations

### Security
```bash
# Network policies
kubectl apply -f - <<EOF
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: deny-all
  namespace: microservices
spec:
  podSelector: {}
  policyTypes:
  - Ingress
  - Egress
EOF
```

### Monitoring
```bash
# Install Prometheus Operator
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm install prometheus prometheus-community/kube-prometheus-stack -n monitoring --create-namespace
```

### Backup Strategy
```bash
# Database backups
kubectl create cronjob postgres-backup --image=postgres:15 --schedule="0 2 * * *" -- pg_dump

# Persistent volume snapshots
kubectl apply -f - <<EOF
apiVersion: snapshot.storage.k8s.io/v1
kind: VolumeSnapshot
metadata:
  name: postgres-snapshot
spec:
  source:
    persistentVolumeClaimName: postgres-pvc
EOF
```

### Scaling
```bash
# Vertical Pod Autoscaler
kubectl apply -f - <<EOF
apiVersion: autoscaling.k8s.io/v1
kind: VerticalPodAutoscaler
metadata:
  name: api-gateway-vpa
spec:
  targetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: api-gateway
  updatePolicy:
    updateMode: "Auto"
EOF
```

---

## Troubleshooting

### Common Issues
```bash
# Check pod status
kubectl get pods -n microservices

# View logs
kubectl logs -f deployment/api-gateway -n microservices

# Debug networking
kubectl exec -it <pod-name> -n microservices -- nslookup user-service

# Resource usage
kubectl top pods -n microservices
```

### Health Checks
```bash
# Service health
curl http://<external-ip>/health

# Database connectivity
kubectl exec -it <user-service-pod> -- nc -zv postgres 5432

# Message queue
kubectl port-forward svc/rabbitmq 15672:15672
```