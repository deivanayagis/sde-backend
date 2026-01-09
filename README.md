# SDE Backend - Kubernetes Deployment

A simple Express.js REST API with PostgreSQL, deployed on Kubernetes. Perfect for learning backend development and Kubernetes!

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────────────┐
│                    Internet/User                        │
└────────────────────────┬────────────────────────────────┘
                         │
                         ▼
            ┌────────────────────────┐
            │   LoadBalancer Service │
            │      (Port 80)         │
            └────────────┬───────────┘
                         │
                         ▼
            ┌────────────────────────┐
            │    Backend Service     │
            │   (ClusterIP:80)       │
            └────────────┬───────────┘
                         │
         ┌───────────────┴───────────────┐
         │                               │
    ┌────▼────┐                    ┌────▼────┐
    │ Backend │                    │ Backend │
    │  Pod 1  │                    │  Pod 2  │
    │ (3000)  │                    │ (3000)  │
    └────┬────┘                    └────┬────┘
         │                               │
         └───────────────┬───────────────┘
                         │
                         ▼
            ┌────────────────────────┐
            │   PostgreSQL Service   │
            │   (ClusterIP:5432)     │
            └────────────┬───────────┘
                         │
                    ┌────▼─────┐
                    │PostgreSQL│
                    │   Pod    │
                    │  (5432)  │
                    └────┬─────┘
                         │
                    ┌────▼─────┐
                    │Persistent│
                    │  Volume  │
                    │  (1Gi)   │
                    └──────────┘
```

## 📋 Features

- ✅ RESTful API with Express.js
- ✅ PostgreSQL database with Prisma ORM
- ✅ CRUD operations for User management
- ✅ Dockerized application
- ✅ Kubernetes deployment configuration
- ✅ Health check endpoint
- ✅ Automated deployment scripts
- ✅ Database migrations
- ✅ High availability (2 replicas)

## 🚀 Quick Start

### Prerequisites
- Docker Desktop with Kubernetes enabled, OR
- Minikube installed
- kubectl installed

### Deploy in 3 Steps

1. **Build and Deploy:**
   ```bash
   ./deploy.sh
   ```

2. **Get Service URL:**
   ```bash
   # For Minikube:
   minikube service sde-backend --url
   
   # For Docker Desktop:
   kubectl get services
   ```

3. **Test API:**
   ```bash
   ./test-api.sh
   ```

That's it! Your API is running on Kubernetes! 🎉

## 🌐 API Endpoints

| Method | Endpoint | Description | Body |
|--------|----------|-------------|------|
| GET | `/health` | Health check | - |
| POST | `/users` | Create user | `{"name":"John","email":"john@example.com"}` |
| GET | `/users` | Get all users | - |
| GET | `/users/:id` | Get user by ID | - |
| PUT | `/users/:id` | Update user | `{"name":"Jane","email":"jane@example.com"}` |
| DELETE | `/users/:id` | Delete user | - |

### Example Usage

```bash
# Health check
curl http://<your-url>/health

# Create a user
curl -X POST http://<your-url>/users \
  -H "Content-Type: application/json" \
  -d '{"name":"Alice","email":"alice@example.com"}'

# Get all users
curl http://<your-url>/users
```

## 📂 Project Structure

```
sde-backend/
├── src/
│   ├── index.ts           # Main Express server
│   └── user.routes.ts     # User CRUD routes
├── prisma/
│   ├── schema.prisma      # Database schema
│   └── migrations/        # Database migrations
├── k8s/
│   ├── postgres-pvc.yaml       # Database storage
│   ├── postgres-deployment.yaml # Database deployment
│   ├── app-deployment.yaml     # Backend deployment
│   └── migration-job.yaml      # Migration job
├── dockerfile             # Docker image definition
├── docker-compose.yaml    # Local development
├── deploy.sh             # Automated deployment
├── cleanup.sh            # Remove all resources
├── test-api.sh           # API testing script
├── KUBERNETES-GUIDE.md   # Detailed K8s guide
└── QUICK-REFERENCE.md    # Command cheat sheet
```

## 🔧 Manual Deployment

If you prefer to deploy step by step:

```bash
# 1. Build Docker image
docker build -t sde-backend:latest .

# For Minikube:
minikube image load sde-backend:latest

# 2. Create storage
kubectl apply -f k8s/postgres-pvc.yaml

# 3. Deploy PostgreSQL
kubectl apply -f k8s/postgres-deployment.yaml
kubectl wait --for=condition=ready pod -l app=postgres --timeout=120s

# 4. Run migrations
kubectl apply -f k8s/migration-job.yaml
kubectl wait --for=condition=complete job/prisma-migration --timeout=120s

# 5. Deploy backend
kubectl apply -f k8s/app-deployment.yaml
kubectl wait --for=condition=ready pod -l app=sde-backend --timeout=120s

# 6. Get service URL
minikube service sde-backend --url  # For Minikube
kubectl get services                 # For others
```

## 📊 Monitoring

```bash
# View all resources
kubectl get all

# View pod logs
kubectl logs -l app=sde-backend -f

# View events
kubectl get events --sort-by=.metadata.creationTimestamp

# Resource usage (requires metrics-server)
kubectl top pods
```

## 🔄 Updating Your Application

```bash
# 1. Make code changes
# 2. Rebuild Docker image
docker build -t sde-backend:latest .
minikube image load sde-backend:latest  # For Minikube

# 3. Restart deployment
kubectl rollout restart deployment/sde-backend

# 4. Check status
kubectl rollout status deployment/sde-backend
```

## 🧹 Cleanup

```bash
# Automated cleanup
./cleanup.sh

# Or manually
kubectl delete -f k8s/
```

## 🛠️ Development

### Local Development (without Kubernetes)

```bash
# Start PostgreSQL
docker-compose up -d

# Set environment variable
export DATABASE_URL="postgresql://appuser:secret@localhost:5432/appdb"

# Run migrations
npx prisma migrate dev

# Start dev server
npm run dev
```

### Build for Production

```bash
# Install dependencies
npm install

# Generate Prisma Client
npx prisma generate

# Build TypeScript
npm run build

# Run production server
npm start
```

## 🎓 Learning Resources

- **[KUBERNETES-GUIDE.md](./KUBERNETES-GUIDE.md)** - Complete Kubernetes tutorial
- **[QUICK-REFERENCE.md](./QUICK-REFERENCE.md)** - Command cheat sheet

### What You'll Learn

1. **Backend Development**
   - REST API design
   - Express.js framework
   - Database operations with Prisma

2. **Containerization**
   - Docker basics
   - Multi-stage builds
   - Container optimization

3. **Kubernetes**
   - Pods, Deployments, Services
   - Persistent storage
   - Health checks & probes
   - Scaling applications
   - Database migrations in K8s

4. **DevOps**
   - Deployment automation
   - Monitoring & debugging
   - Production best practices

## 🐛 Troubleshooting

### Pod won't start
```bash
kubectl describe pod <pod-name>
kubectl logs <pod-name>
```

### Can't access service
```bash
# Use port-forward
kubectl port-forward service/sde-backend 8080:80
curl http://localhost:8080/health
```

### Database connection error
```bash
# Check PostgreSQL status
kubectl get pods -l app=postgres
kubectl logs -l app=postgres
```

### Image not found
```bash
# For Minikube, ensure image is loaded
eval $(minikube docker-env)
docker build -t sde-backend:latest .
```

## 🚀 Next Steps

Enhance your application:

- [ ] Add authentication (JWT)
- [ ] Implement input validation
- [ ] Add error handling middleware
- [ ] Set up CI/CD pipeline
- [ ] Add more database models
- [ ] Implement caching (Redis)
- [ ] Add API documentation (Swagger)
- [ ] Deploy to cloud (AWS/GCP/Azure)
- [ ] Set up monitoring (Prometheus)
- [ ] Add logging (ELK stack)

## 📝 Database Schema

```prisma
model User {
  id    Int    @id @default(autoincrement())
  name  String
  email String @unique
}
```

## 🔐 Security Notes

⚠️ **For Learning Purposes Only**

This project uses hardcoded credentials for simplicity. In production:

- Use Kubernetes Secrets for sensitive data
- Enable TLS/SSL
- Implement authentication & authorization
- Use environment-specific configurations
- Regular security updates
- Network policies
- RBAC (Role-Based Access Control)

## 📄 License

MIT License - Feel free to use this for learning!

## 🤝 Contributing

This is a learning project, but suggestions are welcome!

## 📬 Support

If you have questions:
1. Check the [KUBERNETES-GUIDE.md](./KUBERNETES-GUIDE.md)
2. Review [QUICK-REFERENCE.md](./QUICK-REFERENCE.md)
3. Check kubectl logs for errors

---

**Happy Learning! 🎉**

Built with ❤️ for learning Kubernetes and backend development
