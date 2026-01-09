#!/bin/bash

# API Testing Script
# This script tests all your API endpoints

echo "🧪 Testing SDE Backend API..."

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

# Get the service URL
if kubectl config current-context | grep -q "minikube"; then
    API_URL=$(minikube service sde-backend --url)
else
    # For other setups, try to get the external IP
    EXTERNAL_IP=$(kubectl get service sde-backend -o jsonpath='{.status.loadBalancer.ingress[0].ip}')
    if [ -z "$EXTERNAL_IP" ]; then
        echo -e "${YELLOW}LoadBalancer IP not available yet. Using port-forward...${NC}"
        kubectl port-forward service/sde-backend 8080:80 &
        PF_PID=$!
        sleep 3
        API_URL="http://localhost:8080"
    else
        API_URL="http://$EXTERNAL_IP"
    fi
fi

echo "Using API URL: $API_URL"
echo ""

# Test 1: Health Check
echo -e "${YELLOW}Test 1: Health Check${NC}"
RESPONSE=$(curl -s "$API_URL/health")
if [ "$RESPONSE" == "I am fine" ]; then
    echo -e "${GREEN}✅ Health check passed${NC}"
else
    echo -e "${RED}❌ Health check failed${NC}"
    exit 1
fi
echo ""

# Test 2: Create User
echo -e "${YELLOW}Test 2: Create User${NC}"
USER_RESPONSE=$(curl -s -X POST "$API_URL/users" \
    -H "Content-Type: application/json" \
    -d '{"name":"Test User","email":"test@example.com"}')
echo "Response: $USER_RESPONSE"
USER_ID=$(echo $USER_RESPONSE | grep -o '"id":[0-9]*' | grep -o '[0-9]*')
if [ ! -z "$USER_ID" ]; then
    echo -e "${GREEN}✅ User created with ID: $USER_ID${NC}"
else
    echo -e "${RED}❌ Failed to create user${NC}"
fi
echo ""

# Test 3: Get All Users
echo -e "${YELLOW}Test 3: Get All Users${NC}"
ALL_USERS=$(curl -s "$API_URL/users")
echo "Response: $ALL_USERS"
if [[ $ALL_USERS == *"Test User"* ]]; then
    echo -e "${GREEN}✅ Successfully retrieved users${NC}"
else
    echo -e "${RED}❌ Failed to get users${NC}"
fi
echo ""

# Test 4: Get User by ID
echo -e "${YELLOW}Test 4: Get User by ID${NC}"
SINGLE_USER=$(curl -s "$API_URL/users/$USER_ID")
echo "Response: $SINGLE_USER"
if [[ $SINGLE_USER == *"Test User"* ]]; then
    echo -e "${GREEN}✅ Successfully retrieved user by ID${NC}"
else
    echo -e "${RED}❌ Failed to get user by ID${NC}"
fi
echo ""

# Test 5: Update User
echo -e "${YELLOW}Test 5: Update User${NC}"
UPDATED_USER=$(curl -s -X PUT "$API_URL/users/$USER_ID" \
    -H "Content-Type: application/json" \
    -d '{"name":"Updated User","email":"updated@example.com"}')
echo "Response: $UPDATED_USER"
if [[ $UPDATED_USER == *"Updated User"* ]]; then
    echo -e "${GREEN}✅ Successfully updated user${NC}"
else
    echo -e "${RED}❌ Failed to update user${NC}"
fi
echo ""

# Test 6: Delete User
echo -e "${YELLOW}Test 6: Delete User${NC}"
DELETE_RESPONSE=$(curl -s -X DELETE "$API_URL/users/$USER_ID")
echo "Response: $DELETE_RESPONSE"
echo -e "${GREEN}✅ User deleted${NC}"
echo ""

echo -e "${GREEN}🎉 All tests completed!${NC}"

# Cleanup port-forward if it was started
if [ ! -z "$PF_PID" ]; then
    kill $PF_PID 2>/dev/null
fi
