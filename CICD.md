# CI/CD and Auto-Scaling Guide

## Automated Deployment (GitHub Push)

### Setup GitHub Secrets
```bash
# Add to GitHub repository secrets:
AWS_ACCESS_KEY_ID=<your-access-key>
AWS_SECRET_ACCESS_KEY=<your-secret-key>
```

### Workflow Triggers
- **Push to main**: Production deployment
- **Push to develop**: Staging deployment
- **Pull request**: Build and test only

### Zero-Downtime Updates
```bash
# Manual rolling update
./scripts/rolling-update.sh api-gateway v1.2.3

# Update all services
./scripts/rolling-update.sh all latest
```

## Traffic Spike Handling

### Horizontal Pod Autoscaler (HPA)
```yaml
# Automatically scales 2-20 pods based on:
- CPU: 70% threshold
- Memory: 80% threshold
```

### Manual Scaling
```bash
# Scale specific service immediately
./scripts/scale.sh api-gateway 10

# Scale during traffic spike
kubectl scale deployment/api-gateway --replicas=15 -n microservices
```

### Cluster Autoscaler
```bash
# Deploy cluster autoscaler for node scaling
kubectl apply -f k8s/cluster-autoscaler.yaml

# Nodes auto-scale from 1-10 based on pod demand
```

## Deployment Strategies

### 1. Rolling Updates (Default)
- Zero downtime
- Gradual replacement
- Automatic rollback on failure

### 2. Blue-Green Deployment
```bash
# Create new version
kubectl apply -f k8s-blue/

# Switch traffic
kubectl patch service api-gateway-service -p '{"spec":{"selector":{"version":"blue"}}}'
```

### 3. Canary Deployment
```bash
# Deploy 10% traffic to new version
kubectl apply -f k8s-canary/
```

## Monitoring & Alerts

### Auto-scaling Metrics
```bash
# Check HPA status
kubectl get hpa -n microservices

# View scaling events
kubectl describe hpa api-gateway-hpa -n microservices
```

### Traffic Monitoring
```bash
# Prometheus queries for scaling decisions
rate(http_requests_total[5m])
histogram_quantile(0.95, rate(http_request_duration_seconds_bucket[5m]))
```

## Emergency Procedures

### Immediate Scale-up
```bash
# Emergency scaling (30 seconds)
kubectl scale deployment/api-gateway --replicas=20 -n microservices

# Add more nodes (2-3 minutes)
eksctl scale nodegroup --cluster=microservices --nodes=10 --name=ng-1
```

### Rollback Deployment
```bash
# Rollback to previous version
kubectl rollout undo deployment/api-gateway -n microservices

# Rollback to specific revision
kubectl rollout undo deployment/api-gateway --to-revision=2 -n microservices
```

### Circuit Breaker Pattern
```yaml
# API Gateway rate limiting
windowMs: 15 * 60 * 1000  # 15 minutes
max: 1000                 # requests per window
```

## Performance Optimization

### Resource Requests/Limits
```yaml
resources:
  requests:
    memory: "64Mi"
    cpu: "50m"
  limits:
    memory: "128Mi" 
    cpu: "100m"
```

### Pod Disruption Budgets
```bash
# Ensure minimum availability during updates
kubectl apply -f k8s/pod-disruption-budget.yaml
```

## Cost Optimization

### Vertical Pod Autoscaler (VPA)
```bash
# Install VPA for right-sizing
kubectl apply -f https://github.com/kubernetes/autoscaler/releases/download/vertical-pod-autoscaler-0.13.0/vpa-release-0.13.0-yaml.tar.gz
```

### Spot Instances
```bash
# Use spot instances for cost savings
eksctl create nodegroup --cluster=microservices --spot --instance-types=m5.large,m5.xlarge
```