# Quick Reference - Kubernetes Commands

## 🚀 Quick Start

```bash
# Deploy everything
./deploy.sh

# Test your API
./test-api.sh

# Clean up everything
./cleanup.sh
```

---

## 📦 What You've Built

**Application Stack:**
- Backend: Express.js (Node.js) REST API
- Database: PostgreSQL with Prisma ORM
- Endpoints: CRUD operations for User management

**Kubernetes Resources:**
- 2 Deployments (app + database)
- 2 Services (networking)
- 1 PersistentVolumeClaim (storage)
- 1 Job (database migration)

---

## 🎯 Essential Commands

### Deployment
```bash
# Deploy manually (step by step)
kubectl apply -f k8s/postgres-pvc.yaml
kubectl apply -f k8s/postgres-deployment.yaml
kubectl wait --for=condition=ready pod -l app=postgres --timeout=120s
kubectl apply -f k8s/migration-job.yaml
kubectl wait --for=condition=complete job/prisma-migration --timeout=120s
kubectl apply -f k8s/app-deployment.yaml
```

### Viewing Resources
```bash
kubectl get all                        # All resources
kubectl get pods                       # List pods
kubectl get services                   # List services
kubectl get deployments               # List deployments
kubectl describe pod <pod-name>       # Detailed pod info
```

### Logs & Debugging
```bash
kubectl logs -l app=sde-backend       # Backend logs
kubectl logs -l app=postgres          # Database logs
kubectl logs -f <pod-name>            # Follow logs (live)
kubectl exec -it <pod-name> -- /bin/bash  # Shell into pod
```

### Scaling
```bash
kubectl scale deployment sde-backend --replicas=3    # Scale to 3 pods
kubectl autoscale deployment sde-backend --min=2 --max=5 --cpu-percent=80
```

### Updates
```bash
docker build -t sde-backend:latest .              # Rebuild image
minikube image load sde-backend:latest            # Load to minikube
kubectl rollout restart deployment/sde-backend    # Restart deployment
kubectl rollout status deployment/sde-backend     # Check status
```

### Cleanup
```bash
kubectl delete -f k8s/                # Delete all resources
kubectl delete pod <pod-name>         # Delete specific pod
kubectl delete deployment <name>      # Delete deployment
```

---

## 🌐 Access Your API

### Minikube
```bash
minikube service sde-backend --url    # Get service URL
```

### Docker Desktop / Other
```bash
kubectl get services                  # Check service details
kubectl port-forward service/sde-backend 8080:80  # Port forward
```

---

## 🧪 API Endpoints

**Base URL:** `http://<your-k8s-url>`

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/health` | Health check |
| POST | `/users` | Create user |
| GET | `/users` | Get all users |
| GET | `/users/:id` | Get user by ID |
| PUT | `/users/:id` | Update user |
| DELETE | `/users/:id` | Delete user |

### Example Requests

**Create User:**
```bash
curl -X POST http://<url>/users \
  -H "Content-Type: application/json" \
  -d '{"name":"John","email":"john@example.com"}'
```

**Get All Users:**
```bash
curl http://<url>/users
```

**Update User:**
```bash
curl -X PUT http://<url>/users/1 \
  -H "Content-Type: application/json" \
  -d '{"name":"Jane","email":"jane@example.com"}'
```

**Delete User:**
```bash
curl -X DELETE http://<url>/users/1
```

---

## 🔧 Troubleshooting

### Pod won't start
```bash
kubectl describe pod <pod-name>    # Check events
kubectl logs <pod-name>            # Check logs
```

### ImagePullBackOff error
```bash
# For Minikube, reload image
eval $(minikube docker-env)
docker build -t sde-backend:latest .
```

### Database connection failed
```bash
# Check if PostgreSQL is running
kubectl get pods -l app=postgres

# Check environment variables
kubectl describe deployment sde-backend | grep -A 10 Environment
```

### Can't access service
```bash
# Use port-forward as fallback
kubectl port-forward service/sde-backend 8080:80

# Then access at http://localhost:8080
```

---

## 📊 Monitoring

```bash
# Install metrics server (Minikube)
minikube addons enable metrics-server

# View resource usage
kubectl top nodes
kubectl top pods

# Watch pods in real-time
kubectl get pods -w

# View events
kubectl get events --sort-by=.metadata.creationTimestamp
```

---

## 🎓 Key Kubernetes Concepts

**Pod:** Smallest unit, runs one or more containers
**Deployment:** Manages pod replicas, handles updates
**Service:** Exposes pods on the network
**PVC:** Persistent storage for stateful apps
**Job:** Runs tasks once (like migrations)

**Flow:** Deployment → Pod(s) → Service → External Access

---

## 🔒 Production Tips

1. **Use Secrets:** Store passwords securely
2. **Set Resource Limits:** Prevent resource exhaustion
3. **Use Namespaces:** Organize environments
4. **Implement Monitoring:** Track health & performance
5. **Backup Database:** Regular backups of PVC
6. **Use Ingress:** Better routing than LoadBalancer
7. **CI/CD Pipeline:** Automate deployments

---

## 📚 Learn More

- [Kubernetes Docs](https://kubernetes.io/docs/)
- [kubectl Cheat Sheet](https://kubernetes.io/docs/reference/kubectl/cheatsheet/)
- [Prisma Docs](https://www.prisma.io/docs/)
- [Express.js Guide](https://expressjs.com/en/guide/routing.html)

---

## 🎯 Next Steps

1. Add authentication (JWT)
2. Implement API rate limiting
3. Add more database models
4. Set up monitoring (Prometheus/Grafana)
5. Deploy to cloud (AWS/GCP/Azure)
6. Add CI/CD pipeline (GitHub Actions)
7. Implement caching (Redis)
8. Add API documentation (Swagger)

---

**Happy Learning! 🚀**
