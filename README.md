# GitOps Galaxy 🌌

**Complete GitOps Infrastructure with ArgoCD, Helm, and CI/CD Pipeline**

A production-ready Kubernetes GitOps implementation demonstrating modern DevOps practices using ArgoCD for continuous delivery, Helm for package management, and Jenkins for CI/CD automation.

---

## 📋 Table of Contents

- [Architecture](#architecture)
- [Features](#features)
- [Prerequisites](#prerequisites)
- [Quick Start](#quick-start)
- [Service Access](#service-access)
- [Testing](#testing)
- [Directory Structure](#directory-structure)
- [CI/CD Pipeline](#cicd-pipeline)
- [Rollback Procedures](#rollback-procedures)
- [Troubleshooting](#troubleshooting)

---

## 🏗️ Architecture

### GitOps Flow

```
┌─────────────┐      ┌──────────────┐      ┌───────────────────┐
│  Developer  │─────►│   Git Repo   │◄────►│     ArgoCD        │
│             │      │   (Gitea)    │      │  (Continuous      │
└─────────────┘      └──────────────┘      │   Delivery)       │
                            ▲               └─────────┬─────────┘
                            │                         │
                     ┌──────┴───────┐                 ▼
                     │   Jenkins    │          ┌──────────────┐
                     │   Pipeline   │          │  Kubernetes  │
                     │              │          │   Cluster    │
                     └──────────────┘          └──────────────┘
                            │
                            ▼
                     ┌──────────────┐
                     │    Docker    │
                     │   Registry   │
                     └──────────────┘
```

### Component Stack

| Layer | Technology | Purpose |
|-------|------------|---------|
| **GitOps Controller** | ArgoCD v2.9.0 | Continuous deployment, state reconciliation |
| **Image Management** | ArgoCD Image Updater v0.12.2 | Automated image version updates |
| **Package Manager** | Helm v3 | Application templating and deployment |
| **CI/CD** | Jenkins (CasC) | Build, test, push images |
| **Container Registry** | Docker Registry v2 | Private image storage |
| **Database** | PostgreSQL v18.1.0 | Persistent data storage |
| **Applications** | Backend + Frontend (Node.js) | Demo diagnostic applications |
| **Cluster** | Minikube v1.34.0 | Kubernetes v1.34.0 (8GB RAM, 4 CPU) |

---

## ✨ Features

### GitOps Principles
✅ Git as single source of truth  
✅ Declarative infrastructure and applications  
✅ Automated continuous reconciliation  
✅ Self-healing deployments  
✅ Git-based rollback and audit trail  

### Helm Capabilities
✅ Custom charts for backend and frontend  
✅ Pre-existing chart integration (PostgreSQL)  
✅ Go templating with values files  
✅ Environment-specific configurations  
✅ Helm test hooks for validation  

### ArgoCD Features
✅ Automated sync with Git repository  
✅ Application health monitoring  
✅ RBAC with least privilege principle  
✅ Sync options (PruneLast, ApplyOutOfSyncOnly)  
✅ Image Updater with semantic versioning  

### CI/CD Pipeline
✅ Automated Docker image builds  
✅ Multi-stage parallel builds  
✅ Automated image pushing to registry  
✅ Git write-back for version tracking  
✅ ArgoCD sync triggering  
✅ Automatic rollback on failure  
✅ Email notifications  

---

## 📦 Prerequisites

### Required Tools

```bash
docker --version      # Docker 20.10+
kubectl version       # v1.30+
minikube version      # v1.34+
helm version          # v3.15+
git --version         # 2.25+
```

---

## 🚀 Quick Start

### 1. Clone Repository

```bash
git clone https://gitea.kood.tech/mohamedsakr/gitops-galaxy.git
cd gitops-galaxy
```

### 2. Configure Environment

```bash
cp .env.example .env
nano .env
```

### 3. Deploy Everything

```bash
chmod +x ./setup.sh   # Only one time
./setup.sh
```

### 4. Verify

```bash
kubectl get pods -A
```

---

## 🔗 Service Access

### ArgoCD UI

```bash
kubectl port-forward svc/argocd-server -n argocd 8080:443
# https://localhost:8080
# User: admin
# Pass: kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d
```

### Jenkins UI

```bash
kubectl port-forward svc/jenkins -n ci-cd 8081:8080
# http://localhost:8081
# User: admin
# Pass: 123 (from .env)
```

### PostgreSQL

```bash
kubectl port-forward svc/postgresql -n database 5432:5432
# psql -h localhost -U admin -d appdb
# Password: admin123

[..] Access:
kubectl port-forward svc/argocd-server -n argocd 8080:443
kubectl port-forward svc/jenkins -n ci-cd 8081:8080
kubectl port-forward svc/frontend -n application 3000:3000
kubectl port-forward svc/backend -n application 5000:5000
kubectl port-forward svc/postgresql -n database 5432:5432
```

---

## 🧪 Testing

```bash
# Run all tests
./scripts/test-cluster.sh
./scripts/test-db-connection.sh
./scripts/test-db-persistence.sh
./scripts/test-backend-connection.sh
./scripts/test-frontend-connection.sh
./scripts/test-rollback.sh
```

**Expected Results:**
- ✅ All pods Running
- ✅ Database connectivity successful
- ✅ Data survives pod deletion
- ✅ Backend/Frontend HTTP 200
- ✅ Rollback restores working state

---

## 🔄 CI/CD Pipeline

### Trigger Pipeline

**Auto:** Push to `main` branch (SCM polling every 5 min)  
**Manual:** Jenkins UI → "Build Now"

### What Happens

1. Build Docker images (parallel)
2. Run tests
3. Push to registry
4. Update Git with new tags
5. ArgoCD syncs changes
6. Email notification sent

### Rollback on Failure

```bash
# Automatic rollback in Jenkinsfile post-failure block
kubectl rollout undo deployment/backend -n application
kubectl rollout undo deployment/frontend -n application
```

---

## ↩️ Rollback Procedures

### kubectl Rollback

```bash
kubectl rollout undo deployment/backend -n application
kubectl rollout status deployment/backend -n application
```

### ArgoCD Rollback

```bash
argocd app rollback backend --revision 5
```

### Git Revert

```bash
git revert <commit-hash>
git push origin main
```

---

## 🔧 Troubleshooting

### Pods in ImagePullBackOff
**Solution:** Trigger Jenkins pipeline to build images

### ArgoCD Out of Sync
**Solution:** `argocd app sync backend`

### Password Authentication Failed
**Solution:** Recreate secret:
```bash
kubectl delete secret backend-db-credentials -n application
kubectl create secret generic backend-db-credentials -n application \
  --from-literal=username=admin --from-literal=password=admin123
```

### Test Scripts Failing
**Debug:**
```bash
kubectl logs -n <namespace> <pod-name>
kubectl describe pod -n <namespace> <pod-name>
```

---

## 📁 Directory Structure

```
gitops-galaxy/
├── argocd/               # ArgoCD Applications & Projects
├── helm-charts/          # Custom Helm charts
│   ├── backend/
│   ├── frontend/
│   ├── ci-cd/
│   └── namespaces/
├── environments/         # Environment-specific values
│   └── dev/
├── docker/               # Dockerfiles & app code
│   ├── backend/
│   └── frontend/
├── scripts/              # Test scripts
├── Jenkinsfile           # CI/CD pipeline
├── setup.sh              # Automated deployment
└── README.md             # This file
```

---

## 📚 Resources

- [REVIEW_QUESTIONS.md](REVIEW_QUESTIONS.md) - Project requirements with answers
- [ArgoCD Docs](https://argo-cd.readthedocs.io/)
- [Helm Docs](https://helm.sh/docs/)

---

**Built with ❤️ for learning modern DevOps practices**
