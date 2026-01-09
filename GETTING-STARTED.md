# Getting Started - Quick Start Guide

Welcome! This guide will get you up and running in 5 minutes.

---

## 🎯 What You Have

A complete **REST API** built with:
- **Backend:** Express.js (Node.js)
- **Database:** PostgreSQL
- **ORM:** Prisma
- **Deployment:** Kubernetes

**Features:**
- Create, Read, Update, Delete users
- Health check endpoint
- Automated deployment scripts
- Complete Kubernetes configuration

---

## 📚 Documentation Files

| File | Purpose |
|------|---------|
| **README.md** | Main documentation (start here) |
| **KUBERNETES-GUIDE.md** | Complete Kubernetes tutorial |
| **QUICK-REFERENCE.md** | Command cheat sheet |
| **LOCAL-VS-KUBERNETES.md** | Comparison guide |
| **TROUBLESHOOTING.md** | Fix common issues |
| **GETTING-STARTED.md** | This file! |

---

## 🚀 Option 1: Quick Deploy (Kubernetes)

### Step 1: Install Prerequisites

**macOS:**
```bash
# Install Docker Desktop (includes Kubernetes)
# Download from: https://www.docker.com/products/docker-desktop

# Or install Minikube
brew install minikube
minikube start
```

### Step 2: Deploy to Kubernetes

```bash
# One command to deploy everything
./deploy.sh
```

Wait 1-2 minutes for deployment to complete.

### Step 3: Get URL and Test

```bash
# For Minikube:
minikube service sde-backend --url

# For Docker Desktop:
kubectl get services

# Test it
curl http://<your-url>/health
# Should return: "I am fine"
```

### Step 4: Test Full API

```bash
./test-api.sh
```

**That's it! You're running on Kubernetes! 🎉**

---

## 🖥️ Option 2: Local Development (Faster for coding)

### Step 1: Install Dependencies

```bash
npm install
```

### Step 2: Start Database

```bash
docker-compose up -d
```

### Step 3: Setup Database

```bash
export DATABASE_URL="postgresql://appuser:secret@localhost:5432/appdb"
npx prisma migrate dev
```

### Step 4: Run App

```bash
npm run dev
```

App runs at: `http://localhost:3000`

### Step 5: Test

```bash
# Health check
curl http://localhost:3000/health

# Create user
curl -X POST http://localhost:3000/users \
  -H "Content-Type: application/json" \
  -d '{"name":"Alice","email":"alice@example.com"}'

# Get all users
curl http://localhost:3000/users
```

---

## 🎓 Learning Path

### Beginner
1. ✅ Start with local development
2. ✅ Understand the API endpoints
3. ✅ Make changes to the code
4. ✅ Add new fields to the User model

### Intermediate
1. ✅ Deploy to Kubernetes
2. ✅ Understand the architecture
3. ✅ Scale the application
4. ✅ Monitor logs and health

### Advanced
1. ✅ Deploy to cloud (AWS/GCP/Azure)
2. ✅ Set up CI/CD pipeline
3. ✅ Add monitoring (Prometheus)
4. ✅ Implement authentication

---

## 🛠️ Useful Commands

### Using Makefile (Easiest)
```bash
make help         # Show all commands
make build        # Build Docker image
make deploy       # Deploy to Kubernetes
make test         # Test API
make logs         # View logs
make status       # Check status
make clean        # Delete everything
```

### Using Scripts
```bash
./deploy.sh       # Deploy to Kubernetes
./test-api.sh     # Test API
./cleanup.sh      # Remove all resources
./diagnose.sh     # Debug issues
```

### Using kubectl Directly
```bash
kubectl get all              # View all resources
kubectl get pods             # View pods
kubectl logs -l app=sde-backend -f  # View logs
kubectl describe pod <name>  # Debug pod
```

---

## 📖 API Reference

**Base URL:** `http://<your-url>`

### Endpoints

**Health Check:**
```bash
GET /health
Response: "I am fine"
```

**Create User:**
```bash
POST /users
Body: {"name": "John", "email": "john@example.com"}
Response: {"id": 1, "name": "John", "email": "john@example.com"}
```

**Get All Users:**
```bash
GET /users
Response: [{"id": 1, "name": "John", "email": "john@example.com"}]
```

**Get User by ID:**
```bash
GET /users/1
Response: {"id": 1, "name": "John", "email": "john@example.com"}
```

**Update User:**
```bash
PUT /users/1
Body: {"name": "Jane", "email": "jane@example.com"}
Response: {"id": 1, "name": "Jane", "email": "jane@example.com"}
```

**Delete User:**
```bash
DELETE /users/1
Response: {"id": 1, "name": "Jane", "email": "jane@example.com"}
```

---

## 🏗️ Project Structure

```
sde-backend/
├── src/
│   ├── index.ts              # Main Express server
│   └── user.routes.ts        # User CRUD endpoints
│
├── prisma/
│   ├── schema.prisma         # Database schema
│   └── migrations/           # Database migrations
│
├── k8s/
│   ├── postgres-pvc.yaml     # Database storage
│   ├── postgres-deployment.yaml  # Database deployment
│   ├── app-deployment.yaml   # Backend deployment
│   └── migration-job.yaml    # Migration job
│
├── dockerfile                # Docker image
├── docker-compose.yaml       # Local development
├── package.json              # Dependencies
│
├── deploy.sh                 # Deploy to K8s
├── cleanup.sh                # Remove all resources
├── test-api.sh               # API tests
├── diagnose.sh               # Debug tool
│
├── Makefile                  # Command shortcuts
│
└── Documentation:
    ├── README.md             # Main docs
    ├── KUBERNETES-GUIDE.md   # K8s tutorial
    ├── QUICK-REFERENCE.md    # Commands
    ├── LOCAL-VS-KUBERNETES.md # Comparison
    ├── TROUBLESHOOTING.md    # Debug guide
    └── GETTING-STARTED.md    # This file
```

---

## 🐛 Something Not Working?

### Common Issues

**1. Can't find kubectl:**
```bash
brew install kubectl
```

**2. Can't find Docker image:**
```bash
# For Minikube:
eval $(minikube docker-env)
docker build -t sde-backend:latest .
```

**3. Can't connect to service:**
```bash
kubectl port-forward service/sde-backend 8080:80
curl http://localhost:8080/health
```

**4. Pod keeps crashing:**
```bash
kubectl logs -l app=sde-backend
# Check the error message
```

**See [TROUBLESHOOTING.md](./TROUBLESHOOTING.md) for more help!**

---

## 💡 Tips

1. **Start Local First** - Easier to learn and debug
2. **Use Makefile** - Simplest commands (`make deploy`, `make test`)
3. **Check Logs** - Most issues are visible in logs
4. **Read Docs** - All guides are in this folder
5. **Ask for Help** - Check troubleshooting guide

---

## 🎯 Next Steps

### Now:
- [x] Deploy the application
- [ ] Test all API endpoints
- [ ] Check the logs (`make logs`)
- [ ] Explore the code

### Soon:
- [ ] Add a new field to User model
- [ ] Create a new endpoint
- [ ] Scale to 3 replicas (`kubectl scale deployment sde-backend --replicas=3`)
- [ ] Deploy to cloud

### Later:
- [ ] Add authentication
- [ ] Add input validation
- [ ] Set up CI/CD
- [ ] Add monitoring

---

## 📚 Learn More

- **Kubernetes:** [KUBERNETES-GUIDE.md](./KUBERNETES-GUIDE.md)
- **Commands:** [QUICK-REFERENCE.md](./QUICK-REFERENCE.md)
- **Debugging:** [TROUBLESHOOTING.md](./TROUBLESHOOTING.md)
- **Comparison:** [LOCAL-VS-KUBERNETES.md](./LOCAL-VS-KUBERNETES.md)

---

## 🎉 You're Ready!

Choose your path:
- **Want to learn K8s?** → Run `./deploy.sh`
- **Want to code?** → Run `npm run dev`
- **Want both?** → Do both! 🚀

**Have fun building and learning!** 💪
