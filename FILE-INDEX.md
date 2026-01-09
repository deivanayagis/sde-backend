# 📁 Complete File Index

Quick reference to all documentation and configuration files.

---

## 📚 Documentation Files (Read These!)

### 🎯 Start Here
- **[GETTING-STARTED.md](./GETTING-STARTED.md)** - Quick start in 5 minutes
- **[README.md](./README.md)** - Complete project overview

### 📖 Learning Guides
- **[KUBERNETES-GUIDE.md](./KUBERNETES-GUIDE.md)** - Comprehensive Kubernetes tutorial (detailed)
- **[LOCAL-VS-KUBERNETES.md](./LOCAL-VS-KUBERNETES.md)** - Understanding the difference
- **[QUICK-REFERENCE.md](./QUICK-REFERENCE.md)** - Command cheat sheet

### 🛠️ Help & Troubleshooting
- **[TROUBLESHOOTING.md](./TROUBLESHOOTING.md)** - Common issues and fixes
- **[FILE-INDEX.md](./FILE-INDEX.md)** - This file

---

## 🐳 Docker Files

- **`dockerfile`** - Docker image definition for your application
- **`docker-compose.yaml`** - Local development environment (PostgreSQL)
- **`.dockerignore`** - Files to exclude from Docker builds

---

## ☸️ Kubernetes Configuration

All Kubernetes YAML files are in the `k8s/` directory:

- **`k8s/postgres-pvc.yaml`** - Persistent storage for database (1Gi)
- **`k8s/postgres-deployment.yaml`** - PostgreSQL deployment & service
- **`k8s/app-deployment.yaml`** - Backend application deployment & service
- **`k8s/migration-job.yaml`** - Database migration job

### Deployment Order:
1. postgres-pvc.yaml (storage)
2. postgres-deployment.yaml (database)
3. migration-job.yaml (setup database)
4. app-deployment.yaml (your app)

---

## 🔧 Scripts (Executable)

- **`deploy.sh`** - Deploy everything to Kubernetes (automated)
- **`cleanup.sh`** - Remove all Kubernetes resources
- **`test-api.sh`** - Test all API endpoints
- **`diagnose.sh`** - Debug and diagnose issues
- **`Makefile`** - Command shortcuts (use `make help`)

### How to Use:
```bash
./deploy.sh       # Deploy
./test-api.sh     # Test
./cleanup.sh      # Clean up
./diagnose.sh     # Debug

# Or use Makefile:
make deploy       # Deploy
make test         # Test
make clean        # Clean up
make help         # Show all commands
```

---

## 💻 Application Code

### Source Code (`src/`)
- **`src/index.ts`** - Main Express server
  - Sets up Express app
  - Health check endpoint
  - Runs on port 3000

- **`src/user.routes.ts`** - User CRUD endpoints
  - POST /users - Create user
  - GET /users - Get all users
  - GET /users/:id - Get user by ID
  - PUT /users/:id - Update user
  - DELETE /users/:id - Delete user

### Database (`prisma/`)
- **`prisma/schema.prisma`** - Database schema definition
  - User model (id, name, email)
- **`prisma/migrations/`** - Database migration history
- **`prisma.config.ts`** - Prisma configuration

### Generated (`generated/`)
- **`generated/prisma/`** - Auto-generated Prisma Client
  - Don't edit these files manually
  - Regenerate with: `npx prisma generate`

---

## 📦 Configuration Files

- **`package.json`** - Node.js dependencies and scripts
- **`package-lock.json`** - Locked dependency versions
- **`tsconfig.json`** - TypeScript configuration

---

## 📊 File Purpose Quick Reference

| File | Purpose | When to Use |
|------|---------|-------------|
| **GETTING-STARTED.md** | Quick start guide | First time setup |
| **README.md** | Project overview | Understanding the project |
| **KUBERNETES-GUIDE.md** | Learn Kubernetes | Learning K8s concepts |
| **QUICK-REFERENCE.md** | Command shortcuts | Need a quick command |
| **TROUBLESHOOTING.md** | Fix issues | Something's broken |
| **LOCAL-VS-KUBERNETES.md** | Compare deployment options | Deciding where to run |
| **deploy.sh** | Deploy to K8s | Deploy the app |
| **test-api.sh** | Test endpoints | Verify it works |
| **cleanup.sh** | Remove resources | Clean up |
| **diagnose.sh** | Debug issues | Find problems |
| **Makefile** | Simple commands | Quick operations |
| **docker-compose.yaml** | Local dev DB | Develop locally |
| **dockerfile** | Build image | Deploy to K8s |
| **k8s/*.yaml** | K8s configuration | Deploy to K8s |

---

## 🎯 Common Workflows

### Deploy to Kubernetes
```
1. Read: GETTING-STARTED.md
2. Run: ./deploy.sh
3. Test: ./test-api.sh
4. Debug (if needed): ./diagnose.sh
5. Help (if needed): TROUBLESHOOTING.md
```

### Local Development
```
1. Start DB: docker-compose up -d
2. Run app: npm run dev
3. Edit code in: src/
4. Test: curl http://localhost:3000/health
```

### Learning Path
```
1. GETTING-STARTED.md (setup)
2. README.md (overview)
3. LOCAL-VS-KUBERNETES.md (understand options)
4. KUBERNETES-GUIDE.md (deep dive)
5. QUICK-REFERENCE.md (reference)
```

### Troubleshooting
```
1. Run: ./diagnose.sh
2. Read: TROUBLESHOOTING.md
3. Check: kubectl logs <pod-name>
4. Fix: Follow guide
5. Redeploy: ./deploy.sh
```

---

## 📝 File Sizes & Reading Time

| File | Lines | Reading Time | Difficulty |
|------|-------|--------------|------------|
| GETTING-STARTED.md | ~300 | 5 min | Beginner |
| README.md | ~400 | 10 min | Beginner |
| QUICK-REFERENCE.md | ~300 | 5 min | Beginner |
| LOCAL-VS-KUBERNETES.md | ~400 | 15 min | Intermediate |
| KUBERNETES-GUIDE.md | ~800 | 30 min | Intermediate |
| TROUBLESHOOTING.md | ~600 | 20 min | Intermediate |

**Total reading time: ~1.5 hours to understand everything**

---

## 🚀 Quick Actions

### I want to...

**Deploy to Kubernetes:**
→ `./deploy.sh` or `make deploy`

**Test my API:**
→ `./test-api.sh` or `make test`

**See what's running:**
→ `kubectl get all` or `make status`

**View logs:**
→ `kubectl logs -l app=sde-backend -f` or `make logs`

**Fix an issue:**
→ `./diagnose.sh` then read TROUBLESHOOTING.md

**Learn Kubernetes:**
→ Read KUBERNETES-GUIDE.md

**Understand my app:**
→ Read README.md

**Clean up:**
→ `./cleanup.sh` or `make clean`

**Develop locally:**
→ `docker-compose up -d` then `npm run dev`

---

## 🎓 Recommended Reading Order

### Beginner (Just want it running)
1. ✅ GETTING-STARTED.md
2. ✅ README.md
3. ✅ QUICK-REFERENCE.md

### Intermediate (Want to understand)
1. ✅ All Beginner docs
2. ✅ LOCAL-VS-KUBERNETES.md
3. ✅ KUBERNETES-GUIDE.md
4. ✅ TROUBLESHOOTING.md (as needed)

### Advanced (Want to master)
1. ✅ All Intermediate docs
2. ✅ Read k8s/*.yaml files
3. ✅ Read src/*.ts files
4. ✅ Experiment and break things!

---

## 📂 Directory Structure

```
sde-backend/
│
├── 📚 Documentation
│   ├── GETTING-STARTED.md      (Start here!)
│   ├── README.md               (Project overview)
│   ├── KUBERNETES-GUIDE.md     (K8s tutorial)
│   ├── QUICK-REFERENCE.md      (Commands)
│   ├── LOCAL-VS-KUBERNETES.md  (Comparison)
│   ├── TROUBLESHOOTING.md      (Fixes)
│   └── FILE-INDEX.md           (This file)
│
├── 🔧 Scripts
│   ├── deploy.sh               (Deploy)
│   ├── cleanup.sh              (Clean)
│   ├── test-api.sh             (Test)
│   ├── diagnose.sh             (Debug)
│   └── Makefile                (Shortcuts)
│
├── ☸️ Kubernetes Config
│   └── k8s/
│       ├── postgres-pvc.yaml
│       ├── postgres-deployment.yaml
│       ├── app-deployment.yaml
│       └── migration-job.yaml
│
├── 🐳 Docker
│   ├── dockerfile
│   ├── docker-compose.yaml
│   └── .dockerignore
│
├── 💻 Application
│   ├── src/
│   │   ├── index.ts
│   │   └── user.routes.ts
│   ├── prisma/
│   │   ├── schema.prisma
│   │   └── migrations/
│   └── generated/
│
└── 📦 Configuration
    ├── package.json
    ├── tsconfig.json
    └── prisma.config.ts
```

---

## 🎯 Need Help?

**If you...**

- Are getting started → Read **GETTING-STARTED.md**
- Have an error → Read **TROUBLESHOOTING.md**
- Need a command → Read **QUICK-REFERENCE.md**
- Want to learn K8s → Read **KUBERNETES-GUIDE.md**
- Are confused → Read **LOCAL-VS-KUBERNETES.md**
- Need overview → Read **README.md**
- Are lost → You're reading the right file!

---

**Pro Tip:** Bookmark this file! It's your navigation hub. 🗺️

---

Last Updated: January 2026
