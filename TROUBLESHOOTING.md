# Troubleshooting Guide

Common issues and how to fix them when deploying to Kubernetes.

---

## 🔍 General Debugging Commands

```bash
# Check all resources
kubectl get all

# Check pod status
kubectl get pods

# Describe pod (shows events and errors)
kubectl describe pod <pod-name>

# View logs
kubectl logs <pod-name>

# Follow logs in real-time
kubectl logs -f <pod-name>

# Get events (sorted by time)
kubectl get events --sort-by=.metadata.creationTimestamp

# Execute command in pod
kubectl exec -it <pod-name> -- /bin/bash
```

---

## ❌ Common Issues

### 1. ImagePullBackOff Error

**Symptom:**
```
NAME                          READY   STATUS             RESTARTS   AGE
sde-backend-xxx               0/1     ImagePullBackOff   0          1m
```

**Cause:** Kubernetes can't find the Docker image.

**Solutions:**

**For Minikube:**
```bash
# Option 1: Load image into Minikube
minikube image load sde-backend:latest

# Option 2: Use Minikube's Docker daemon
eval $(minikube docker-env)
docker build -t sde-backend:latest .

# Option 3: Add to deployment yaml
imagePullPolicy: IfNotPresent  # or Never
```

**For Docker Desktop:**
```bash
# Ensure image exists
docker images | grep sde-backend

# Rebuild if missing
docker build -t sde-backend:latest .
```

**For Cloud (AWS/GCP/Azure):**
```bash
# Push to container registry
docker tag sde-backend:latest <registry>/sde-backend:latest
docker push <registry>/sde-backend:latest

# Update deployment to use registry image
```

---

### 2. CrashLoopBackOff

**Symptom:**
```
NAME                          READY   STATUS              RESTARTS   AGE
sde-backend-xxx               0/1     CrashLoopBackOff    5          3m
```

**Cause:** Pod keeps crashing after starting.

**Debugging:**
```bash
# Check logs
kubectl logs <pod-name>

# If pod already restarted, check previous logs
kubectl logs <pod-name> --previous

# Describe pod for events
kubectl describe pod <pod-name>
```

**Common Causes & Fixes:**

**A. Database Connection Failed**
```bash
# Check if DATABASE_URL is correct
kubectl describe deployment sde-backend | grep -A 5 Environment

# Should be: postgresql://appuser:secret@postgres:5432/appdb
#                                        ^^^^^^^^
#                                        Service name, not localhost!

# Check if PostgreSQL is running
kubectl get pods -l app=postgres
kubectl logs -l app=postgres
```

**B. Missing Environment Variables**
```bash
# Add to app-deployment.yaml
env:
- name: DATABASE_URL
  value: "postgresql://appuser:secret@postgres:5432/appdb"
- name: NODE_ENV
  value: "production"
```

**C. Build Error**
```bash
# Check if build script exists in package.json
# Should have:
"scripts": {
  "build": "tsc",
  "start": "node dist/index.js"
}
```

**D. Port Already in Use**
```bash
# Ensure app listens on correct port
# In src/index.ts:
app.listen(3000, () => console.log('Server running on 3000'));
```

---

### 3. Pending State (Pod Stuck)

**Symptom:**
```
NAME                          READY   STATUS    RESTARTS   AGE
postgres-xxx                  0/1     Pending   0          5m
```

**Cause:** Can't schedule pod (usually storage issue).

**Debugging:**
```bash
kubectl describe pod <pod-name>
# Look for events like:
# "FailedScheduling: persistentvolumeclaim not found"
```

**Solutions:**

**A. PVC Not Created**
```bash
# Check PVC
kubectl get pvc

# If missing, create it
kubectl apply -f k8s/postgres-pvc.yaml
```

**B. Insufficient Resources**
```bash
# Check node resources
kubectl describe nodes

# If low on storage/memory, reduce requests or add nodes
```

**C. Storage Class Issue**
```bash
# Check if storage class exists
kubectl get storageclass

# For Minikube, use standard
# Add to postgres-pvc.yaml:
storageClassName: standard
```

---

### 4. Can't Connect to Service

**Symptom:**
```bash
curl: (7) Failed to connect to <url>
```

**Debugging:**
```bash
# Check if service exists
kubectl get services

# Check if pods are ready
kubectl get pods

# Check service endpoints
kubectl get endpoints sde-backend
# Should show IP addresses, not <none>
```

**Solutions:**

**A. Pods Not Ready**
```bash
# Wait for pods to be ready
kubectl wait --for=condition=ready pod -l app=sde-backend --timeout=120s

# Or check why not ready
kubectl describe pod <pod-name>
```

**B. Wrong Service Type**
```bash
# For Minikube, use NodePort or port-forward
kubectl port-forward service/sde-backend 8080:80

# Then access at http://localhost:8080
```

**C. Get Service URL**
```bash
# For Minikube
minikube service sde-backend --url

# For LoadBalancer (cloud)
kubectl get service sde-backend
# Look at EXTERNAL-IP column
```

---

### 5. Database Migration Failed

**Symptom:**
```bash
NAME                          READY   STATUS    RESTARTS   AGE
prisma-migration-xxx          0/1     Error     0          1m
```

**Debugging:**
```bash
# Check migration job logs
kubectl logs job/prisma-migration
```

**Solutions:**

**A. Database Not Ready**
```bash
# Ensure PostgreSQL is running
kubectl get pods -l app=postgres

# Wait for it
kubectl wait --for=condition=ready pod -l app=postgres --timeout=120s
```

**B. Connection String Wrong**
```bash
# Check migration job env
kubectl describe job prisma-migration

# Should be: postgresql://appuser:secret@postgres:5432/appdb
```

**C. Run Migration Manually**
```bash
# Delete failed job
kubectl delete job prisma-migration

# Re-run
kubectl apply -f k8s/migration-job.yaml
```

---

### 6. 502 Bad Gateway

**Symptom:**
```bash
curl http://<url>/health
502 Bad Gateway
```

**Cause:** Service routing to pods that aren't ready.

**Solutions:**

**A. Check Pod Health**
```bash
kubectl get pods
# All should show READY 1/1

# If not ready, check why
kubectl describe pod <pod-name>
```

**B. Health Check Failing**
```bash
# Check if /health endpoint works
kubectl port-forward <pod-name> 3000:3000
curl http://localhost:3000/health

# If fails, check app code
```

**C. Wrong Port Configuration**
```bash
# Ensure ports match:
# Dockerfile: EXPOSE 3000
# app-deployment.yaml: containerPort: 3000
# Service: targetPort: 3000
```

---

### 7. Out of Memory (OOMKilled)

**Symptom:**
```
NAME                          READY   STATUS      RESTARTS   AGE
sde-backend-xxx               0/1     OOMKilled   1          2m
```

**Cause:** Container exceeded memory limit.

**Solutions:**

**A. Increase Memory Limit**
```yaml
# In app-deployment.yaml
resources:
  limits:
    memory: "512Mi"  # Increase from 256Mi
  requests:
    memory: "256Mi"
```

**B. Check for Memory Leaks**
```bash
# Monitor memory usage
kubectl top pods

# If steadily increasing, check code for leaks
```

---

### 8. Permission Denied Errors

**Symptom:**
```bash
Error: EACCES: permission denied
```

**Cause:** File permissions in container.

**Solutions:**

**A. Fix in Dockerfile**
```dockerfile
# Add before CMD
RUN chown -R node:node /app
USER node
```

**B. Check Volume Mounts**
```bash
# Ensure volumes have correct permissions
kubectl describe pod <pod-name>
```

---

## 🔧 Advanced Debugging

### Interactive Shell in Pod

```bash
# Backend pod
kubectl exec -it <backend-pod-name> -- /bin/sh

# Once inside:
node --version
npm list
ls -la
cat /app/dist/index.js
```

### Database Shell

```bash
# PostgreSQL pod
kubectl exec -it <postgres-pod-name> -- psql -U appuser -d appdb

# Once inside:
\dt                    # List tables
SELECT * FROM "User";  # Query data
\q                     # Quit
```

### Check DNS Resolution

```bash
# From backend pod
kubectl exec -it <backend-pod-name> -- /bin/sh
nslookup postgres
ping postgres

# Should resolve to cluster IP
```

### Network Testing

```bash
# Test connectivity from one pod to another
kubectl exec -it <backend-pod-name> -- wget -O- http://postgres:5432

# Test from outside
kubectl port-forward <pod-name> 3000:3000
curl http://localhost:3000/health
```

---

## 🛠️ Quick Fixes

### Restart Everything

```bash
# Restart backend
kubectl rollout restart deployment/sde-backend

# Restart database (warning: may lose data if no PVC)
kubectl rollout restart deployment/postgres
```

### Reset Everything

```bash
# Delete all resources
kubectl delete -f k8s/

# Wait a moment
sleep 5

# Redeploy
./deploy.sh
```

### View Real-Time Events

```bash
# Watch events
kubectl get events --watch

# Or in another terminal
watch -n 1 kubectl get pods
```

---

## 📋 Pre-Deployment Checklist

Before deploying, verify:

- [ ] Docker image built successfully
- [ ] Image loaded into cluster (for local)
- [ ] package.json has "build" script
- [ ] DATABASE_URL uses service name "postgres"
- [ ] All YAML files are valid
- [ ] PostgreSQL credentials match in all configs
- [ ] Port numbers are consistent (3000, 5432)

---

## 🔍 Diagnostic Script

```bash
#!/bin/bash
# diagnose.sh - Quick diagnostic

echo "=== Kubernetes Resources ==="
kubectl get all

echo ""
echo "=== Pod Status ==="
kubectl get pods -o wide

echo ""
echo "=== Recent Events ==="
kubectl get events --sort-by=.metadata.creationTimestamp | tail -20

echo ""
echo "=== PVC Status ==="
kubectl get pvc

echo ""
echo "=== Service Endpoints ==="
kubectl get endpoints

echo ""
echo "=== Backend Logs (last 20 lines) ==="
kubectl logs -l app=sde-backend --tail=20

echo ""
echo "=== Database Logs (last 20 lines) ==="
kubectl logs -l app=postgres --tail=20
```

Save and run:
```bash
chmod +x diagnose.sh
./diagnose.sh
```

---

## 📞 Getting Help

If still stuck:

1. **Read the Logs**
   ```bash
   kubectl logs <pod-name>
   kubectl describe pod <pod-name>
   ```

2. **Check Documentation**
   - [KUBERNETES-GUIDE.md](./KUBERNETES-GUIDE.md)
   - [QUICK-REFERENCE.md](./QUICK-REFERENCE.md)

3. **Search Error Messages**
   - Copy exact error from `kubectl logs`
   - Search on Stack Overflow
   - Check Kubernetes documentation

4. **Start Fresh**
   ```bash
   ./cleanup.sh
   docker build -t sde-backend:latest .
   ./deploy.sh
   ```

---

## 🎯 Common Error Messages Decoded

| Error | Meaning | Fix |
|-------|---------|-----|
| `ImagePullBackOff` | Can't find Docker image | Load image into cluster |
| `CrashLoopBackOff` | Pod keeps crashing | Check logs for error |
| `Pending` | Can't schedule pod | Check resources/PVC |
| `ErrImagePull` | Image name wrong | Check image name |
| `CreateContainerConfigError` | Config problem | Check env vars/secrets |
| `OOMKilled` | Out of memory | Increase memory limit |
| `Error` | Job/pod failed | Check logs |
| `Evicted` | Kicked out due to resources | Check node resources |

---

**Remember:** Most issues are either:
1. Image not available in cluster
2. Wrong DATABASE_URL (using localhost instead of postgres)
3. Missing or incorrect environment variables
4. PostgreSQL not ready yet

Check these first! 🔍
