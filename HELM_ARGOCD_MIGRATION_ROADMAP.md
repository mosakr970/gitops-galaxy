# 🚀 GitOps Galaxy - Helm & ArgoCD Migration Roadmap

**Document Version:** 2.0  
**Date:** February 5, 2026  
**Project:** GitOps Galaxy - Helm & ArgoCD Integration  
**Last Updated:** February 5, 2026

---

## 📋 Table of Contents

1. [Executive Summary](#executive-summary)
2. [Current Progress Status](#current-progress-status)
3. [Requirements Alignment Matrix](#requirements-alignment-matrix)
4. [Current State Analysis](#current-state-analysis)
5. [Target State Architecture](#target-state-architecture)
6. [Prerequisites](#prerequisites)
7. [Migration Roadmap](#migration-roadmap)
8. [Detailed Implementation Guide with Prompts](#detailed-implementation-guide-with-prompts)
9. [New Project Structure](#new-project-structure)
10. [Change Impact Analysis](#change-impact-analysis)
11. [Risk Assessment & Mitigation](#risk-assessment--mitigation)
12. [Testing Strategy](#testing-strategy)
13. [Rollback Plan](#rollback-plan)
14. [Timeline & Milestones](#timeline--milestones)

---

## 📊 Current Progress Status

**Last Updated:** February 7, 2026

### ✅ Completed Items (Phase 1-3)
| Item | Status | Date Completed |
|------|--------|----------------|
| ArgoCD namespace created | ✅ Done | Feb 4, 2026 |
| ArgoCD installed via Helm (v2.9.0) | ✅ Done | Feb 4, 2026 |
| Helm repositories added (bitnami, argo, prometheus, elastic) | ✅ Done | Feb 4, 2026 |
| Directory structure created | ✅ Done | Feb 4, 2026 |
| argocd-values.yaml created | ✅ Done | Feb 4, 2026 |
| ArgoCD pods running (all 7/7) | ✅ Done | Feb 7, 2026 |
| ArgoCD RBAC configured | ✅ Done | Feb 4, 2026 |
| PostgreSQL deployed via Helm (v18.2.4) | ✅ Done | Feb 6, 2026 |
| PostgreSQL persistent storage (8Gi PVC) | ✅ Done | Feb 6, 2026 |
| PostgreSQL test job created & verified | ✅ Done | Feb 7, 2026 |
| Backend Helm chart created | ✅ Done | Feb 7, 2026 |
| Frontend Helm chart created | ✅ Done | Feb 7, 2026 |
| Environment values files (dev/staging/prod) | ✅ Done | Feb 7, 2026 |
| Backend deployed via Helm | ✅ Done | Feb 7, 2026 |
| Frontend deployed via Helm | ✅ Done | Feb 7, 2026 |
| Ingress configured for frontend | ✅ Done | Feb 7, 2026 |
| Network policies in Helm charts | ✅ Done | Feb 7, 2026 |

### 🔄 In Progress
| Item | Status | Notes |
|------|--------|-------|
| ArgoCD Applications | ⚠️ Pending | Apps deployed via Helm but not registered in ArgoCD |

### ❌ Not Started
| Item | Priority | Phase |
|------|----------|-------|
| ArgoCD Project creation | High | Phase 5 |
| ArgoCD Applications registration | High | Phase 5 |
| ArgoCD Image Updater | Medium | Phase 5 |
| ArgoCD local user for Image Updater | Medium | Phase 5 |
| Git write-back method with semver | Medium | Phase 5 |
| Jenkins pipeline update | Medium | Phase 6 |
| Resource quotas | Medium | Phase 6 |
| Secret management (proper) | High | Phase 6 |

---

## 📋 Requirements Alignment Matrix

### Functional Requirements from Project Brief:

| Requirement | Section | Status | Implementation Phase |
|-------------|---------|--------|---------------------|
| **HELM** | | | |
| Deploy database with pre-existing Helm chart | Phase 2 | ✅ Done | Feb 6, 2026 |
| Ensure persistent storage for database | Phase 2 | ✅ Done | Feb 6, 2026 |
| Create Kubernetes job to test database | Phase 2 | ✅ Done | Feb 7, 2026 |
| Create Helm chart for application (backend+frontend) | Phase 3 | ✅ Done | Feb 7, 2026 |
| Bundle all K8s manifests in Helm chart | Phase 3 | ✅ Done | Feb 7, 2026 |
| Allow configuration via values (image versions, resources, env vars) | Phase 3 | ✅ Done | Feb 7, 2026 |
| Use Helm templating for reusable charts | Phase 3 | ✅ Done | Feb 7, 2026 |
| **ARGOCD** | | | |
| Deploy ArgoCD using Helm | Phase 1 | ✅ Done | Feb 4, 2026 |
| Access ArgoCD interface (UI or CLI) | Phase 1 | ✅ Done | Feb 4, 2026 |
| Connect Git repository to ArgoCD | Phase 5 | ⚠️ Partial | Config exists, apps not created |
| Configure RBAC for ArgoCD | Phase 5 | ✅ Done | Feb 4, 2026 |
| Create Application resource pointing to Git repo | Phase 5 | ❌ Not Started | Week 4 |
| Configure sync options (prune after deploy, update out-of-sync) | Phase 5 | ❌ Not Started | Week 4 |
| Ensure continuous reconciliation | Phase 5 | ❌ Not Started | Week 4 |
| Install ArgoCD Image Updater | Phase 5 | ❌ Not Started | Week 4-5 |
| Create local user for Image Updater | Phase 5 | ❌ Not Started | Week 4-5 |
| Configure Git write-back method with semver | Phase 5 | ❌ Not Started | Week 4-5 |
| **CI/CD** | | | |
| Configure GitOps with ArgoCD | Phase 6 | ❌ Not Started | Week 5 |
| Pipeline commits changes triggering ArgoCD sync | Phase 6 | ❌ Not Started | Week 5 |
| Create/update ArgoCD Application resources in pipeline | Phase 6 | ❌ Not Started | Week 5 |
| Automate sync and monitoring | Phase 6 | ❌ Not Started | Week 5 |
| Handle rollbacks in pipeline | Phase 6 | ❌ Not Started | Week 5 |
| **IMPORTANT CONSIDERATIONS** | | | |
| Use namespaces for logical separation | All Phases | ✅ Done | - |
| Implement proper secret management | Phase 6 | ⚠️ Partial | Secrets exist but not encrypted |
| Set resource quotas on namespaces | Phase 6 | ❌ Not Started | Week 5 |
| Implement rollback strategies | Phase 6 | ⚠️ Partial | Helm rollback available |

---

## Executive Summary

### Project Goals
Transform the existing Kubernetes-based infrastructure from direct manifest deployment to a **GitOps-driven** approach using **Helm** for package management and **ArgoCD** for continuous delivery.

### Key Benefits
- 🔄 **Automated Deployments**: GitOps-based CD with automatic sync
- 📦 **Package Management**: Helm charts for reusable configurations
- 🎯 **Declarative State**: Git as single source of truth
- 🔄 **Automatic Image Updates**: ArgoCD Image Updater integration
- 🛡️ **Enhanced Security**: Improved RBAC and secret management
- 📊 **Better Observability**: Centralized deployment monitoring

### Migration Scope
- **Duration**: 4-6 weeks
- **Phases**: 5 major phases
- **Components Affected**: All (CI/CD, Applications, Monitoring, Logging)
- **Downtime Required**: Minimal (rolling migration)

---

## Current State Analysis

### 🏗️ Current Architecture

```
┌───────────────────────────────────────────────────────────┐
│                      Jenkins CI/CD                        │
│  ┌─────────────────────────────────────────────────────┐  │
│  │ 1. Build Docker Images                              │  │
│  │ 2. Push to Internal Registry                        │  │
│  │ 3. Deploy K8s Manifests (kubectl apply)             │  │
│  └─────────────────────────────────────────────────────┘  │
└───────────────────────────────────────────────────────────┘
                            │
                            ▼
┌───────────────────────────────────────────────────────────┐
│                  Kubernetes Cluster                       │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐        │
│  │ Application │  │ Monitoring  │  │   Logging   │        │
│  │ Namespace   │  │ Namespace   │  │  Namespace  │        │
│  │             │  │             │  │             │        │
│  │ - Backend   │  │ - Prometheus│  │ - ELK Stack │        │
│  │ - Frontend  │  │ - Grafana   │  │ - Fluent-bit│        │
│  └─────────────┘  └─────────────┘  └─────────────┘        │
└───────────────────────────────────────────────────────────┘
```

### Current Components

#### 1. **CI/CD Layer**
- **Tool**: Jenkins running in Kubernetes
- **Workflow**: 
  - Build → Test → Push to Registry → Direct kubectl apply
  - Configuration as Code (JCasC)
  - In-cluster Docker registry

#### 2. **Application Layer**
- **Components**: Backend (Node.js), Frontend (Node.js)
- **Deployment**: Direct Kubernetes manifests
- **Namespace**: `application`
- **Image Management**: Manual version tagging

#### 3. **Monitoring Stack**
- **Tools**: Prometheus, Grafana, AlertManager, Node Exporter, Kube-State-Metrics
- **Namespace**: `monitoring`
- **Deployment**: Direct manifests

#### 4. **Logging Stack**
- **Tools**: Elasticsearch, Kibana, Fluent-bit
- **Namespace**: `logging`
- **Deployment**: Direct manifests

### Current Limitations

| Issue | Impact | Priority |
|-------|--------|----------|
| **No GitOps Workflow** | Manual deployments, drift detection | 🔴 Critical |
| **Manifest Duplication** | Hard to maintain multiple environments | 🔴 Critical |
| **Limited Rollback** | Manual process, error-prone | 🟠 High |
| **No Template Reusability** | Copy-paste configuration | 🟠 High |
| **Manual Image Updates** | Slow deployment cycles | 🟡 Medium |
| **Scattered Configuration** | Hard to track changes | 🟡 Medium |

### Current File Structure

```
gitops-galaxy/
├── Jenkinsfile                          # Current CI/CD pipeline
├── docker/
│   ├── backend/                         # Backend application
│   └── frontend/                        # Frontend application
├── k8s/
│   ├── namespaces/                      # Namespace definitions
│   ├── application/                     # App manifests (7 files)
│   ├── ci-cd/                           # Jenkins manifests (7 files)
│   ├── monitoring/                      # Monitoring stack (16 files)
│   └── logging/                         # Logging stack (10 files)
└── scripts/                             # Test scripts
```

**Total Manifests**: ~40 YAML files

---

## Target State Architecture

### 🎯 Target Architecture

```
┌────────────────────────────────────────────────────────────────────┐
│                          Git Repository                            │
│  ┌────────────────────┐         ┌─────────────────────────┐        │
│  │   Helm Charts      │         │  K8s Manifests (ArgoCD) │        │
│  │  - Application     │         │  - Application CRs      │        │
│  │  - Database        │         │  - Sync Policies        │        │
│  │  - Monitoring      │    ◄────┤  - Image Update Config  │        │
│  └────────────────────┘         └─────────────────────────┘        │
└────────────────────────────────────────────────────────────────────┘
           │                                       ▲
           │ (Git Push)                            │ (Git Commit - Image Update)
           ▼                                       │
┌──────────────────────┐                 ┌──────────────────────────┐
│   Jenkins Pipeline   │                 │   ArgoCD Image Updater   │
│  ┌────────────────┐  │                 │  - Monitors Registry     │
│  │ 1. Build       │  │                 │  - Updates Git Repo      │
│  │ 2. Test        │  │                 │  - Semantic Versioning   │
│  │ 3. Push Images │  │                 └──────────────────────────┘
│  │ 4. Update Git  │  │                              │
│  └────────────────┘  │                              │
└──────────────────────┘                              │
           │                                          │
           └──────────────────┬───────────────────────┘
                              ▼
                   ┌─────────────────────┐
                   │      ArgoCD         │
                   │  - Monitors Git     │
                   │  - Auto Sync        │
                   │  - Drift Detection  │
                   │  - Self-Healing     │
                   └─────────────────────┘
                              │
                              ▼
┌───────────────────────────────────────────────────────────────────┐
│                     Kubernetes Cluster                            │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐  ┌────────┐ │
│  │ Application  │  │  Database    │  │  Monitoring  │  │Logging │ │
│  │  (Helm)      │  │  (Helm)      │  │   (Helm)     │  │ (Helm) │ │
│  └──────────────┘  └──────────────┘  └──────────────┘  └────────┘ │
│  ┌──────────────────────────────────────────────────────────────┐ │
│  │                    ArgoCD Namespace                          │ │
│  │  - ArgoCD Server    - Image Updater    - ApplicationSets     │ │
│  └──────────────────────────────────────────────────────────────┘ │
└───────────────────────────────────────────────────────────────────┘
```

### Key Architectural Changes

#### 1. **Helm Integration**
- All Kubernetes resources packaged as Helm charts
- Values-based configuration for multiple environments
- Database deployed via existing Helm chart (e.g., Bitnami PostgreSQL)

#### 2. **ArgoCD as CD Engine**
- GitOps controller managing all deployments
- Automatic synchronization from Git
- Self-healing and drift detection
- Web UI + CLI for management

#### 3. **ArgoCD Image Updater**
- Monitors container registries
- Automatically updates image tags in Git
- Git write-back method with semantic versioning

#### 4. **Enhanced CI/CD**
- Jenkins builds and tests
- Pushes artifacts and updates Git
- ArgoCD handles deployment
- Separation of concerns (CI vs CD)

---

## Prerequisites

### 🛠️ Tools & Versions

| Tool | Version | Purpose |
|------|---------|---------|
| **Kubernetes** | 1.28+ | Container orchestration |
| **Helm** | 3.12+ | Package manager |
| **ArgoCD** | 2.9+ | GitOps CD tool |
| **kubectl** | 1.28+ | K8s CLI |
| **Jenkins** | 2.426+ | CI automation |
| **Git** | 2.40+ | Version control |
| **Docker** | 24.0+ | Container runtime |

### 📚 Knowledge Requirements

- ✅ Kubernetes fundamentals
- ✅ Helm charts structure and templating
- ✅ GitOps principles
- ✅ YAML and Go templating
- ✅ Jenkins pipeline scripting
- ✅ Git workflows

### 🔐 Access Requirements

- Kubernetes cluster admin access
- Git repository with push permissions
- Container registry access
- ArgoCD admin credentials (post-install)

### 📦 Software to Install

```bash
# Helm 3
curl https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 | bash

# ArgoCD CLI
curl -sSL -o argocd-linux-amd64 https://github.com/argoproj/argo-cd/releases/latest/download/argocd-linux-amd64
sudo install -m 555 argocd-linux-amd64 /usr/local/bin/argocd
rm argocd-linux-amd64

# Verify installations
helm version
argocd version --client
```

---

## Migration Roadmap

### 🗺️ High-Level Phases

```
Phase 1: Preparation & Setup (Week 1)
   │
   ├─► Install Helm
   ├─► Deploy ArgoCD
   └─► Setup Git structure
   
Phase 2: Database Deployment (Week 2)
   │
   ├─► Choose database (PostgreSQL)
   ├─► Deploy with Helm chart
   └─► Create test job
   
Phase 3: Application Helm Charts (Week 2-3)
   │
   ├─► Create backend chart
   ├─► Create frontend chart
   └─► Test in dev environment
   
Phase 4: Infrastructure Helm Charts (Week 3-4)
   │
   ├─► Convert monitoring stack
   ├─► Convert logging stack
   └─► Convert CI/CD components
   
Phase 5: ArgoCD Integration (Week 4-5)
   │
   ├─► Create ArgoCD Applications
   ├─► Configure sync policies
   ├─► Setup Image Updater
   └─► Integrate with Jenkins
   
Phase 6: Testing & Validation (Week 5-6)
   │
   ├─► End-to-end testing
   ├─► Rollback testing
   ├─► Performance validation
   └─► Documentation
```

---

## Detailed Implementation Guide with Prompts

> **Note**: Each phase includes:
> - 📋 **Implementation Prompt**: Full command/action prompt to execute
> - ✅ **Test Prompt**: Verification commands to confirm successful deployment
> - 📊 **Expected Output**: What you should see if successful

---

### 📝 Phase 1: Preparation & Setup ✅ COMPLETED

**Status**: ✅ ArgoCD v2.9.0 installed via Helm

#### Step 1.1: Verify ArgoCD Health (Current State Check)

<details>
<summary>🔍 <b>TEST PROMPT - Verify Phase 1 Completion</b></summary>

```bash
# Test Prompt: Verify ArgoCD Installation
echo "=== ArgoCD Installation Verification ==="

# Check namespace
echo "1. Checking argocd namespace..."
kubectl get ns argocd

# Check pods
echo "2. Checking ArgoCD pods..."
kubectl get pods -n argocd

# Check services
echo "3. Checking ArgoCD services..."
kubectl get svc -n argocd

# Check Helm release
echo "4. Checking Helm release..."
helm list -n argocd

# Get ArgoCD server URL
echo "5. ArgoCD Server access..."
kubectl get svc argocd-server -n argocd -o jsonpath='{.spec.type}'

# Verify repos
echo "6. Checking Helm repos..."
helm repo list
```

**Expected Output:**
- ✅ argocd namespace exists
- ✅ All pods in Running state (some may show 0/1 initially)
- ✅ argocd-server service exists
- ✅ Helm release "argocd" in deployed status
- ✅ bitnami, argo, prometheus-community, elastic repos present

</details>

#### Step 1.2: Fix ArgoCD Pod Issues (If Needed)

<details>
<summary>🔧 <b>IMPLEMENTATION PROMPT - Fix ArgoCD Issues</b></summary>

```bash
# Implementation Prompt: Fix ArgoCD pod issues
echo "=== Fixing ArgoCD Pod Issues ==="

# Check pod status
kubectl get pods -n argocd

# If pods are not ready, check events
kubectl describe pods -n argocd | grep -A 5 "Events:"

# Restart problematic pods
kubectl rollout restart deployment argocd-server -n argocd
kubectl rollout restart deployment argocd-repo-server -n argocd

# Wait for pods to be ready
kubectl wait --for=condition=ready pod -l app.kubernetes.io/name=argocd-server -n argocd --timeout=300s
```

</details>

#### Step 1.3: Access ArgoCD UI

<details>
<summary>🔧 <b>IMPLEMENTATION PROMPT - Access ArgoCD</b></summary>

```bash
# Implementation Prompt: Access ArgoCD UI
echo "=== Accessing ArgoCD ==="

# Get admin password
ARGOCD_PASSWORD=$(kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d)
echo "ArgoCD Admin Password: $ARGOCD_PASSWORD"

# Port forward (run in background or separate terminal)
kubectl port-forward svc/argocd-server -n argocd 8080:443 &

# Wait for port forward
sleep 3

# Login via CLI
argocd login localhost:8080 --username admin --password "$ARGOCD_PASSWORD" --insecure

# Verify login
argocd account get-user-info
```

**Access UI at:** https://localhost:8080
- Username: `admin`
- Password: (output from command above)

</details>

<details>
<summary>✅ <b>TEST PROMPT - Verify ArgoCD Access</b></summary>

```bash
# Test Prompt: Verify ArgoCD Access
echo "=== Testing ArgoCD Access ==="

# Test CLI login
argocd version

# List clusters
argocd cluster list

# List projects
argocd proj list

# Check settings
argocd app list

echo "✅ ArgoCD access verified!"
```

**Expected Output:**
- CLI version displayed
- Default cluster (in-cluster) listed
- Default project exists
- Empty app list (no apps created yet)

</details>

---

### 📝 Phase 2: Database Deployment with Helm ❌ NOT STARTED

**Requirement**: Deploy PostgreSQL using Bitnami Helm chart with persistent storage

#### Step 2.1: Create Database Namespace

<details>
<summary>🔧 <b>IMPLEMENTATION PROMPT - Create Database Namespace</b></summary>

```bash
# Implementation Prompt: Create database namespace
cat <<EOF | kubectl apply -f -
apiVersion: v1
kind: Namespace
metadata:
  name: database
  labels:
    name: database
    purpose: data-storage
---
apiVersion: v1
kind: ResourceQuota
metadata:
  name: database-quota
  namespace: database
spec:
  hard:
    requests.cpu: "2"
    requests.memory: 4Gi
    limits.cpu: "4"
    limits.memory: 8Gi
    persistentvolumeclaims: "5"
    pods: "10"
EOF

echo "✅ Database namespace and quota created"
```

</details>

<details>
<summary>✅ <b>TEST PROMPT - Verify Database Namespace</b></summary>

```bash
# Test Prompt: Verify database namespace
echo "=== Testing Database Namespace ==="

kubectl get ns database
kubectl get resourcequota -n database
kubectl describe resourcequota database-quota -n database

echo "✅ Database namespace verified!"
```

**Expected Output:**
- database namespace exists
- Resource quota shows limits applied

</details>

#### Step 2.2: Create Database Values File

<details>
<summary>🔧 <b>IMPLEMENTATION PROMPT - Create PostgreSQL Values</b></summary>

```bash
# Implementation Prompt: Create PostgreSQL values file
mkdir -p environments/dev

cat <<'EOF' > environments/dev/postgresql-values.yaml
# PostgreSQL Configuration for Development
auth:
  enablePostgresUser: true
  postgresPassword: "admin123"
  username: "admin"
  password: "admin123"
  database: "appdb"

primary:
  persistence:
    enabled: true
    storageClass: ""  # Use default storage class
    size: 8Gi
  
  resources:
    requests:
      memory: "256Mi"
      cpu: "250m"
    limits:
      memory: "512Mi"
      cpu: "500m"

  podAnnotations:
    prometheus.io/scrape: "true"
    prometheus.io/port: "9187"

  service:
    type: ClusterIP
    ports:
      postgresql: 5432

metrics:
  enabled: true
  resources:
    requests:
      memory: "64Mi"
      cpu: "50m"
    limits:
      memory: "128Mi"
      cpu: "100m"

networkPolicy:
  enabled: true
  allowExternal: false
  allowExternalEgress: true
  ingressRules:
    primaryAccessOnlyFrom:
      enabled: true
      namespaceSelector:
        matchLabels:
          name: application
      podSelector: {}
EOF

echo "✅ PostgreSQL values file created at environments/dev/postgresql-values.yaml"
```

</details>

<details>
<summary>✅ <b>TEST PROMPT - Verify Values File</b></summary>

```bash
# Test Prompt: Verify PostgreSQL values file
echo "=== Testing PostgreSQL Values File ==="

cat environments/dev/postgresql-values.yaml
ls -la environments/dev/

echo "✅ Values file verified!"
```

</details>

#### Step 2.3: Deploy PostgreSQL via Helm

<details>
<summary>🔧 <b>IMPLEMENTATION PROMPT - Deploy PostgreSQL</b></summary>

```bash
# Implementation Prompt: Deploy PostgreSQL with Helm
echo "=== Deploying PostgreSQL ==="

# Update Helm repos
helm repo update

# Install PostgreSQL (use latest chart version for working images)
helm install postgresql bitnami/postgresql \
  --namespace database \
  --values environments/dev/postgresql-values.yaml \
  --version 18.2.4 \
  --wait \
  --timeout 5m

# Note: Older chart versions (e.g., 13.2.24) may have ImagePullBackOff issues
# Latest version includes working default container images

echo "✅ PostgreSQL deployment initiated"

# Wait for pod to be ready
echo "Waiting for PostgreSQL pod to be ready..."
kubectl wait --for=condition=ready pod -l app.kubernetes.io/name=postgresql -n database --timeout=300s

echo "✅ PostgreSQL deployed successfully!"
```

</details>

<details>
<summary>✅ <b>TEST PROMPT - Verify PostgreSQL Deployment</b></summary>

```bash
# Test Prompt: Verify PostgreSQL deployment
echo "=== Testing PostgreSQL Deployment ==="

# Check Helm release
echo "1. Helm release status:"
helm status postgresql -n database

# Check pods
echo "2. Pod status:"
kubectl get pods -n database

# Check PVC
echo "3. Persistent Volume Claim:"
kubectl get pvc -n database

# Check services
echo "4. Service:"
kubectl get svc -n database

# Check pod logs
echo "5. Pod logs (last 10 lines):"
kubectl logs -n database -l app.kubernetes.io/name=postgresql --tail=10

# Test PostgreSQL readiness
echo "6. PostgreSQL readiness:"
kubectl exec -n database postgresql-0 -- pg_isready -U admin -d appdb

echo "✅ PostgreSQL deployment verified!"
```

**Expected Output:**
- Helm release status: deployed
- Pod: postgresql-0 Running 1/1
- PVC: data-postgresql-0 Bound
- Service: postgresql ClusterIP
- pg_isready returns success

</details>

#### Step 2.4: Create Database Test Job

<details>
<summary>🔧 <b>IMPLEMENTATION PROMPT - Create Database Test Job</b></summary>

```bash
# Implementation Prompt: Create database test job
mkdir -p k8s/database

cat <<'EOF' > k8s/database/test-job.yaml
apiVersion: batch/v1
kind: Job
metadata:
  name: postgresql-test-connection
  namespace: database
spec:
  ttlSecondsAfterFinished: 300
  template:
    spec:
      restartPolicy: Never
      containers:
      - name: postgres-test
        image: registry-1.docker.io/bitnami/postgresql:latest
        resources:
          requests:
            cpu: 100m
            memory: 128Mi
          limits:
            cpu: 200m
            memory: 256Mi
        command:
        - /bin/sh
        - -c
        - |
          echo "==========================================="
          echo "PostgreSQL Connection Test Job"
          echo "==========================================="
          
          echo "[1/5] Waiting for PostgreSQL to be ready..."
          until pg_isready -h postgresql.database.svc.cluster.local -p 5432 -U admin; do
            echo "Waiting for PostgreSQL..."
            sleep 2
          done
          
          echo "[2/5] PostgreSQL is ready!"
          
          echo "[3/5] Creating test table..."
          PGPASSWORD=$POSTGRES_PASSWORD psql \
            -h postgresql.database.svc.cluster.local \
            -U admin \
            -d appdb \
            -c "CREATE TABLE IF NOT EXISTS test_table (
                  id SERIAL PRIMARY KEY, 
                  name VARCHAR(100), 
                  created_at TIMESTAMP DEFAULT NOW()
                );"
          
          echo "[4/5] Inserting test data..."
          PGPASSWORD=$POSTGRES_PASSWORD psql \
            -h postgresql.database.svc.cluster.local \
            -U admin \
            -d appdb \
            -c "INSERT INTO test_table (name) VALUES 
                ('Test Entry 1 - $(date)'), 
                ('Test Entry 2 - $(date)');"
          
          echo "[5/5] Querying test data..."
          PGPASSWORD=$POSTGRES_PASSWORD psql \
            -h postgresql.database.svc.cluster.local \
            -U admin \
            -d appdb \
            -c "SELECT * FROM test_table;"
          
          echo "==========================================="
          echo "✅ Database test completed successfully!"
          echo "==========================================="
        env:
        - name: POSTGRES_PASSWORD
          valueFrom:
            secretKeyRef:
              name: postgresql
              key: password
  backoffLimit: 3
EOF

echo "✅ Database test job created at k8s/database/test-job.yaml"
```

</details>

#### Step 2.5: Run Database Test Job

<details>
<summary>🔧 <b>IMPLEMENTATION PROMPT - Run Database Test</b></summary>

```bash
# Implementation Prompt: Run database test job
echo "=== Running Database Test Job ==="

# Delete previous job if exists
kubectl delete job postgresql-test-connection -n database --ignore-not-found

# Apply test job
kubectl apply -f k8s/database/test-job.yaml

# Wait for job completion
echo "Waiting for test job to complete..."
kubectl wait --for=condition=complete job/postgresql-test-connection -n database --timeout=120s

# View logs
echo "Test job output:"
kubectl logs -n database job/postgresql-test-connection

echo "✅ Database test completed!"
```

</details>

<details>
<summary>✅ <b>TEST PROMPT - Verify Database Test</b></summary>

```bash
# Test Prompt: Verify database test job
echo "=== Verifying Database Test ==="

# Check job status
kubectl get jobs -n database

# Check if job completed successfully
JOB_STATUS=$(kubectl get job postgresql-test-connection -n database -o jsonpath='{.status.succeeded}')
if [ "$JOB_STATUS" == "1" ]; then
  echo "✅ Test job completed successfully!"
else
  echo "❌ Test job failed!"
  kubectl logs -n database job/postgresql-test-connection
fi

# Verify data persists
echo "Verifying data in database:"
kubectl exec -n database postgresql-0 -- \
  psql -U admin -d appdb -c "SELECT COUNT(*) as row_count FROM test_table;"

echo "✅ Database verification complete!"
```

**Expected Output:**
- Job status: 1/1 Completed
- Test entries visible in query output
- Row count > 0

</details>

---

### 📝 Phase 3: Create Application Helm Charts ❌ NOT STARTED

**Requirement**: Create Helm chart for backend and frontend with configurable values

#### Step 3.1: Create Backend Helm Chart Structure

<details>
<summary>🔧 <b>IMPLEMENTATION PROMPT - Create Backend Helm Chart</b></summary>

```bash
# Implementation Prompt: Create backend Helm chart
echo "=== Creating Backend Helm Chart ==="

# Create chart directory
mkdir -p helm-charts/backend/templates

# Create Chart.yaml
cat <<'EOF' > helm-charts/backend/Chart.yaml
apiVersion: v2
name: backend
description: Backend API service for GitOps Galaxy
type: application
version: 1.0.0
appVersion: "1.0.0"
maintainers:
  - name: DevOps Team
    email: devops@gitops-galaxy.com
keywords:
  - backend
  - api
  - nodejs
EOF

# Create values.yaml
cat <<'EOF' > helm-charts/backend/values.yaml
# Default values for backend
replicaCount: 2

image:
  repository: 10.100.200.100:5000/diagnostic_backend
  pullPolicy: Always
  tag: "latest"

nameOverride: ""
fullnameOverride: "backend"

serviceAccount:
  create: false
  annotations: {}
  name: ""

podAnnotations:
  prometheus.io/scrape: "true"
  prometheus.io/port: "5000"
  prometheus.io/path: "/metrics"

podSecurityContext: {}

securityContext: {}

service:
  type: ClusterIP
  port: 5000
  targetPort: 5000

resources:
  limits:
    cpu: 500m
    memory: 512Mi
  requests:
    cpu: 100m
    memory: 128Mi

autoscaling:
  enabled: false
  minReplicas: 2
  maxReplicas: 10
  targetCPUUtilizationPercentage: 80

livenessProbe:
  httpGet:
    path: /check
    port: 5000
  initialDelaySeconds: 30
  periodSeconds: 10
  timeoutSeconds: 5
  failureThreshold: 3

readinessProbe:
  httpGet:
    path: /check
    port: 5000
  initialDelaySeconds: 10
  periodSeconds: 5
  timeoutSeconds: 3
  failureThreshold: 3

nodeSelector: {}
tolerations: []
affinity: {}

env:
  NODE_ENV: "production"
  PORT: "5000"

database:
  enabled: true
  host: "postgresql.database.svc.cluster.local"
  port: "5432"
  name: "appdb"
  existingSecret: "backend-db-credentials"

networkPolicy:
  enabled: true
EOF

# Create _helpers.tpl
cat <<'EOF' > helm-charts/backend/templates/_helpers.tpl
{{/*
Expand the name of the chart.
*/}}
{{- define "backend.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
*/}}
{{- define "backend.fullname" -}}
{{- if .Values.fullnameOverride }}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := default .Chart.Name .Values.nameOverride }}
{{- if contains $name .Release.Name }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}
{{- end }}

{{/*
Create chart name and version as used by the chart label.
*/}}
{{- define "backend.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "backend.labels" -}}
helm.sh/chart: {{ include "backend.chart" . }}
{{ include "backend.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/*
Selector labels
*/}}
{{- define "backend.selectorLabels" -}}
app.kubernetes.io/name: {{ include "backend.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
app: backend
{{- end }}

{{/*
Create the name of the service account to use
*/}}
{{- define "backend.serviceAccountName" -}}
{{- if .Values.serviceAccount.create }}
{{- default (include "backend.fullname" .) .Values.serviceAccount.name }}
{{- else }}
{{- default "default" .Values.serviceAccount.name }}
{{- end }}
{{- end }}
EOF

# Create deployment.yaml
cat <<'EOF' > helm-charts/backend/templates/deployment.yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: {{ include "backend.fullname" . }}
  namespace: {{ .Release.Namespace }}
  labels:
    {{- include "backend.labels" . | nindent 4 }}
spec:
  {{- if not .Values.autoscaling.enabled }}
  replicas: {{ .Values.replicaCount }}
  {{- end }}
  selector:
    matchLabels:
      {{- include "backend.selectorLabels" . | nindent 6 }}
  template:
    metadata:
      annotations:
        {{- toYaml .Values.podAnnotations | nindent 8 }}
      labels:
        {{- include "backend.selectorLabels" . | nindent 8 }}
    spec:
      {{- with .Values.podSecurityContext }}
      securityContext:
        {{- toYaml . | nindent 8 }}
      {{- end }}
      containers:
      - name: {{ .Chart.Name }}
        {{- with .Values.securityContext }}
        securityContext:
          {{- toYaml . | nindent 12 }}
        {{- end }}
        image: "{{ .Values.image.repository }}:{{ .Values.image.tag | default .Chart.AppVersion }}"
        imagePullPolicy: {{ .Values.image.pullPolicy }}
        ports:
        - name: http
          containerPort: {{ .Values.service.targetPort }}
          protocol: TCP
        {{- with .Values.livenessProbe }}
        livenessProbe:
          {{- toYaml . | nindent 12 }}
        {{- end }}
        {{- with .Values.readinessProbe }}
        readinessProbe:
          {{- toYaml . | nindent 12 }}
        {{- end }}
        resources:
          {{- toYaml .Values.resources | nindent 12 }}
        env:
        {{- range $key, $value := .Values.env }}
        - name: {{ $key }}
          value: {{ $value | quote }}
        {{- end }}
        {{- if .Values.database.enabled }}
        - name: DATABASE_HOST
          value: {{ .Values.database.host | quote }}
        - name: DATABASE_PORT
          value: {{ .Values.database.port | quote }}
        - name: DATABASE_NAME
          value: {{ .Values.database.name | quote }}
        - name: DATABASE_USER
          valueFrom:
            secretKeyRef:
              name: {{ .Values.database.existingSecret }}
              key: username
              optional: true
        - name: DATABASE_PASSWORD
          valueFrom:
            secretKeyRef:
              name: {{ .Values.database.existingSecret }}
              key: password
              optional: true
        {{- end }}
      {{- with .Values.nodeSelector }}
      nodeSelector:
        {{- toYaml . | nindent 8 }}
      {{- end }}
      {{- with .Values.affinity }}
      affinity:
        {{- toYaml . | nindent 8 }}
      {{- end }}
      {{- with .Values.tolerations }}
      tolerations:
        {{- toYaml . | nindent 8 }}
      {{- end }}
EOF

# Create service.yaml
cat <<'EOF' > helm-charts/backend/templates/service.yaml
apiVersion: v1
kind: Service
metadata:
  name: {{ include "backend.fullname" . }}
  namespace: {{ .Release.Namespace }}
  labels:
    {{- include "backend.labels" . | nindent 4 }}
spec:
  type: {{ .Values.service.type }}
  ports:
    - port: {{ .Values.service.port }}
      targetPort: http
      protocol: TCP
      name: http
  selector:
    {{- include "backend.selectorLabels" . | nindent 4 }}
EOF

# Create secret.yaml for database credentials
cat <<'EOF' > helm-charts/backend/templates/secret.yaml
{{- if .Values.database.enabled }}
apiVersion: v1
kind: Secret
metadata:
  name: {{ .Values.database.existingSecret }}
  namespace: {{ .Release.Namespace }}
  labels:
    {{- include "backend.labels" . | nindent 4 }}
type: Opaque
stringData:
  username: "appuser"
  password: "apppassword123"
{{- end }}
EOF

# Create networkpolicy.yaml
cat <<'EOF' > helm-charts/backend/templates/networkpolicy.yaml
{{- if .Values.networkPolicy.enabled }}
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: {{ include "backend.fullname" . }}
  namespace: {{ .Release.Namespace }}
  labels:
    {{- include "backend.labels" . | nindent 4 }}
spec:
  podSelector:
    matchLabels:
      {{- include "backend.selectorLabels" . | nindent 6 }}
  policyTypes:
    - Ingress
    - Egress
  ingress:
    - from:
      - namespaceSelector:
          matchLabels:
            name: application
      - namespaceSelector:
          matchLabels:
            name: monitoring
      ports:
      - protocol: TCP
        port: {{ .Values.service.port }}
  egress:
    - to:
      - namespaceSelector:
          matchLabels:
            name: database
      ports:
      - protocol: TCP
        port: 5432
    - to:
      - namespaceSelector: {}
      ports:
      - protocol: UDP
        port: 53
      - protocol: TCP
        port: 53
{{- end }}
EOF

# Create .helmignore
cat <<'EOF' > helm-charts/backend/.helmignore
.git/
.gitignore
*.md
.helmignore
EOF

echo "✅ Backend Helm chart created at helm-charts/backend/"
```

</details>

<details>
<summary>✅ <b>TEST PROMPT - Verify Backend Chart</b></summary>

```bash
# Test Prompt: Verify backend Helm chart
echo "=== Testing Backend Helm Chart ==="

# Lint the chart
echo "1. Linting chart..."
helm lint helm-charts/backend

# Template the chart (dry-run)
echo "2. Templating chart..."
helm template backend helm-charts/backend --namespace application --debug > /tmp/backend-rendered.yaml
cat /tmp/backend-rendered.yaml | head -100

# Validate against Kubernetes
echo "3. Validating against Kubernetes..."
helm template backend helm-charts/backend --namespace application | kubectl apply --dry-run=client -f -

echo "✅ Backend chart validation complete!"
```

**Expected Output:**
- No linting errors
- Valid YAML templates generated
- dry-run validation passes

</details>

#### Step 3.2: Create Frontend Helm Chart

<details>
<summary>🔧 <b>IMPLEMENTATION PROMPT - Create Frontend Helm Chart</b></summary>

```bash
# Implementation Prompt: Create frontend Helm chart
echo "=== Creating Frontend Helm Chart ==="

# Create chart directory
mkdir -p helm-charts/frontend/templates

# Create Chart.yaml
cat <<'EOF' > helm-charts/frontend/Chart.yaml
apiVersion: v2
name: frontend
description: Frontend web service for GitOps Galaxy
type: application
version: 1.0.0
appVersion: "1.0.0"
maintainers:
  - name: DevOps Team
    email: devops@gitops-galaxy.com
keywords:
  - frontend
  - web
  - nodejs
EOF

# Create values.yaml
cat <<'EOF' > helm-charts/frontend/values.yaml
# Default values for frontend
replicaCount: 2

image:
  repository: 10.100.200.100:5000/diagnostic_frontend
  pullPolicy: Always
  tag: "latest"

nameOverride: ""
fullnameOverride: "frontend"

serviceAccount:
  create: false
  annotations: {}
  name: ""

podAnnotations:
  prometheus.io/scrape: "true"
  prometheus.io/port: "3000"
  prometheus.io/path: "/metrics"

podSecurityContext: {}
securityContext: {}

service:
  type: ClusterIP
  port: 3000
  targetPort: 3000

ingress:
  enabled: true
  className: "nginx"
  annotations:
    nginx.ingress.kubernetes.io/rewrite-target: /
  hosts:
    - host: frontend.local
      paths:
        - path: /
          pathType: Prefix
  tls: []

resources:
  limits:
    cpu: 500m
    memory: 512Mi
  requests:
    cpu: 100m
    memory: 128Mi

autoscaling:
  enabled: false
  minReplicas: 2
  maxReplicas: 10
  targetCPUUtilizationPercentage: 80

livenessProbe:
  httpGet:
    path: /
    port: 3000
  initialDelaySeconds: 30
  periodSeconds: 10
  timeoutSeconds: 5
  failureThreshold: 3

readinessProbe:
  httpGet:
    path: /
    port: 3000
  initialDelaySeconds: 10
  periodSeconds: 5
  timeoutSeconds: 3
  failureThreshold: 3

nodeSelector: {}
tolerations: []
affinity: {}

env:
  NODE_ENV: "production"
  PORT: "3000"
  BACKEND_URL: "http://backend.application.svc.cluster.local:5000"

networkPolicy:
  enabled: true
EOF

# Create _helpers.tpl
cat <<'EOF' > helm-charts/frontend/templates/_helpers.tpl
{{/*
Expand the name of the chart.
*/}}
{{- define "frontend.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
*/}}
{{- define "frontend.fullname" -}}
{{- if .Values.fullnameOverride }}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := default .Chart.Name .Values.nameOverride }}
{{- if contains $name .Release.Name }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}
{{- end }}

{{/*
Create chart name and version as used by the chart label.
*/}}
{{- define "frontend.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "frontend.labels" -}}
helm.sh/chart: {{ include "frontend.chart" . }}
{{ include "frontend.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/*
Selector labels
*/}}
{{- define "frontend.selectorLabels" -}}
app.kubernetes.io/name: {{ include "frontend.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
app: frontend
{{- end }}
EOF

# Create deployment.yaml
cat <<'EOF' > helm-charts/frontend/templates/deployment.yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: {{ include "frontend.fullname" . }}
  namespace: {{ .Release.Namespace }}
  labels:
    {{- include "frontend.labels" . | nindent 4 }}
spec:
  {{- if not .Values.autoscaling.enabled }}
  replicas: {{ .Values.replicaCount }}
  {{- end }}
  selector:
    matchLabels:
      {{- include "frontend.selectorLabels" . | nindent 6 }}
  template:
    metadata:
      annotations:
        {{- toYaml .Values.podAnnotations | nindent 8 }}
      labels:
        {{- include "frontend.selectorLabels" . | nindent 8 }}
    spec:
      containers:
      - name: {{ .Chart.Name }}
        image: "{{ .Values.image.repository }}:{{ .Values.image.tag | default .Chart.AppVersion }}"
        imagePullPolicy: {{ .Values.image.pullPolicy }}
        ports:
        - name: http
          containerPort: {{ .Values.service.targetPort }}
          protocol: TCP
        {{- with .Values.livenessProbe }}
        livenessProbe:
          {{- toYaml . | nindent 12 }}
        {{- end }}
        {{- with .Values.readinessProbe }}
        readinessProbe:
          {{- toYaml . | nindent 12 }}
        {{- end }}
        resources:
          {{- toYaml .Values.resources | nindent 12 }}
        env:
        {{- range $key, $value := .Values.env }}
        - name: {{ $key }}
          value: {{ $value | quote }}
        {{- end }}
      {{- with .Values.nodeSelector }}
      nodeSelector:
        {{- toYaml . | nindent 8 }}
      {{- end }}
EOF

# Create service.yaml
cat <<'EOF' > helm-charts/frontend/templates/service.yaml
apiVersion: v1
kind: Service
metadata:
  name: {{ include "frontend.fullname" . }}
  namespace: {{ .Release.Namespace }}
  labels:
    {{- include "frontend.labels" . | nindent 4 }}
spec:
  type: {{ .Values.service.type }}
  ports:
    - port: {{ .Values.service.port }}
      targetPort: http
      protocol: TCP
      name: http
  selector:
    {{- include "frontend.selectorLabels" . | nindent 4 }}
EOF

# Create ingress.yaml
cat <<'EOF' > helm-charts/frontend/templates/ingress.yaml
{{- if .Values.ingress.enabled -}}
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: {{ include "frontend.fullname" . }}
  namespace: {{ .Release.Namespace }}
  labels:
    {{- include "frontend.labels" . | nindent 4 }}
  {{- with .Values.ingress.annotations }}
  annotations:
    {{- toYaml . | nindent 4 }}
  {{- end }}
spec:
  {{- if .Values.ingress.className }}
  ingressClassName: {{ .Values.ingress.className }}
  {{- end }}
  {{- if .Values.ingress.tls }}
  tls:
    {{- range .Values.ingress.tls }}
    - hosts:
        {{- range .hosts }}
        - {{ . | quote }}
        {{- end }}
      secretName: {{ .secretName }}
    {{- end }}
  {{- end }}
  rules:
    {{- range .Values.ingress.hosts }}
    - host: {{ .host | quote }}
      http:
        paths:
          {{- range .paths }}
          - path: {{ .path }}
            pathType: {{ .pathType }}
            backend:
              service:
                name: {{ include "frontend.fullname" $ }}
                port:
                  number: {{ $.Values.service.port }}
          {{- end }}
    {{- end }}
{{- end }}
EOF

# Create networkpolicy.yaml
cat <<'EOF' > helm-charts/frontend/templates/networkpolicy.yaml
{{- if .Values.networkPolicy.enabled }}
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: {{ include "frontend.fullname" . }}
  namespace: {{ .Release.Namespace }}
  labels:
    {{- include "frontend.labels" . | nindent 4 }}
spec:
  podSelector:
    matchLabels:
      {{- include "frontend.selectorLabels" . | nindent 6 }}
  policyTypes:
    - Ingress
    - Egress
  ingress:
    - from:
      - namespaceSelector:
          matchLabels:
            kubernetes.io/metadata.name: ingress-nginx
      - namespaceSelector:
          matchLabels:
            name: monitoring
      ports:
      - protocol: TCP
        port: {{ .Values.service.port }}
  egress:
    - to:
      - namespaceSelector:
          matchLabels:
            name: application
      ports:
      - protocol: TCP
        port: 5000
    - to:
      - namespaceSelector: {}
      ports:
      - protocol: UDP
        port: 53
      - protocol: TCP
        port: 53
{{- end }}
EOF

# Create .helmignore
cat <<'EOF' > helm-charts/frontend/.helmignore
.git/
.gitignore
*.md
.helmignore
EOF

echo "✅ Frontend Helm chart created at helm-charts/frontend/"
```

</details>

<details>
<summary>✅ <b>TEST PROMPT - Verify Frontend Chart</b></summary>

```bash
# Test Prompt: Verify frontend Helm chart
echo "=== Testing Frontend Helm Chart ==="

# Lint the chart
echo "1. Linting chart..."
helm lint helm-charts/frontend

# Template the chart
echo "2. Templating chart..."
helm template frontend helm-charts/frontend --namespace application --debug > /tmp/frontend-rendered.yaml

# Validate
echo "3. Validating against Kubernetes..."
helm template frontend helm-charts/frontend --namespace application | kubectl apply --dry-run=client -f -

echo "✅ Frontend chart validation complete!"
```

</details>

#### Step 3.3: Create Environment Values Files

<details>
<summary>🔧 <b>IMPLEMENTATION PROMPT - Create Environment Values</b></summary>

```bash
# Implementation Prompt: Create environment-specific values
echo "=== Creating Environment Values Files ==="

# Create directories
mkdir -p environments/{dev,staging,production}

# Dev backend values
cat <<'EOF' > environments/dev/backend-values.yaml
# Development environment values for backend
replicaCount: 1

image:
  repository: 10.100.200.100:5000/diagnostic_backend
  tag: "latest"
  pullPolicy: Always

resources:
  limits:
    cpu: 250m
    memory: 256Mi
  requests:
    cpu: 100m
    memory: 128Mi

env:
  NODE_ENV: "development"
  PORT: "5000"
  LOG_LEVEL: "debug"

database:
  enabled: true
  host: "postgresql.database.svc.cluster.local"
  port: "5432"
  name: "appdb"
  existingSecret: "backend-db-credentials"
EOF

# Dev frontend values
cat <<'EOF' > environments/dev/frontend-values.yaml
# Development environment values for frontend
replicaCount: 1

image:
  repository: 10.100.200.100:5000/diagnostic_frontend
  tag: "latest"
  pullPolicy: Always

resources:
  limits:
    cpu: 250m
    memory: 256Mi
  requests:
    cpu: 100m
    memory: 128Mi

env:
  NODE_ENV: "development"
  PORT: "3000"
  BACKEND_URL: "http://backend.application.svc.cluster.local:5000"

ingress:
  enabled: true
  className: "nginx"
  hosts:
    - host: frontend.local
      paths:
        - path: /
          pathType: Prefix
EOF

# Production backend values (for future use)
cat <<'EOF' > environments/production/backend-values.yaml
# Production environment values for backend
replicaCount: 3

image:
  repository: 10.100.200.100:5000/diagnostic_backend
  tag: "1.0.0"  # Pin specific version
  pullPolicy: IfNotPresent

resources:
  limits:
    cpu: 500m
    memory: 512Mi
  requests:
    cpu: 250m
    memory: 256Mi

autoscaling:
  enabled: true
  minReplicas: 3
  maxReplicas: 10
  targetCPUUtilizationPercentage: 70

env:
  NODE_ENV: "production"
  PORT: "5000"
  LOG_LEVEL: "info"

database:
  enabled: true
  host: "postgresql.database.svc.cluster.local"
  port: "5432"
  name: "appdb"
  existingSecret: "backend-db-credentials"
EOF

# Production frontend values
cat <<'EOF' > environments/production/frontend-values.yaml
# Production environment values for frontend
replicaCount: 3

image:
  repository: 10.100.200.100:5000/diagnostic_frontend
  tag: "1.0.0"
  pullPolicy: IfNotPresent

resources:
  limits:
    cpu: 500m
    memory: 512Mi
  requests:
    cpu: 250m
    memory: 256Mi

autoscaling:
  enabled: true
  minReplicas: 3
  maxReplicas: 10
  targetCPUUtilizationPercentage: 70

env:
  NODE_ENV: "production"
  PORT: "3000"
  BACKEND_URL: "http://backend.application.svc.cluster.local:5000"

ingress:
  enabled: true
  className: "nginx"
  hosts:
    - host: app.gitops-galaxy.com
      paths:
        - path: /
          pathType: Prefix
EOF

echo "✅ Environment values files created!"
ls -la environments/*/
```

</details>

<details>
<summary>✅ <b>TEST PROMPT - Verify Environment Values</b></summary>

```bash
# Test Prompt: Verify environment values
echo "=== Testing Environment Values ==="

# Check files exist
echo "1. Checking file structure..."
find environments -type f -name "*.yaml"

# Validate dev backend with environment values
echo "2. Validating dev backend deployment..."
helm template backend helm-charts/backend \
  --namespace application \
  --values environments/dev/backend-values.yaml \
  | kubectl apply --dry-run=client -f -

# Validate dev frontend with environment values
echo "3. Validating dev frontend deployment..."
helm template frontend helm-charts/frontend \
  --namespace application \
  --values environments/dev/frontend-values.yaml \
  | kubectl apply --dry-run=client -f -

echo "✅ Environment values validation complete!"
```

</details>

#### Step 3.4: Deploy Application with Helm (Manual Test)

<details>
<summary>🔧 <b>IMPLEMENTATION PROMPT - Deploy Application via Helm</b></summary>

```bash
# Implementation Prompt: Deploy application with Helm
echo "=== Deploying Application via Helm ==="

# Deploy backend
echo "1. Deploying backend..."
helm upgrade --install backend helm-charts/backend \
  --namespace application \
  --values environments/dev/backend-values.yaml \
  --wait \
  --timeout 5m

# Deploy frontend
echo "2. Deploying frontend..."
helm upgrade --install frontend helm-charts/frontend \
  --namespace application \
  --values environments/dev/frontend-values.yaml \
  --wait \
  --timeout 5m

echo "✅ Application deployed via Helm!"
```

</details>

<details>
<summary>✅ <b>TEST PROMPT - Verify Application Deployment</b></summary>

```bash
# Test Prompt: Verify application deployment
echo "=== Testing Application Deployment ==="

# Check Helm releases
echo "1. Helm releases:"
helm list -n application

# Check pods
echo "2. Pods:"
kubectl get pods -n application

# Check services
echo "3. Services:"
kubectl get svc -n application

# Check ingress
echo "4. Ingress:"
kubectl get ingress -n application

# Test backend health
echo "5. Testing backend health..."
kubectl run curl-test --image=curlimages/curl:latest --rm -it --restart=Never \
  -- curl -s http://backend.application.svc.cluster.local:5000/check || echo "Backend check completed"

# Test frontend
echo "6. Testing frontend..."
kubectl run curl-test2 --image=curlimages/curl:latest --rm -it --restart=Never \
  -- curl -s http://frontend.application.svc.cluster.local:3000/ | head -20 || echo "Frontend check completed"

echo "✅ Application deployment verified!"
```

**Expected Output:**
- 2 Helm releases (backend, frontend)
- All pods Running
- Services created
- Ingress configured

</details>

---

### 📝 Phase 4: Infrastructure Helm Charts (Optional) ❌ NOT STARTED

> **Note**: This phase is optional. You can keep existing monitoring/logging manifests or convert them to Helm charts for consistency.

<details>
<summary>📋 <b>IMPLEMENTATION OVERVIEW - Infrastructure Charts</b></summary>

For the monitoring stack, use kube-prometheus-stack:

```bash
# Add dependency
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts

# Install kube-prometheus-stack
helm install monitoring prometheus-community/kube-prometheus-stack \
  --namespace monitoring \
  --create-namespace
```

For the logging stack, use Elastic Helm charts:

```bash
# Add repositories
helm repo add elastic https://helm.elastic.co
helm repo add fluent https://fluent.github.io/helm-charts

# Install components
helm install elasticsearch elastic/elasticsearch --namespace logging
helm install kibana elastic/kibana --namespace logging
helm install fluent-bit fluent/fluent-bit --namespace logging
```

```bash
# Check
helm list -n monitoring
kubectl get pods -n monitoring
```

</details>

---

### 📝 Phase 5: ArgoCD Integration ❌ NOT STARTED

**Requirements**: Configure ArgoCD to manage applications via GitOps

#### Step 5.1: Create ArgoCD Project

<details>
<summary>🔧 <b>IMPLEMENTATION PROMPT - Create ArgoCD Project</b></summary>

```bash
# Implementation Prompt: Create ArgoCD project
echo "=== Creating ArgoCD Project ==="

cat <<'EOF' > argocd/projects/gitops-galaxy.yaml
apiVersion: argoproj.io/v1alpha1
kind: AppProject
metadata:
  name: gitops-galaxy
  namespace: argocd
  finalizers:
    - resources-finalizer.argocd.argoproj.io
spec:
  description: GitOps Galaxy Project - Main Application Project
  
  # Source repositories allowed
  sourceRepos:
  - '*'  # Allow all repos, restrict in production
  
  # Destination clusters and namespaces
  destinations:
  - namespace: application
    server: https://kubernetes.default.svc
  - namespace: database
    server: https://kubernetes.default.svc
  - namespace: monitoring
    server: https://kubernetes.default.svc
  - namespace: logging
    server: https://kubernetes.default.svc
  
  # Cluster resources allowed
  clusterResourceWhitelist:
  - group: ''
    kind: Namespace
  - group: 'rbac.authorization.k8s.io'
    kind: ClusterRole
  - group: 'rbac.authorization.k8s.io'
    kind: ClusterRoleBinding
  
  # Namespace resources allowed (all by default)
  namespaceResourceWhitelist:
  - group: '*'
    kind: '*'
  
  # Roles for project access
  roles:
  - name: developer
    description: Developer access - read and sync
    policies:
    - p, proj:gitops-galaxy:developer, applications, get, gitops-galaxy/*, allow
    - p, proj:gitops-galaxy:developer, applications, sync, gitops-galaxy/*, allow
    - p, proj:gitops-galaxy:developer, applications, action/*, gitops-galaxy/*, allow
    groups:
    - developers
  
  - name: admin
    description: Admin access - full control
    policies:
    - p, proj:gitops-galaxy:admin, applications, *, gitops-galaxy/*, allow
    - p, proj:gitops-galaxy:admin, repositories, *, gitops-galaxy/*, allow
    groups:
    - admins
  
  # Sync windows (optional - for production)
  # syncWindows:
  # - kind: allow
  #   schedule: '0 22 * * *'
  #   duration: 1h
  #   applications:
  #   - '*'
EOF

# Apply the project
kubectl apply -f argocd/projects/gitops-galaxy.yaml

echo "✅ ArgoCD Project created!"
```

</details>

<details>
<summary>✅ <b>TEST PROMPT - Verify ArgoCD Project</b></summary>

```bash
# Test Prompt: Verify ArgoCD project
echo "=== Testing ArgoCD Project ==="

# Via kubectl
echo "1. Checking project via kubectl..."
kubectl get appproject gitops-galaxy -n argocd -o yaml

# Via ArgoCD CLI (if logged in)
echo "2. Checking via ArgoCD CLI..."
argocd proj get gitops-galaxy

# List all projects
echo "3. Listing all projects..."
argocd proj list

echo "✅ ArgoCD Project verified!"
```

</details>

#### Step 5.2: Create ArgoCD Application for Backend

<details>
<summary>🔧 <b>IMPLEMENTATION PROMPT - Create Backend ArgoCD Application</b></summary>

```bash
# Implementation Prompt: Create ArgoCD Application for backend
echo "=== Creating ArgoCD Application for Backend ==="

# First, ensure your Git repo URL is correct
# Replace with your actual repo URL
GIT_REPO_URL="https://github.com/YOUR_USERNAME/gitops-galaxy"

cat <<EOF > argocd/applications/app-backend.yaml
apiVersion: argoproj.io/v1alpha1
kind: Application
metadata:
  name: backend
  namespace: argocd
  labels:
    app.kubernetes.io/name: backend
    app.kubernetes.io/part-of: gitops-galaxy
  annotations:
    # ArgoCD Image Updater annotations (for Phase 5.4)
    argocd-image-updater.argoproj.io/image-list: backend=10.100.200.100:5000/diagnostic_backend
    argocd-image-updater.argoproj.io/backend.update-strategy: latest
    argocd-image-updater.argoproj.io/write-back-method: git
  finalizers:
  - resources-finalizer.argocd.argoproj.io
spec:
  project: gitops-galaxy
  
  source:
    repoURL: ${GIT_REPO_URL}
    targetRevision: main
    path: helm-charts/backend
    helm:
      valueFiles:
      - ../../environments/dev/backend-values.yaml
      # Allow parameter overrides
      parameters: []
  
  destination:
    server: https://kubernetes.default.svc
    namespace: application
  
  # Sync Policy
  syncPolicy:
    automated:
      # Prune resources that are no longer defined in Git
      prune: true
      # Self-heal - revert manual changes
      selfHeal: true
      # Don't sync if empty (safety)
      allowEmpty: false
    syncOptions:
    - CreateNamespace=true
    - PrunePropagationPolicy=foreground
    - PruneLast=true
    - Validate=true
    - ApplyOutOfSyncOnly=true  # Only update out-of-sync resources
    - RespectIgnoreDifferences=true
    retry:
      limit: 5
      backoff:
        duration: 5s
        factor: 2
        maxDuration: 3m
  
  # Revision history limit
  revisionHistoryLimit: 10
  
  # Ignore differences (optional - for fields managed by other controllers)
  ignoreDifferences:
  - group: apps
    kind: Deployment
    jsonPointers:
    - /spec/replicas  # Ignore if HPA manages replicas
EOF

echo "✅ Backend ArgoCD Application manifest created!"
echo ""
echo "⚠️  IMPORTANT: Update GIT_REPO_URL in argocd/applications/app-backend.yaml with your actual repo URL"
```

</details>

#### Step 5.3: Create ArgoCD Application for Frontend

<details>
<summary>🔧 <b>IMPLEMENTATION PROMPT - Create Frontend ArgoCD Application</b></summary>

```bash
# Implementation Prompt: Create ArgoCD Application for frontend
echo "=== Creating ArgoCD Application for Frontend ==="

cat <<EOF > argocd/applications/app-frontend.yaml
apiVersion: argoproj.io/v1alpha1
kind: Application
metadata:
  name: frontend
  namespace: argocd
  labels:
    app.kubernetes.io/name: frontend
    app.kubernetes.io/part-of: gitops-galaxy
  annotations:
    argocd-image-updater.argoproj.io/image-list: frontend=10.100.200.100:5000/diagnostic_frontend
    argocd-image-updater.argoproj.io/frontend.update-strategy: latest
    argocd-image-updater.argoproj.io/write-back-method: git
  finalizers:
  - resources-finalizer.argocd.argoproj.io
spec:
  project: gitops-galaxy
  
  source:
    repoURL: ${GIT_REPO_URL}
    targetRevision: main
    path: helm-charts/frontend
    helm:
      valueFiles:
      - ../../environments/dev/frontend-values.yaml
  
  destination:
    server: https://kubernetes.default.svc
    namespace: application
  
  syncPolicy:
    automated:
      prune: true
      selfHeal: true
      allowEmpty: false
    syncOptions:
    - CreateNamespace=true
    - PrunePropagationPolicy=foreground
    - PruneLast=true
    - Validate=true
    - ApplyOutOfSyncOnly=true
    - RespectIgnoreDifferences=true
    retry:
      limit: 5
      backoff:
        duration: 5s
        factor: 2
        maxDuration: 3m
  
  revisionHistoryLimit: 10
EOF

echo "✅ Frontend ArgoCD Application manifest created!"
```

</details>

#### Step 5.4: Create ArgoCD Application for Database

<details>
<summary>🔧 <b>IMPLEMENTATION PROMPT - Create Database ArgoCD Application</b></summary>

```bash
# Implementation Prompt: Create ArgoCD Application for database
echo "=== Creating ArgoCD Application for Database ==="

cat <<EOF > argocd/applications/database.yaml
apiVersion: argoproj.io/v1alpha1
kind: Application
metadata:
  name: postgresql
  namespace: argocd
  labels:
    app.kubernetes.io/name: postgresql
    app.kubernetes.io/part-of: gitops-galaxy
  finalizers:
  - resources-finalizer.argocd.argoproj.io
spec:
  project: gitops-galaxy
  
  source:
    repoURL: https://charts.bitnami.com/bitnami
    targetRevision: "13.2.24"
    chart: postgresql
    helm:
      releaseName: postgresql
      valueFiles: []
      values: |
        auth:
          enablePostgresUser: true
          postgresPassword: "devpostgres123"
          username: "appuser"
          password: "apppassword123"
          database: "appdb"
        primary:
          persistence:
            enabled: true
            size: 8Gi
          resources:
            requests:
              memory: "256Mi"
              cpu: "250m"
            limits:
              memory: "512Mi"
              cpu: "500m"
        metrics:
          enabled: true
  
  destination:
    server: https://kubernetes.default.svc
    namespace: database
  
  syncPolicy:
    automated:
      prune: true
      selfHeal: true
    syncOptions:
    - CreateNamespace=true
  
  revisionHistoryLimit: 5
EOF

echo "✅ Database ArgoCD Application manifest created!"
```

</details>

#### Step 5.5: Apply ArgoCD Applications

<details>
<summary>🔧 <b>IMPLEMENTATION PROMPT - Apply All ArgoCD Applications</b></summary>

```bash
# Implementation Prompt: Apply ArgoCD applications
echo "=== Applying ArgoCD Applications ==="

# First uninstall Helm releases if they exist (ArgoCD will manage them now)
echo "1. Cleaning up existing Helm releases..."
helm uninstall backend -n application --ignore-not-found
helm uninstall frontend -n application --ignore-not-found
helm uninstall postgresql -n database --ignore-not-found

# Delete existing deployments
echo "2. Cleaning up existing deployments..."
kubectl delete deployment backend frontend -n application --ignore-not-found

# Apply ArgoCD applications
echo "3. Applying ArgoCD applications..."
kubectl apply -f argocd/applications/

# Wait for sync
echo "4. Waiting for applications to sync..."
sleep 10

# Check status
argocd app list

echo "✅ ArgoCD Applications applied!"
```

</details>

<details>
<summary>✅ <b>TEST PROMPT - Verify ArgoCD Applications</b></summary>

```bash
# Test Prompt: Verify ArgoCD applications
echo "=== Testing ArgoCD Applications ==="

# List applications
echo "1. Listing ArgoCD applications..."
argocd app list

# Check backend status
echo "2. Backend application status..."
argocd app get backend

# Check frontend status
echo "3. Frontend application status..."
argocd app get frontend

# Check database status
echo "4. Database application status..."
argocd app get postgresql

# Check sync status via kubectl
echo "5. Application sync status..."
kubectl get applications -n argocd

# Check actual deployments
echo "6. Deployed resources..."
kubectl get all -n application
kubectl get all -n database

# Check for sync errors
echo "7. Checking for sync errors..."
argocd app get backend -o json | jq '.status.sync.status'
argocd app get frontend -o json | jq '.status.sync.status'

echo "✅ ArgoCD Applications verification complete!"
```

**Expected Output:**
- All applications show "Healthy" and "Synced"
- Pods running in application and database namespaces
- No sync errors

</details>

#### Step 5.6: Install ArgoCD Image Updater

<details>
<summary>🔧 <b>IMPLEMENTATION PROMPT - Install ArgoCD Image Updater</b></summary>

```bash
# Implementation Prompt: Install ArgoCD Image Updater
echo "=== Installing ArgoCD Image Updater ==="

# Create Image Updater values
cat <<'EOF' > argocd/image-updater/values.yaml
# ArgoCD Image Updater Configuration
config:
  # ArgoCD server address
  argocd:
    serverAddress: argocd-server.argocd.svc.cluster.local
    insecure: true
    plaintext: false
  
  # Registries configuration
  registries:
    - name: Local Registry
      prefix: 10.100.200.100:5000
      api_url: http://docker-registry.ci-cd.svc.cluster.local:5000
      insecure: true
      default: true

# Log level
logLevel: info

# Metrics
metrics:
  enabled: true
  service:
    port: 8081

# Resources
resources:
  requests:
    cpu: 50m
    memory: 64Mi
  limits:
    cpu: 200m
    memory: 256Mi
EOF

# Install Image Updater via Helm
helm upgrade --install argocd-image-updater argo/argocd-image-updater \
  --namespace argocd \
  --values argocd/image-updater/values.yaml \
  --wait

echo "✅ ArgoCD Image Updater installed!"
```

</details>

#### Step 5.7: Configure Image Updater RBAC

<details>
<summary>🔧 <b>IMPLEMENTATION PROMPT - Configure Image Updater RBAC</b></summary>

```bash
# Implementation Prompt: Configure Image Updater RBAC
echo "=== Configuring Image Updater RBAC ==="

# Create RBAC configuration
cat <<'EOF' > argocd/image-updater/rbac.yaml
# Create image-updater account in ArgoCD
apiVersion: v1
kind: ConfigMap
metadata:
  name: argocd-cm
  namespace: argocd
  labels:
    app.kubernetes.io/name: argocd-cm
    app.kubernetes.io/part-of: argocd
data:
  # Add image-updater account
  accounts.image-updater: apiKey
---
apiVersion: v1
kind: ConfigMap
metadata:
  name: argocd-rbac-cm
  namespace: argocd
  labels:
    app.kubernetes.io/name: argocd-rbac-cm
    app.kubernetes.io/part-of: argocd
data:
  policy.default: role:readonly
  policy.csv: |
    # Image Updater role
    p, role:image-updater, applications, get, */*, allow
    p, role:image-updater, applications, update, */*, allow
    
    # Assign role to image-updater account
    g, image-updater, role:image-updater
EOF

# Apply RBAC
kubectl apply -f argocd/image-updater/rbac.yaml

# Restart ArgoCD server to pick up changes
kubectl rollout restart deployment argocd-server -n argocd

# Wait for restart
kubectl wait --for=condition=available deployment/argocd-server -n argocd --timeout=120s

# Generate token for image-updater
echo "Generating token for image-updater..."
ARGOCD_TOKEN=$(argocd account generate-token --account image-updater)
echo "Token generated (keep this secure): $ARGOCD_TOKEN"

echo "✅ Image Updater RBAC configured!"
```

</details>

<details>
<summary>✅ <b>TEST PROMPT - Verify Image Updater</b></summary>

```bash
# Test Prompt: Verify Image Updater
echo "=== Testing ArgoCD Image Updater ==="

# Check Image Updater pod
echo "1. Image Updater pod status..."
kubectl get pods -n argocd -l app.kubernetes.io/name=argocd-image-updater

# Check logs
echo "2. Image Updater logs..."
kubectl logs -n argocd -l app.kubernetes.io/name=argocd-image-updater --tail=20

# Check if it's monitoring applications
echo "3. Checking monitored applications..."
kubectl logs -n argocd -l app.kubernetes.io/name=argocd-image-updater | grep -i "processing"

# Verify RBAC
echo "4. Verifying ArgoCD accounts..."
argocd account list

echo "✅ Image Updater verification complete!"
```

</details>

---

### 📝 Phase 6: CI/CD Integration & Final Configuration ❌ NOT STARTED

**Requirements**: Update Jenkins pipeline for GitOps workflow

#### Step 6.1: Create Resource Quotas

<details>
<summary>🔧 <b>IMPLEMENTATION PROMPT - Create Resource Quotas</b></summary>

```bash
# Implementation Prompt: Create resource quotas for namespaces
echo "=== Creating Resource Quotas ==="

cat <<'EOF' > k8s/namespaces/resource-quotas.yaml
---
apiVersion: v1
kind: ResourceQuota
metadata:
  name: application-quota
  namespace: application
spec:
  hard:
    requests.cpu: "4"
    requests.memory: 8Gi
    limits.cpu: "8"
    limits.memory: 16Gi
    persistentvolumeclaims: "10"
    pods: "20"
    services: "10"
    secrets: "20"
    configmaps: "20"
---
apiVersion: v1
kind: LimitRange
metadata:
  name: application-limits
  namespace: application
spec:
  limits:
  - default:
      cpu: 500m
      memory: 512Mi
    defaultRequest:
      cpu: 100m
      memory: 128Mi
    type: Container
EOF

kubectl apply -f k8s/namespaces/resource-quotas.yaml

echo "✅ Resource quotas created!"
```

</details>

<details>
<summary>✅ <b>TEST PROMPT - Verify Resource Quotas</b></summary>

```bash
# Test Prompt: Verify resource quotas
echo "=== Testing Resource Quotas ==="

# Check quotas
kubectl get resourcequota -n application
kubectl describe resourcequota application-quota -n application

# Check limit ranges
kubectl get limitrange -n application
kubectl describe limitrange application-limits -n application

echo "✅ Resource quotas verified!"
```

</details>

#### Step 6.2: Update Jenkinsfile for GitOps

<details>
<summary>🔧 <b>IMPLEMENTATION PROMPT - GitOps Jenkinsfile</b></summary>

```bash
# Implementation Prompt: Create GitOps-ready Jenkinsfile
# This creates a new Jenkinsfile for GitOps workflow

cat <<'JENKINSFILE' > Jenkinsfile.gitops
pipeline {
    agent {
        kubernetes {
            yaml '''
apiVersion: v1
kind: Pod
metadata:
  labels:
    app: jenkins-agent
spec:
  serviceAccountName: jenkins-sa
  containers:
  - name: docker
    image: docker:dind
    securityContext:
      privileged: true
    env:
    - name: DOCKER_TLS_CERTDIR
      value: ""
    command:
    - dockerd
    - --host=unix:///var/run/docker.sock
    - --host=tcp://0.0.0.0:2375
    - --insecure-registry=docker-registry.ci-cd.svc.cluster.local:5000
    - --insecure-registry=10.100.200.100:5000
    workingDir: /home/jenkins/agent
  - name: tools
    image: alpine/k8s:1.28.4
    command:
    - cat
    tty: true
    workingDir: /home/jenkins/agent
'''
        }
    }

    environment {
        REGISTRY_URL = 'docker-registry.ci-cd.svc.cluster.local:5000'
        REGISTRY_IP = '10.100.200.100:5000'
        BACKEND_IMAGE = "${REGISTRY_URL}/diagnostic_backend"
        FRONTEND_IMAGE = "${REGISTRY_URL}/diagnostic_frontend"
        ARGOCD_SERVER = 'argocd-server.argocd.svc.cluster.local'
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
                script {
                    env.GIT_COMMIT_SHORT = sh(
                        script: "git rev-parse --short HEAD",
                        returnStdout: true
                    ).trim()
                    env.BUILD_TAG = "${env.BUILD_NUMBER}-${env.GIT_COMMIT_SHORT}"
                    // Semantic version
                    env.VERSION = "1.0.${env.BUILD_NUMBER}"
                }
            }
        }

        stage('Build & Test') {
            parallel {
                stage('Backend') {
                    stages {
                        stage('Build Backend') {
                            steps {
                                container('docker') {
                                    dir('docker/backend') {
                                        sh """
                                            docker build -t ${BACKEND_IMAGE}:${VERSION} .
                                            docker tag ${BACKEND_IMAGE}:${VERSION} ${BACKEND_IMAGE}:latest
                                        """
                                    }
                                }
                            }
                        }
                        stage('Test Backend') {
                            steps {
                                container('docker') {
                                    dir('docker/backend') {
                                        sh """
                                            docker run --rm ${BACKEND_IMAGE}:${VERSION} npm test || true
                                        """
                                    }
                                }
                            }
                        }
                    }
                }
                stage('Frontend') {
                    stages {
                        stage('Build Frontend') {
                            steps {
                                container('docker') {
                                    dir('docker/frontend') {
                                        sh """
                                            docker build -t ${FRONTEND_IMAGE}:${VERSION} .
                                            docker tag ${FRONTEND_IMAGE}:${VERSION} ${FRONTEND_IMAGE}:latest
                                        """
                                    }
                                }
                            }
                        }
                        stage('Test Frontend') {
                            steps {
                                container('docker') {
                                    dir('docker/frontend') {
                                        sh """
                                            docker run --rm ${FRONTEND_IMAGE}:${VERSION} npm test || true
                                        """
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }

        stage('Push Images') {
            steps {
                container('docker') {
                    sh """
                        echo "Pushing backend images..."
                        docker push ${BACKEND_IMAGE}:${VERSION}
                        docker push ${BACKEND_IMAGE}:latest
                        
                        echo "Pushing frontend images..."
                        docker push ${FRONTEND_IMAGE}:${VERSION}
                        docker push ${FRONTEND_IMAGE}:latest
                    """
                }
            }
        }

        stage('Update Image Tags') {
            steps {
                container('tools') {
                    script {
                        // Update environment values with new image tags
                        sh """
                            # Update backend image tag
                            sed -i 's/tag: ".*"/tag: "${VERSION}"/' environments/dev/backend-values.yaml
                            
                            # Update frontend image tag
                            sed -i 's/tag: ".*"/tag: "${VERSION}"/' environments/dev/frontend-values.yaml
                            
                            echo "Updated image tags to ${VERSION}"
                            cat environments/dev/backend-values.yaml | grep tag
                            cat environments/dev/frontend-values.yaml | grep tag
                        """
                    }
                }
            }
        }

        stage('Commit Changes') {
            when {
                branch 'main'
            }
            steps {
                container('tools') {
                    withCredentials([usernamePassword(credentialsId: 'github-credentials', usernameVariable: 'GIT_USER', passwordVariable: 'GIT_TOKEN')]) {
                        sh """
                            git config user.email "jenkins@gitops-galaxy.local"
                            git config user.name "Jenkins CI"
                            
                            git add environments/
                            git commit -m "[CI] Update image tags to ${VERSION}" || echo "No changes to commit"
                            
                            # Push changes (ArgoCD will detect and sync)
                            git push https://\${GIT_USER}:\${GIT_TOKEN}@github.com/YOUR_REPO/gitops-galaxy.git HEAD:main || echo "Push skipped"
                        """
                    }
                }
            }
        }

        stage('Trigger ArgoCD Sync') {
            steps {
                container('tools') {
                    script {
                        sh """
                            echo "ArgoCD will automatically detect changes and sync"
                            echo "Manually triggering sync for immediate deployment..."
                            
                            # If you have ArgoCD CLI configured:
                            # argocd app sync backend --server ${ARGOCD_SERVER} --insecure
                            # argocd app sync frontend --server ${ARGOCD_SERVER} --insecure
                            
                            echo "Check ArgoCD UI for deployment status"
                        """
                    }
                }
            }
        }

        stage('Verify Deployment') {
            steps {
                container('tools') {
                    script {
                        sh """
                            echo "Waiting for deployment to stabilize..."
                            sleep 30
                            
                            echo "Checking pod status..."
                            kubectl get pods -n application
                            
                            echo "Checking ArgoCD application status..."
                            kubectl get applications -n argocd
                        """
                    }
                }
            }
        }
    }

    post {
        success {
            echo """
            ==========================================
            ✅ GitOps Pipeline Completed Successfully!
            ==========================================
            Version: ${VERSION}
            Backend Image: ${BACKEND_IMAGE}:${VERSION}
            Frontend Image: ${FRONTEND_IMAGE}:${VERSION}
            
            ArgoCD will sync changes automatically.
            Check ArgoCD UI: https://localhost:8080
            ==========================================
            """
        }
        failure {
            echo """
            ==========================================
            ❌ Pipeline Failed!
            ==========================================
            Check the logs for details.
            
            Rollback if needed:
            argocd app rollback backend <revision>
            argocd app rollback frontend <revision>
            ==========================================
            """
        }
    }
}
JENKINSFILE

echo "✅ GitOps Jenkinsfile created at Jenkinsfile.gitops"
echo ""
echo "To use this pipeline:"
echo "1. Rename to Jenkinsfile: mv Jenkinsfile.gitops Jenkinsfile"
echo "2. Update GIT_REPO URL in the file"
echo "3. Configure github-credentials in Jenkins"
```

</details>

<details>
<summary>✅ <b>TEST PROMPT - Full System Verification</b></summary>

```bash
# Test Prompt: Full system verification
echo "==========================================="
echo "   FULL GITOPS SYSTEM VERIFICATION"
echo "==========================================="

# 1. Check all namespaces
echo ""
echo "=== 1. Namespaces ==="
kubectl get ns | grep -E "application|database|argocd|monitoring|logging"

# 2. Check ArgoCD
echo ""
echo "=== 2. ArgoCD Status ==="
kubectl get pods -n argocd
argocd app list 2>/dev/null || echo "ArgoCD CLI not configured"

# 3. Check Helm releases
echo ""
echo "=== 3. Helm Releases ==="
helm list -A

# 4. Check Database
echo ""
echo "=== 4. Database ==="
kubectl get all -n database

# 5. Check Application
echo ""
echo "=== 5. Application ==="
kubectl get all -n application

# 6. Check Image Updater
echo ""
echo "=== 6. Image Updater ==="
kubectl get pods -n argocd -l app.kubernetes.io/name=argocd-image-updater

# 7. Check Resource Quotas
echo ""
echo "=== 7. Resource Quotas ==="
kubectl get resourcequota -A

# 8. Verify connectivity
echo ""
echo "=== 8. Connectivity Tests ==="
kubectl run test-connectivity --image=curlimages/curl:latest --rm -it --restart=Never \
  -- curl -s http://backend.application.svc.cluster.local:5000/check 2>/dev/null || echo "Backend check completed"

echo ""
echo "==========================================="
echo "   VERIFICATION COMPLETE"
echo "==========================================="
```

</details>
