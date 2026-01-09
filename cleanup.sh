#!/bin/bash

# Kubernetes Cleanup Script
# This script removes all deployed resources

echo "🧹 Cleaning up Kubernetes resources..."

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
NC='\033[0m'

echo -e "${RED}Warning: This will delete all deployed resources!${NC}"
read -p "Are you sure? (y/N) " -n 1 -r
echo

if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo "Deleting backend application..."
    kubectl delete -f k8s/app-deployment.yaml --ignore-not-found=true
    
    echo "Deleting migration job..."
    kubectl delete -f k8s/migration-job.yaml --ignore-not-found=true
    
    echo "Deleting PostgreSQL..."
    kubectl delete -f k8s/postgres-deployment.yaml --ignore-not-found=true
    
    echo "Deleting Persistent Volume Claim..."
    kubectl delete -f k8s/postgres-pvc.yaml --ignore-not-found=true
    
    echo -e "${GREEN}✅ Cleanup completed!${NC}"
else
    echo "Cleanup cancelled."
fi
