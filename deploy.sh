#!/bin/bash

# Kubernetes Deployment Script for SDE Backend
# This script automates the deployment process

set -e  # Exit on any error

echo "🚀 Starting Kubernetes Deployment for SDE Backend..."

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check if kubectl is installed
if ! command -v kubectl &> /dev/null; then
    echo "❌ kubectl is not installed. Please install it first."
    exit 1
fi

# Check if Docker is installed
if ! command -v docker &> /dev/null; then
    echo "❌ Docker is not installed. Please install it first."
    exit 1
fi

echo -e "${YELLOW}Step 1: Building Docker Image...${NC}"
docker build -t sde-backend:latest .

# Check if running minikube
if kubectl config current-context | grep -q "minikube"; then
    echo -e "${YELLOW}Detected Minikube - Loading image into Minikube...${NC}"
    minikube image load sde-backend:latest
fi

echo -e "${GREEN}✅ Docker image built successfully${NC}"

echo -e "${YELLOW}Step 2: Creating Persistent Volume Claim...${NC}"
kubectl apply -f k8s/postgres-pvc.yaml

echo -e "${YELLOW}Step 3: Deploying PostgreSQL...${NC}"
kubectl apply -f k8s/postgres-deployment.yaml

echo -e "${YELLOW}Step 4: Waiting for PostgreSQL to be ready...${NC}"
kubectl wait --for=condition=ready pod -l app=postgres --timeout=120s || {
    echo "❌ PostgreSQL failed to start. Check logs with: kubectl logs -l app=postgres"
    exit 1
}

echo -e "${GREEN}✅ PostgreSQL is ready${NC}"

echo -e "${YELLOW}Step 5: Running Database Migration...${NC}"
# Delete old migration job if exists
kubectl delete job prisma-migration --ignore-not-found=true
kubectl apply -f k8s/migration-job.yaml

echo "Waiting for migration to complete..."
kubectl wait --for=condition=complete job/prisma-migration --timeout=120s || {
    echo "❌ Migration failed. Check logs with: kubectl logs job/prisma-migration"
    exit 1
}

echo -e "${GREEN}✅ Database migration completed${NC}"

echo -e "${YELLOW}Step 6: Deploying Backend Application...${NC}"
kubectl apply -f k8s/app-deployment.yaml

echo -e "${YELLOW}Step 7: Waiting for Backend to be ready...${NC}"
kubectl wait --for=condition=ready pod -l app=sde-backend --timeout=120s || {
    echo "❌ Backend failed to start. Check logs with: kubectl logs -l app=sde-backend"
    exit 1
}

echo -e "${GREEN}✅ Backend is ready${NC}"

echo ""
echo -e "${GREEN}🎉 Deployment Completed Successfully!${NC}"
echo ""
echo "To access your application:"
echo ""

# Check if using minikube
if kubectl config current-context | grep -q "minikube"; then
    echo "  Run: minikube service sde-backend --url"
else
    echo "  Run: kubectl get services sde-backend"
fi

echo ""
echo "Useful commands:"
echo "  - View all resources: kubectl get all"
echo "  - View logs: kubectl logs -l app=sde-backend -f"
echo "  - Test health: curl <your-url>/health"
echo ""
