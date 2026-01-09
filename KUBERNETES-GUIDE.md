# Kubernetes Deployment Guide for SDE Backend

## Overview
This guide will help you understand and deploy your Express.js + PostgreSQL application to Kubernetes.

## What is Kubernetes?
Kubernetes (K8s) is an orchestration platform that automates deployment, scaling, and management of containerized applications.

### Key Concepts:
- **Pod**: Smallest deployable unit (one or more containers)
- **Deployment**: Manages replicas of your application
- **Service**: Exposes your application (networking)
- **PersistentVolumeClaim**: Storage for your database
- **Job**: One-time tasks (like database migrations)

---

## Architecture

```
┌─────────────────────────────────────────┐
│          LoadBalancer Service           │
│         (External Access)               │
└────────────────┬────────────────────────┘
                 │
        ┌────────▼─────────┐
        │  Backend Service │
        │   (Port 80)      │
        └────────┬─────────┘
                 │
    ┌────────────┴────────────┐
    │                         │
┌───▼───────┐         ┌───────▼───┐
│  Backend  │         │  Backend  │
│  Pod 1    │         │  Pod 2    │
│ (Port 3000)│        │(Port 3000)│
└───┬───────┘         └───────┬───┘
    │                         │
    └────────────┬────────────┘
                 │
        ┌────────▼─────────┐
        │ PostgreSQL Svc   │
        │   (Port 5432)    │
        └────────┬─────────┘
                 │
          ┌──────▼──────┐
          │  PostgreSQL │
          │     Pod     │
          └──────┬──────┘
                 │
          ┌──────▼──────┐
          │  Persistent │
          │   Volume    │
          └─────────────┘
```

---

## Prerequisites

1. **Docker** - To build container images
2. **Kubernetes Cluster** - One of these options:
   - **Minikube** (local development)
   - **Docker Desktop** (has built-in Kubernetes)
   - **Kind** (Kubernetes in Docker)
   - **Cloud providers** (AWS EKS, GCP GKE, Azure AKS)

3. **kubectl** - Kubernetes command-line tool

---

## Step-by-Step Deployment

### Step 1: Install Prerequisites

#### Install kubectl (macOS)
```bash
brew install kubectl
```

#### Install Minikube (for local testing)
```bash
brew install minikube
minikube start
```

Or enable Kubernetes in Docker Desktop:
- Docker Desktop → Preferences → Kubernetes → Enable Kubernetes

---

### Step 2: Fix Your Dockerfile

Your current Dockerfile has an issue - it references `npm run build` but you don't have a build script. Let me fix that:

**Option A: Update package.json to add build script**
```json
"scripts": {
  "dev": "tsx src/index.ts",
  "build": "tsc",
  "start": "node dist/index.js"
}
```

**Option B: Use tsx directly (simpler for learning)**
```dockerfile
# Updated Dockerfile
FROM node:20-slim
WORKDIR /app

# Install dependencies
COPY package*.json ./
RUN npm install

# Copy Prisma schema & generate client
COPY prisma ./prisma
COPY prisma.config.ts ./
RUN npx prisma generate

# Copy generated SDK
COPY generated ./generated

# Copy app source
COPY src ./src
COPY tsconfig.json ./

# Don't build, just run with tsx
EXPOSE 3000
CMD ["npx", "tsx", "src/index.ts"]
```

---

### Step 3: Build Docker Image

```bash
# Build the Docker image
docker build -t sde-backend:latest .

# For Minikube, load image into Minikube's Docker daemon
minikube image load sde-backend:latest

# Or if using Minikube's Docker directly
eval $(minikube docker-env)
docker build -t sde-backend:latest .
```

---

### Step 4: Deploy to Kubernetes

```bash
# Apply all configurations in order

# 1. Create persistent storage for PostgreSQL
kubectl apply -f k8s/postgres-pvc.yaml

# 2. Deploy PostgreSQL database
kubectl apply -f k8s/postgres-deployment.yaml

# 3. Wait for PostgreSQL to be ready
kubectl wait --for=condition=ready pod -l app=postgres --timeout=120s

# 4. Run database migration
kubectl apply -f k8s/migration-job.yaml

# 5. Wait for migration to complete
kubectl wait --for=condition=complete job/prisma-migration --timeout=120s

# 6. Deploy your backend application
kubectl apply -f k8s/app-deployment.yaml
```

---

### Step 5: Verify Deployment

```bash
# Check all resources
kubectl get all

# Check pods status
kubectl get pods

# Check services
kubectl get services

# View logs of your backend
kubectl logs -l app=sde-backend -f

# View PostgreSQL logs
kubectl logs -l app=postgres
```

---

### Step 6: Access Your Application

#### For Minikube:
```bash
# Get the URL to access your service
minikube service sde-backend --url

# This will give you something like: http://192.168.49.2:30080
```

#### For Docker Desktop:
```bash
# Your app will be available at:
# http://localhost (if LoadBalancer works)
# or check with:
kubectl get services
```

#### Test your API:
```bash
# Health check
curl http://<your-k8s-url>/health

# Create a user
curl -X POST http://<your-k8s-url>/users \
  -H "Content-Type: application/json" \
  -d '{"name":"John Doe","email":"john@example.com"}'

# Get all users
curl http://<your-k8s-url>/users

# Get specific user
curl http://<your-k8s-url>/users/1

# Update user
curl -X PUT http://<your-k8s-url>/users/1 \
  -H "Content-Type: application/json" \
  -d '{"name":"Jane Doe","email":"jane@example.com"}'

# Delete user
curl -X DELETE http://<your-k8s-url>/users/1
```

---

## Useful Kubernetes Commands

### Viewing Resources
```bash
# Get all resources
kubectl get all

# Get pods with more details
kubectl get pods -o wide

# Describe a pod (detailed info)
kubectl describe pod <pod-name>

# View logs
kubectl logs <pod-name>
kubectl logs -f <pod-name>  # Follow logs

# Get logs from all backend pods
kubectl logs -l app=sde-backend --all-containers=true
```

### Debugging
```bash
# Execute commands inside a pod
kubectl exec -it <pod-name> -- /bin/bash

# Port forward to access pod directly
kubectl port-forward pod/<pod-name> 3000:3000

# Check events
kubectl get events --sort-by=.metadata.creationTimestamp
```

### Scaling
```bash
# Scale your backend to 3 replicas
kubectl scale deployment sde-backend --replicas=3

# Check deployment status
kubectl rollout status deployment/sde-backend
```

### Updates
```bash
# After rebuilding your Docker image
kubectl rollout restart deployment/sde-backend

# View rollout history
kubectl rollout history deployment/sde-backend

# Rollback to previous version
kubectl rollout undo deployment/sde-backend
```

### Cleanup
```bash
# Delete specific resources
kubectl delete -f k8s/app-deployment.yaml

# Delete all resources
kubectl delete -f k8s/

# Or delete by label
kubectl delete all -l app=sde-backend
```

---

## Production Best Practices

### 1. **Use Secrets for Sensitive Data**

Create a secret for database credentials:
```bash
kubectl create secret generic db-credentials \
  --from-literal=username=appuser \
  --from-literal=password=secret
```

Update deployment to use secrets:
```yaml
env:
- name: POSTGRES_PASSWORD
  valueFrom:
    secretKeyRef:
      name: db-credentials
      key: password
```

### 2. **Use ConfigMaps for Configuration**
```bash
kubectl create configmap app-config \
  --from-literal=NODE_ENV=production
```

### 3. **Set Resource Limits**
```yaml
resources:
  requests:
    memory: "128Mi"
    cpu: "100m"
  limits:
    memory: "256Mi"
    cpu: "500m"
```

### 4. **Use Namespaces**
```bash
kubectl create namespace production
kubectl apply -f k8s/ -n production
```

### 5. **Implement Health Checks** (Already done!)
- livenessProbe: Restarts unhealthy pods
- readinessProbe: Doesn't send traffic to unready pods

### 6. **Use Ingress for Routing** (Advanced)
```yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: sde-backend-ingress
spec:
  rules:
  - host: api.yourdomain.com
    http:
      paths:
      - path: /
        pathType: Prefix
        backend:
          service:
            name: sde-backend
            port:
              number: 80
```

---

## Deploying to Cloud Providers

### AWS EKS (Elastic Kubernetes Service)
```bash
# Install eksctl
brew install eksctl

# Create cluster
eksctl create cluster --name my-cluster --region us-west-2

# Update kubeconfig
aws eks update-kubeconfig --region us-west-2 --name my-cluster

# Deploy
kubectl apply -f k8s/
```

### Google GKE (Google Kubernetes Engine)
```bash
# Install gcloud CLI
brew install --cask google-cloud-sdk

# Create cluster
gcloud container clusters create my-cluster --num-nodes=3

# Get credentials
gcloud container clusters get-credentials my-cluster

# Deploy
kubectl apply -f k8s/
```

### Azure AKS (Azure Kubernetes Service)
```bash
# Install Azure CLI
brew install azure-cli

# Create resource group
az group create --name myResourceGroup --location eastus

# Create cluster
az aks create --resource-group myResourceGroup --name myAKSCluster

# Get credentials
az aks get-credentials --resource-group myResourceGroup --name myAKSCluster

# Deploy
kubectl apply -f k8s/
```

---

## Monitoring & Observability

### Basic Monitoring
```bash
# Watch pods in real-time
kubectl get pods -w

# Top command (requires metrics-server)
kubectl top nodes
kubectl top pods
```

### Install Metrics Server (for Minikube)
```bash
minikube addons enable metrics-server
```

---

## Troubleshooting Common Issues

### Pod is in CrashLoopBackOff
```bash
kubectl logs <pod-name>
kubectl describe pod <pod-name>
```

### ImagePullBackOff
- Image name is wrong
- Image not available in the cluster (for local images, use `minikube image load`)

### Database Connection Errors
- Check if PostgreSQL pod is running
- Verify DATABASE_URL environment variable
- Ensure service names match (use `postgres` as hostname)

### Service Not Accessible
```bash
# Check service endpoints
kubectl get endpoints

# Port forward for testing
kubectl port-forward service/sde-backend 8080:80
```

---

## Next Steps

1. **Learn Helm**: Package manager for Kubernetes
2. **CI/CD**: Automate deployments with GitHub Actions, GitLab CI, etc.
3. **Monitoring**: Set up Prometheus & Grafana
4. **Logging**: Use ELK stack or Loki
5. **Service Mesh**: Explore Istio or Linkerd

---

## Summary

You've learned:
- ✅ What Kubernetes is and key concepts
- ✅ How to containerize your application
- ✅ How to deploy a multi-container application (app + database)
- ✅ How to manage deployments, services, and storage
- ✅ How to debug and monitor your application
- ✅ Production best practices

Keep experimenting and building! 🚀
