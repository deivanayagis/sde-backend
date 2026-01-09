#!/bin/bash

# Diagnostic Script for Kubernetes Deployment
# Collects information to help troubleshoot issues

echo "🔍 SDE Backend - Kubernetes Diagnostics"
echo "========================================"
echo ""

# Colors
YELLOW='\033[1;33m'
GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m'

# Check if kubectl is available
if ! command -v kubectl &> /dev/null; then
    echo -e "${RED}❌ kubectl not found${NC}"
    exit 1
fi

echo -e "${YELLOW}=== Kubernetes Context ===${NC}"
kubectl config current-context
echo ""

echo -e "${YELLOW}=== All Resources ===${NC}"
kubectl get all
echo ""

echo -e "${YELLOW}=== Pod Details ===${NC}"
kubectl get pods -o wide
echo ""

echo -e "${YELLOW}=== Service Details ===${NC}"
kubectl get services -o wide
echo ""

echo -e "${YELLOW}=== PVC Status ===${NC}"
kubectl get pvc
echo ""

echo -e "${YELLOW}=== Service Endpoints ===${NC}"
kubectl get endpoints
echo ""

echo -e "${YELLOW}=== Recent Events (Last 20) ===${NC}"
kubectl get events --sort-by=.metadata.creationTimestamp | tail -20
echo ""

# Check backend pods
BACKEND_PODS=$(kubectl get pods -l app=sde-backend -o jsonpath='{.items[*].metadata.name}')
if [ -z "$BACKEND_PODS" ]; then
    echo -e "${RED}❌ No backend pods found${NC}"
else
    echo -e "${GREEN}✅ Backend pods: $BACKEND_PODS${NC}"
    for pod in $BACKEND_PODS; do
        echo ""
        echo -e "${YELLOW}=== Backend Pod: $pod ===${NC}"
        echo "Status:"
        kubectl get pod $pod
        echo ""
        echo "Last 20 log lines:"
        kubectl logs $pod --tail=20 2>&1 || echo "No logs available"
    done
fi
echo ""

# Check database pods
DB_PODS=$(kubectl get pods -l app=postgres -o jsonpath='{.items[*].metadata.name}')
if [ -z "$DB_PODS" ]; then
    echo -e "${RED}❌ No database pods found${NC}"
else
    echo -e "${GREEN}✅ Database pods: $DB_PODS${NC}"
    for pod in $DB_PODS; do
        echo ""
        echo -e "${YELLOW}=== Database Pod: $pod ===${NC}"
        echo "Status:"
        kubectl get pod $pod
        echo ""
        echo "Last 20 log lines:"
        kubectl logs $pod --tail=20 2>&1 || echo "No logs available"
    done
fi
echo ""

# Check migration job
echo -e "${YELLOW}=== Migration Job Status ===${NC}"
kubectl get job prisma-migration 2>/dev/null || echo "No migration job found"
MIGRATION_POD=$(kubectl get pods -l job-name=prisma-migration -o jsonpath='{.items[0].metadata.name}' 2>/dev/null)
if [ ! -z "$MIGRATION_POD" ]; then
    echo ""
    echo "Migration logs:"
    kubectl logs $MIGRATION_POD 2>&1 || echo "No logs available"
fi
echo ""

# Check for common issues
echo -e "${YELLOW}=== Diagnostic Checks ===${NC}"

# Check 1: ImagePullBackOff
if kubectl get pods 2>/dev/null | grep -q "ImagePullBackOff"; then
    echo -e "${RED}⚠️  Found ImagePullBackOff - Image not available in cluster${NC}"
    echo "   Fix: Run 'minikube image load sde-backend:latest' (for Minikube)"
fi

# Check 2: CrashLoopBackOff
if kubectl get pods 2>/dev/null | grep -q "CrashLoopBackOff"; then
    echo -e "${RED}⚠️  Found CrashLoopBackOff - Pod is crashing${NC}"
    echo "   Fix: Check logs above for error messages"
fi

# Check 3: Pending pods
if kubectl get pods 2>/dev/null | grep -q "Pending"; then
    echo -e "${RED}⚠️  Found Pending pods - Can't be scheduled${NC}"
    echo "   Fix: Check PVC status or node resources"
fi

# Check 4: Not ready pods
NOT_READY=$(kubectl get pods 2>/dev/null | grep "0/" | wc -l)
if [ "$NOT_READY" -gt 0 ]; then
    echo -e "${RED}⚠️  Found $NOT_READY pods not ready${NC}"
    echo "   Fix: Wait or check pod logs for issues"
fi

# Check 5: Service endpoints
BACKEND_ENDPOINTS=$(kubectl get endpoints sde-backend -o jsonpath='{.subsets[*].addresses[*].ip}' 2>/dev/null)
if [ -z "$BACKEND_ENDPOINTS" ]; then
    echo -e "${RED}⚠️  Backend service has no endpoints${NC}"
    echo "   Fix: Ensure backend pods are running and ready"
else
    echo -e "${GREEN}✅ Backend service endpoints: $BACKEND_ENDPOINTS${NC}"
fi

DB_ENDPOINTS=$(kubectl get endpoints postgres -o jsonpath='{.subsets[*].addresses[*].ip}' 2>/dev/null)
if [ -z "$DB_ENDPOINTS" ]; then
    echo -e "${RED}⚠️  Database service has no endpoints${NC}"
    echo "   Fix: Ensure postgres pod is running and ready"
else
    echo -e "${GREEN}✅ Database service endpoints: $DB_ENDPOINTS${NC}"
fi

echo ""
echo -e "${YELLOW}=== Configuration Summary ===${NC}"

# Check backend deployment config
echo "Backend environment variables:"
kubectl get deployment sde-backend -o jsonpath='{.spec.template.spec.containers[0].env[*].name}' 2>/dev/null || echo "Deployment not found"
echo ""

# Check image
echo "Backend image:"
kubectl get deployment sde-backend -o jsonpath='{.spec.template.spec.containers[0].image}' 2>/dev/null || echo "Deployment not found"
echo ""

echo ""
echo -e "${GREEN}=== Diagnosis Complete ===${NC}"
echo ""
echo "Next steps:"
echo "1. Review the output above for errors"
echo "2. Check logs for specific error messages"
echo "3. See TROUBLESHOOTING.md for common fixes"
echo "4. Run './cleanup.sh' and './deploy.sh' to start fresh"
echo ""
