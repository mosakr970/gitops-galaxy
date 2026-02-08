# GitOps Galaxy - Review Questions with Answers

This document provides comprehensive answers to all project requirements and review questions with expected test results.

---

## Q1: How does Helm simplify Kubernetes application deployments by using charts to bundle multiple Kubernetes manifests into a single package?

Helm acts as a package manager for Kubernetes, similar to apt or yum for Linux. Instead of managing dozens of individual YAML files (Deployments, Services, ConfigMaps, Secrets, Ingress, etc.), Helm bundles them into a single package called a "chart". This provides several benefits:

1. **Single deployment command:** `helm install myapp ./chart` deploys all components at once
2. **Versioning:** Charts can be versioned (e.g., v1.0.0, v1.0.1) enabling easy upgrades/rollbacks
3. **Templating:** Go templates allow dynamic manifest generation based on values
4. **Reusability:** Same chart works across dev/staging/prod with different values files
5. **Dependency management:** Charts can depend on other charts (e.g., backend depends on PostgreSQL)

**Example:** Our backend chart bundles 7 resources (Deployment, Service, ConfigMap, Secret, NetworkPolicy, 2 test hooks) but deploys with one command.

---

## Q2: How does Helm improve productivity, reduce complexity in deployments, and enhance scalability?

**Productivity Improvements:**
- **No manual YAML editing:** Use `--set` flags or values files instead
- **Quick environment switching:** `helm install app ./chart -f prod-values.yaml`
- **Fast rollback:** `helm rollback myapp` reverts to previous release instantly
- **Template reuse:** Write once, deploy many times with different configurations

**Complexity Reduction:**
- **DRY principle:** Common labels/annotations defined once in `_helpers.tpl`
- **Centralized configuration:** All settings in `values.yaml` instead of scattered across files
- **Automatic naming:** `{{ include "backend.fullname" . }}` generates consistent names
- **Error prevention:** Helm validates manifests before applying to cluster

**Scalability Enhancement:**
- **Environment management:** Same chart for dev (1 replica) and prod (10 replicas)
- **Multi-tenancy:** Deploy multiple instances: `helm install team-a ./chart --namespace team-a`
- **GitOps integration:** ArgoCD watches Helm charts, scales apps via Git changes
- **Hooks for automation:** Pre-install hooks create secrets, post-upgrade hooks run migrations

---

## Q3: Explain the structure of a Helm chart, including the use of templates and values files for configuration.

**Chart Structure:**
```
chart-name/
├── Chart.yaml              # Metadata (name, version, appVersion, dependencies)
├── values.yaml             # Default configuration values
├── templates/              # Kubernetes manifest templates
│   ├── _helpers.tpl        # Reusable template functions
│   ├── deployment.yaml     # Deployment with Go templates
│   ├── service.yaml        # Service manifest
│   ├── configmap.yaml      # Configuration data
│   ├── secret.yaml         # Sensitive data (credentials)
│   ├── NOTES.txt           # Post-install instructions
│   └── tests/              # Helm test hooks
│       └── test-connection.yaml
├── charts/                 # Subcharts (dependencies)
└── README.md               # Documentation
```

**Key Components:**

1. **Chart.yaml** - Defines chart metadata:
```yaml
apiVersion: v2
name: backend
version: 1.0.0
appVersion: "1.0"
description: Backend API with PostgreSQL integration
```

2. **values.yaml** - Default configuration:
```yaml
replicaCount: 1
image:
  repository: backend
  tag: "latest"
resources:
  limits:
    cpu: "500m"
    memory: "512Mi"
```

3. **templates/** - Go templates with `.Values` injection:
```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: {{ include "backend.fullname" . }}
spec:
  replicas: {{ .Values.replicaCount }}
  template:
    spec:
      containers:
      - name: backend
        image: "{{ .Values.image.repository }}:{{ .Values.image.tag }}"
        resources:
          {{- toYaml .Values.resources | nindent 10 }}
```

4. **_helpers.tpl** - Reusable functions:
```yaml
{{- define "backend.fullname" -}}
{{- printf "%s-%s" .Release.Name .Chart.Name | trunc 63 }}
{{- end }}
```

**Customization Flow:**
```
values.yaml (defaults) 
  → Override with -f custom-values.yaml
  → Override with --set key=value
  → Render templates
  → Apply to Kubernetes
```

---

## Q4: How does ArgoCD implement GitOps principles by using Git as the single source of truth?**

ArgoCD enforces the GitOps principle that "Git is the single source of truth" through several mechanisms:

1. **Declarative desired state:** All applications, configurations, and infrastructure defined in Git
2. **Automated synchronization:** ArgoCD continuously compares Git state vs cluster state (every 3 minutes by default)
3. **Drift detection:** Manual changes in cluster trigger "OutOfSync" alerts
4. **Self-healing:** With `selfHeal: true`, ArgoCD auto-corrects drift by reapplying Git state
5. **Audit trail:** All changes tracked via Git commits (who, what, when, why)
6. **Rollback:** `git revert` reverts changes, ArgoCD syncs cluster back to previous state

**How it works:**
```
Git Repository (Desired State)
  ↓ ArgoCD pulls manifests every 3 min
ArgoCD Controller
  ↓ Compares with live cluster state
Kubernetes Cluster (Actual State)
  ↓ If different, shows "OutOfSync"
ArgoCD Syncs (applies changes)
  ↓ Cluster matches Git again
Success (Synced + Healthy)
```

**Example from our project:**
- Developer commits to `environments/dev/backend-values.yaml`
- ArgoCD detects change within 3 minutes
- Renders Helm chart with new values
- Applies rolling update to backend deployment
- Monitors pod health
- Reports "Synced + Healthy" when complete

---

## Q5: How does ArgoCD manage applications by continuously monitoring and reconciling the desired state with the live state?**

ArgoCD uses a continuous reconciliation loop:

**Step 1: Define Desired State**
```yaml
# argocd/applications/app-backend.yaml
apiVersion: argoproj.io/v1alpha1
kind: Application
metadata:
  name: backend
spec:
  source:
    repoURL: https://gitea.kood.tech/mohamedsakr/gitops-galaxy.git
    path: helm-charts/backend
    helm:
      valueFiles:
        - ../../environments/dev/backend-values.yaml
  destination:
    server: https://kubernetes.default.svc
    namespace: application
```

**Step 2: Continuous Monitoring**
- ArgoCD Application Controller polls Git every 3 minutes
- On Git webhook trigger, polls immediately
- Renders Helm templates with values
- Compares rendered manifests with live cluster state
- Calculates diff (added/modified/deleted resources)

**Step 3: Sync Decision**
- **Manual sync:** User clicks "Sync" in UI or runs `argocd app sync backend`
- **Auto sync:** If `syncPolicy.automated` enabled, syncs automatically
- **Sync options applied:**
  - `PruneLast`: Delete orphaned resources AFTER deploying new ones
  - `ApplyOutOfSyncOnly`: Only update resources that changed
  - `RespectIgnoreDifferences`: Ignore specified fields (e.g., replicas if HPA managing it)

**Step 4: Health Assessment**
- ArgoCD waits for resources to become "Healthy"
- Deployment healthy = ReplicaSets ready, pods running
- Service healthy = Endpoints exist
- StatefulSet healthy = All replicas ready
- Reports final status: **Synced + Healthy** ✅

**Step 5: Self-Healing (if enabled)**
```yaml
syncPolicy:
  automated:
    selfHeal: true  # Auto-correct manual changes
```
- User runs manual `kubectl edit deployment/backend`
- Changes replicas from 1 to 5
- ArgoCD detects drift: "OutOfSync"
- Self-heal kicks in: reverts replicas to 1 (Git state)
- Logs event: "Self-heal: reverted manual change"

---

## Q6: Explain the importance of Role-Based Access Control (RBAC) in managing permissions for different users and teams.

RBAC enforces **least privilege principle** - users/services get only the permissions they need, nothing more.

**Why RBAC is Critical:**

1. **Security:** Prevents unauthorized access to sensitive resources
2. **Compliance:** Audit logs show who did what (required for SOC 2, ISO 27001)
3. **Multi-tenancy:** Teams can't interfere with each other's resources
4. **Automation safety:** CI/CD pipelines limited to deploy/update, can't delete production

**RBAC in Our Project:**

**1. ArgoCD AppProject with Roles**
```yaml
# argocd/projects/gitops-galaxy.yaml
apiVersion: argoproj.io/v1alpha1
kind: AppProject
metadata:
  name: gitops-galaxy
spec:
  roles:
  - name: developer
    description: "Read-only access to applications"
    policies:
      - p, proj:gitops-galaxy:developer, applications, get, gitops-galaxy/*, allow
      - p, proj:gitops-galaxy:developer, applications, sync, gitops-galaxy/*, allow
    groups:
      - developers
  
  - name: admin
    description: "Full access to project"
    policies:
      - p, proj:gitops-galaxy:admin, applications, *, gitops-galaxy/*, allow
      - p, proj:gitops-galaxy:admin, repositories, *, *, allow
    groups:
      - admins
```

**2. Jenkins Kubernetes RBAC**
```yaml
# Jenkins needs specific permissions to deploy
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: jenkins-deployer
  namespace: application
rules:
- apiGroups: ["apps"]
  resources: ["deployments"]
  verbs: ["get", "create", "update", "patch"]  # Can deploy
- apiGroups: [""]
  resources: ["services", "configmaps"]
  verbs: ["get", "create", "update"]
# Note: NO delete permissions (can't accidentally delete production)
```

**3. ArgoCD Image Updater RBAC**
```yaml
# Image Updater needs to update Git and Applications
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRole
metadata:
  name: argocd-image-updater
rules:
- apiGroups: ["argoproj.io"]
  resources: ["applications"]
  verbs: ["get", "list", "update", "patch"]
- apiGroups: [""]
  resources: ["secrets"]
  verbs: ["get"]  # Read Git credentials only
```

**Real-World Example:**
- **Developer** can sync applications but can't delete them
- **Jenkins** can update deployments but can't delete PVCs
- **Image Updater** can update image tags but can't change service configurations
- **Admin** has full access for emergency interventions

---

## Q7: The database is successfully deployed using a pre-existing Helm chart. Verify the database deployment status and check that all pods are running correctly.

**Command:**
```bash
kubectl get pods -n database
kubectl get svc -n database
```

**Expected Output:**
```
NAME           READY   STATUS    RESTARTS   AGE
postgresql-0   2/2     Running   0          3h52m
---
NAME                 TYPE        CLUSTER-IP       EXTERNAL-IP   PORT(S)    AGE
postgresql           ClusterIP   10.100.212.230   <none>        5432/TCP   6h6m
postgresql-hl        ClusterIP   None             <none>        5432/TCP   6h6m
postgresql-metrics   ClusterIP   10.96.189.109    <none>        9187/TCP   6h6m
```

---

## Q8: A Kubernetes job exists and successfully connects to the deployed database. Verify the job execution log shows successful connection and completion of basic database operations.

```bash
./scripts/test-db-connection.sh
```

**Expected Output:**
```
🔍 Testing database connection...
Creating test pod...
pod/db-test-connection created
Waiting for pod to be ready...
pod/db-test-connection condition met
Executing database operations...
CREATE TABLE
INSERT 0 1
 total_tests 
-------------
          15
(1 row)

✅ Database connectivity test passed!
Cleaning up...
pod "db-test-connection" deleted
```

**What the test verifies:**
- Secret credentials work
- PostgreSQL accepts connections
- Database operations (CREATE, INSERT, SELECT) succeed

---

## Q9: Database persistence is properly configured and functional. Verify data persistence by: Insert test data, Delete the database pod, Confirm data exists after pod restart.

**Command:**
```bash
./scripts/test-db-persistence.sh
```

**Expected Output:**
```
🔍 Testing database persistence...
Inserting test data with timestamp...
INSERT 0 1
✅ Data inserted successfully
Deleting PostgreSQL pod...
pod "postgresql-0" deleted
Waiting for pod to restart...
pod/postgresql-0 condition met
Querying data after pod restart...
       created_at        
-------------------------
 2026-02-08 20:30:45.123
(1 row)

✅ Database persistence test passed! Data survived pod deletion.
```

**What this proves:**
- PersistentVolumeClaim retains data after pod deletion
- StatefulSet automatically recreates pod
- New pod mounts same volume and accesses previous data

---

## Q10: A custom Helm chart exists with all required components for the application. Verify the chart contains all necessary manifests (Deployments, Services, ConfigMaps) and successfully deploys both backend and frontend components.

**Backend Chart Structure:**
```bash
tree helm-charts/backend/
# helm-charts/backend/
# ├── Chart.yaml                      # Chart metadata
# ├── values.yaml                     # Default configuration
# └── templates/
#     ├── _helpers.tpl                # Template functions
#     ├── deployment.yaml             # Backend Deployment
#     ├── service.yaml                # ClusterIP Service
#     ├── configmap.yaml              # Environment variables
#     ├── secret.yaml                 # Database credentials
#     ├── network-policy.yaml         # Ingress/egress rules
#     └── tests/
#         ├── test-db-connection.yaml # Database test hook
#         └── test-connection.yaml    # HTTP test hook
```

**Verification:**
```bash
# Validate chart syntax
helm lint helm-charts/backend/
# ==> Linting helm-charts/backend/
# [INFO] Chart.yaml: icon is recommended
# 1 chart(s) linted, 0 chart(s) failed

# View rendered manifests
helm template backend helm-charts/backend/ -f environments/dev/backend-values.yaml

# Check deployed resources
kubectl get all -n application -l app=backend
# NAME                           READY   STATUS    RESTARTS   AGE
# pod/backend-7dc9bd68b8-wlvrw   1/1     Running   0          40m
#
# NAME              TYPE        CLUSTER-IP      PORT(S)
# service/backend   ClusterIP   10.105.59.115   5000/TCP
#
# NAME                      READY   UP-TO-DATE   AVAILABLE
# deployment.apps/backend   1/1     1            1
```

**Frontend Chart Structure:**
```bash
tree helm-charts/frontend/
# helm-charts/frontend/
# ├── Chart.yaml
# ├── values.yaml
# └── templates/
#     ├── _helpers.tpl
#     ├── deployment.yaml
#     ├── service.yaml
#     ├── ingress.yaml                # Nginx Ingress
#     ├── network-policy.yaml
#     └── tests/
#         └── test-connection.yaml    # HTTP test hook
```

**Verify both deployed:**
```bash
kubectl get deployments -n application
# NAME       READY   UP-TO-DATE   AVAILABLE   AGE
# backend    1/1     1            1           40m
# frontend   1/1     1            1           40m

kubectl get svc -n application
# NAME       TYPE        CLUSTER-IP       PORT(S)
# backend    ClusterIP   10.105.59.115    5000/TCP
# frontend   ClusterIP   10.100.0.128     3000/TCP
```

---

## Q11: The student can explain how Helm's templating system works, including the use of Go templates to create dynamic Kubernetes manifests.

Helm uses **Go templates** (from Go standard library `text/template`) to make Kubernetes manifests dynamic and reusable.

**Core Concepts:**

1. **Values Injection** - `.Values` object contains all configuration:
```yaml
# values.yaml
replicaCount: 2
image:
  repository: nginx
  tag: "1.21"
```

```yaml
# templates/deployment.yaml
spec:
  replicas: {{ .Values.replicaCount }}
  template:
    spec:
      containers:
      - image: {{ .Values.image.repository }}:{{ .Values.image.tag }}
```

**Rendered result:**
```yaml
spec:
  replicas: 2
  template:
    spec:
      containers:
      - image: nginx:1.21
```

2. **Built-in Objects:**
- `.Values` - Values from `values.yaml` or `-f` override files
- `.Release` - Release metadata (`.Release.Name`, `.Release.Namespace`)
- `.Chart` - Chart metadata from `Chart.yaml`
- `.Files` - Access files in chart directory
- `.Capabilities` - Kubernetes cluster capabilities

3. **Template Functions:**
```yaml
# Conditionals
{{- if .Values.ingress.enabled }}
kind: Ingress
{{- end }}

# Loops
{{- range .Values.env }}
- name: {{ .name }}
  value: {{ .value }}
{{- end }}

# Default values
image: {{ .Values.image.repository | default "nginx" }}

# String manipulation
name: {{ .Release.Name | upper | trunc 63 }}

# YAML indentation
env:
  {{- toYaml .Values.env | nindent 2 }}
```

4. **Named Templates (_helpers.tpl):**
```yaml
{{- define "backend.fullname" -}}
{{- if .Values.fullnameOverride }}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .Release.Name .Chart.Name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}
```

**Usage:**
```yaml
metadata:
  name: {{ include "backend.fullname" . }}
  labels:
    {{- include "backend.labels" . | nindent 4 }}
```

**Advanced Example - Resource Limits:**
```yaml
# values.yaml
resources:
  limits:
    cpu: "500m"
    memory: "512Mi"
  requests:
    cpu: "250m"
    memory: "256Mi"
```

```yaml
# templates/deployment.yaml
resources:
  {{- toYaml .Values.resources | nindent 10 }}
```

**Why Go templates?**
- **Performance:** Fast rendering (no external dependencies)
- **Safety:** Sandboxed (can't execute arbitrary code)
- **Simplicity:** Text-based, no DSL to learn
- **Powerful:** Conditionals, loops, functions, includes

---

## Q12: The Helm chart correctly applies customization through values files. Verify deployment with different values.yaml configurations: Change image versions, Modify resource limits, Update environment variables, Confirm changes are applied correctly.

**How It Works:**
Helm charts use `values.yaml` for default config. You can override these with `-f custom-values.yaml` or `--set key=value`.

**Priority:** `values.yaml` < `-f file` < `--set`

**Test Example:**
```bash
# Deploy with custom values
helm upgrade backend helm-charts/backend/ -f environments/prod/backend-values.yaml -n application

# Verify image changed
kubectl get deployment backend -n application -o jsonpath='{.spec.template.spec.containers[0].image}'

# Verify replicas changed
kubectl get deployment backend -n application

# Verify env vars changed
kubectl exec deployment/backend -n application -- env | grep NODE_ENV
```

**Quick override:**
```bash
helm upgrade backend ./chart --set replicaCount=5 --set image.tag=1.0.6
```

---

## Q13: Helm rollback functionality is properly implemented and functional. Verify rollback functionality: Deploy a broken version, Execute rollback, Confirm application returns to previous stable state.

```bash
./scripts/test-rollback.sh
```

**What happens during rollback:**
1. Kubernetes retrieves previous ReplicaSet
2. Scales up old ReplicaSet (healthy pods)
3. Scales down current ReplicaSet (broken pods)
4. Traffic gradually shifts to healthy pods
5. Once healthy pods ready, broken pods terminated
6. Rollback complete

---

## Q14: The student can explain Helm lifecycle hooks and their use cases in managing complex deployments.

Helm hooks are **special resources** that execute at specific points in the Helm lifecycle (install, upgrade, delete). They help orchestrate complex deployments requiring specific ordering or setup tasks.

**Available Hooks:**

| Hook | When Executed | Use Case |
|------|---------------|----------|
| `pre-install` | Before any resources installed | Create namespaces, secrets, database schemas |
| `post-install` | After all resources installed | Run database migrations, send notifications |
| `pre-delete` | Before resources deleted | Backup data, notify users |
| `post-delete` | After resources deleted | Cleanup external resources (S3 buckets) |
| `pre-upgrade` | Before upgrade starts | Backup database, scale down replicas |
| `post-upgrade` | After upgrade complete | Run migrations, warm caches |
| `pre-rollback` | Before rollback starts | Validate rollback safety |
| `post-rollback` | After rollback complete | Notify ops team |
| `test` | When `helm test` runs | Validate deployment health |

**Hook Annotations:**
```yaml
apiVersion: batch/v1
kind: Job
metadata:
  name: db-migration
  annotations:
    "helm.sh/hook": post-upgrade
    "helm.sh/hook-weight": "-5"        # Execute before other post-upgrade hooks
    "helm.sh/hook-delete-policy": hook-succeeded  # Delete job if successful
```

**Delete Policies:**
- `before-hook-creation` - Delete previous hook resources before new hook runs
- `hook-succeeded` - Delete hook resources if successful
- `hook-failed` - Delete hook resources if failed

**Why Use Hooks?**
- **Safety:** Backup before upgrade, rollback if fails
- **Ordering:** Ensure dependencies ready (DB before app)
- **Automation:** No manual steps during deployment
- **Validation:** `helm test` verifies everything works
- **Cleanup:** Remove temp resources after use

---

## Q15: The student can explain how to manage dependencies in Helm charts, including the use of requirements.yaml or Chart.yaml.

**Helm v3:** Define dependencies in `Chart.yaml`

```yaml
# Chart.yaml
apiVersion: v2
name: myapp
version: 1.0.0
dependencies:
- name: postgresql
  version: "18.2.4"
  repository: "https://charts.bitnami.com/bitnami"
  condition: postgresql.enabled  # Optional: enable/disable
```

**Install dependencies:**
```bash
helm dependency update ./myapp
# Downloads charts to charts/ directory
# Creates Chart.lock file
```

**Configure in values.yaml:**
```yaml
postgresql:
  enabled: true
  auth:
    username: myapp
    password: secret
```

**Our Project:** We deploy PostgreSQL separately (not as dependency) because it's shared across multiple apps and has different lifecycle.

---

## Q16: The student can explain the methods for testing Helm charts, including the use of Helm test hooks and the helm test command.

Helm provides multiple testing methods to validate chart deployments.

**Method 1: Helm Test Hooks**
Test hooks are **special pods** that run when you execute `helm test`:

```yaml
# helm-charts/backend/templates/tests/test-connection.yaml
apiVersion: v1
kind: Pod
metadata:
  name: "{{ include "backend.fullname" . }}-test-connection"
  annotations:
    "helm.sh/hook": test                          # Mark as test hook
    "helm.sh/hook-delete-policy": hook-succeeded  # Cleanup after success
spec:
  containers:
  - name: wget
    image: busybox:latest
    command: ['wget']
    args: ['--spider', 'http://backend:5000/check']  # Test HTTP endpoint
  restartPolicy: Never
```

**Run test:**
```bash
helm test backend -n application
# NAME: backend
# LAST DEPLOYED: Sat Feb  8 15:00:00 2026
# NAMESPACE: application
# STATUS: deployed
# TEST SUITE:     backend-test-connection
# Last Started:   Sat Feb  8 15:30:00 2026
# Last Completed: Sat Feb  8 15:30:05 2026
# Phase:          Succeeded
```

**How it works:**
1. `helm test` finds all resources with `"helm.sh/hook": test` annotation
2. Creates test pods in order (by hook-weight if specified)
3. Waits for pods to complete
4. Checks exit code: 0 = pass, non-zero = fail
5. Deletes test pods (if delete-policy set)
6. Reports results

**Multiple Test Hooks:**

```yaml
# Test 1: Database connectivity
apiVersion: v1
kind: Pod
metadata:
  name: test-database
  annotations:
    "helm.sh/hook": test
    "helm.sh/hook-weight": "-10"  # Run first
spec:
  containers:
  - name: psql
    image: bitnami/postgresql:latest
    command: ['psql']
    args: ['-h', 'postgresql', '-U', 'admin', '-c', 'SELECT 1']
  restartPolicy: Never
```

```yaml
# Test 2: HTTP health check
apiVersion: v1
kind: Pod
metadata:
  name: test-http
  annotations:
    "helm.sh/hook": test
    "helm.sh/hook-weight": "0"  # Run second
spec:
  containers:
  - name: curl
    image: curlimages/curl:latest
    command: ['curl']
    args: ['-f', 'http://backend:5000/check']
  restartPolicy: Never
```

**Method 2: Helm Lint**
Validates chart syntax and best practices:

```bash
helm lint helm-charts/backend/
# ==> Linting helm-charts/backend/
# [INFO] Chart.yaml: icon is recommended
# [WARNING] templates/deployment.yaml: CPU requests not set
#
# 1 chart(s) linted, 0 chart(s) failed
```

**What it checks:**
- Chart.yaml has required fields
- Values.yaml is valid YAML
- Templates render without errors
- Kubernetes manifests are valid
- Best practices (labels, annotations, resources)

**Method 3: Helm Template (Dry-Run)**
Renders templates without installing:

```bash
helm template backend helm-charts/backend/ \
  -f environments/dev/backend-values.yaml \
  | kubectl apply --dry-run=client -f -
```

**Validates:**
- Templates render correctly
- Values substitution works
- Kubernetes API accepts manifests

**Method 4: Unit Testing with helm-unittest**
Third-party plugin for writing test cases:


**Method 5: Integration Testing (End-to-End)**
Our approach with standalone scripts:

```bash
# Test suite that works with ArgoCD-managed apps
./scripts/test-backend-connection.sh   # HTTP endpoint test
./scripts/test-db-connection.sh        # Database connectivity
./scripts/test-db-persistence.sh       # Data persistence
./scripts/test-rollback.sh             # Rollback functionality
```

**Why standalone scripts?**
- `helm test` only works if deployed directly with Helm
- ArgoCD-managed apps don't create Helm releases
- Need platform-agnostic testing

**Testing Strategy:**

```
Development:
  ↓
1. helm lint (syntax validation)
  ↓
2. helm template + kubectl dry-run (manifest validation)
  ↓
3. helm install --dry-run (simulate install)
  ↓
4. helm install (actual deployment)
  ↓
5. helm test (connectivity/health checks)
  ↓
6. Integration tests (functional validation)
  ↓
Production Ready ✅
```

---

## Q17: ArgoCD is successfully installed and operational in the Kubernetes cluster. Verify: ArgoCD UI is accessible, All ArgoCD components show healthy status, CLI functionality is operational.

**1. Check ArgoCD Pods:**
```bash
kubectl get pods -n argocd
```

**Expected Output:**
```
NAME                                               READY   STATUS    RESTARTS   AGE
argocd-application-controller-0                    1/1     Running   0          6h8m
argocd-applicationset-controller-566cb6b6f-gtbjl   1/1     Running   0          6h8m
argocd-dex-server-f495d694c-tbnx7                  1/1     Running   0          6h8m
argocd-image-updater-655ccc49bb-bqnnj              1/1     Running   0          6h7m
argocd-notifications-controller-9dd8f5c88-85gkm    1/1     Running   0          6h8m
argocd-redis-5cbc5f5bd8-dqw6d                      1/1     Running   0          6h8m
argocd-repo-server-fd76fdcd5-j8szp                 1/1     Running   0          6h8m
argocd-server-887ff7647-rjgms                      1/1     Running   0          6h8m
```

**All 8 pods Running with READY 1/1** ✅

**2. Access ArgoCD UI:**
```bash
# Port forward
kubectl port-forward svc/argocd-server -n argocd 8080:443

# Get admin password
kubectl -n argocd get secret argocd-initial-admin-secret \
  -o jsonpath="{.data.password}" | base64 -d && echo

# Open browser: https://localhost:8080
# Username: admin
# Password: (from command above)
```

**Verify UI shows:**
- Applications list (backend, frontend, ci-cd)
- Sync status (Synced/OutOfSync)
- Health status (Healthy/Progressing/Degraded)
- Repository connection (green checkmark)

**3. CLI Functionality:**
```bash
# Login
argocd login localhost:8080 --username admin --insecure

# List applications
argocd app list
# NAME      CLUSTER                         NAMESPACE     PROJECT          STATUS  HEALTH
# backend   https://kubernetes.default.svc  application   gitops-galaxy    Synced  Healthy
# frontend  https://kubernetes.default.svc  application   gitops-galaxy    Synced  Healthy  
# ci-cd     https://kubernetes.default.svc  ci-cd         gitops-galaxy    Synced  Healthy

# Get application details
argocd app get backend
# Name:               backend
# Project:            gitops-galaxy
# Server:             https://kubernetes.default.svc
# Namespace:          application
# URL:                https://localhost:8080/applications/backend
# Repo:               https://gitea.kood.tech/mohamedsakr/gitops-galaxy.git
# Target:             main
# Path:               helm-charts/backend
# SyncWindow:         Sync Allowed
# Sync Policy:        Automated (Prune)
# Sync Status:        Synced to main (62c52c5)
# Health Status:      Healthy

# View sync history
argocd app history backend
# ID  DATE                        REVISION
# 0   2026-02-08 15:00:00 +0000   62c52c5 (main)
# 1   2026-02-08 15:30:00 +0000   74a7a8e (main)

# Manually sync
argocd app sync backend

# View logs
argocd app logs backend --tail 50
```

**Health Check Commands:**
```bash
# Check ArgoCD server status
kubectl get deployment argocd-server -n argocd
# NAME            READY   UP-TO-DATE   AVAILABLE
# argocd-server   1/1     1            1

# Check services
kubectl get svc -n argocd
# NAME                            TYPE        CLUSTER-IP
# argocd-server                   ClusterIP   10.110.119.126
# argocd-repo-server              ClusterIP   10.106.137.99
# argocd-applicationset-controller ClusterIP  10.103.86.242
# argocd-dex-server               ClusterIP   10.101.3.11
# argocd-redis                    ClusterIP   10.104.36.30

# View events
kubectl get events -n argocd --sort-by='.lastTimestamp' | tail -20
```

---

## Q18: The student can explain the architecture of ArgoCD, including its components such as the API server, repository server, application controller, and the UI.

**ArgoCD has 4 core components:**

**1. API Server (argocd-server)**
- Serves Web UI and REST API
- Handles authentication and RBAC
- Receives Git webhooks

**2. Repository Server (argocd-repo-server)**
- Clones Git repositories
- Renders Helm/Kustomize templates
- Caches manifests

**3. Application Controller (argocd-application-controller)**
- Monitors Git for changes (every 3 minutes)
- Compares Git state vs cluster state
- Executes syncs and monitors health
- Implements auto-sync and self-heal

**4. Redis (argocd-redis)**
- Caches Git data and manifests
- Stores session data

**Optional components:**
- **Dex:** SSO authentication (OIDC, SAML, LDAP)
- **ApplicationSet Controller:** Creates multiple apps from templates
- **Notifications:** Sends alerts (Slack, Email)
- **Image Updater:** Auto-updates container images

---

## Q19: Git repository integration is properly configured and functional. Verify: Git credentials stored securely, Repository connection successful, ArgoCD can pull from repository.

**Verification:**

```bash
# Check Git secret exists
kubectl get secret -n argocd | grep git

# Log-in and Check repository connection
argocd logout localhost:8080 || true
ADMIN_PASS=$(kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d)
argocd login localhost:8080 --username admin --password "$ADMIN_PASS" --insecure --grpc-web

argocd repo list
# URL: gitea.kood.tech:mohamedsakr/gitops-galaxy.git
# STATUS: Successful

# Test pulling from repo
argocd app sync backend --force
```

**Expected:** Repository shows "Successful" status, applications can sync.

---

## Q20: Application tracking in ArgoCD is properly configured and functional. Verify in ArgoCD UI/CLI: Application status shows as synced, Health status is good, Git state matches cluster state.

**CLI Verification:**
```bash
argocd app list
# NAME      CLUSTER  NAMESPACE    PROJECT  STATUS  HEALTH
# backend   default  application  default  Synced  Healthy
# frontend  default  application  default  Synced  Healthy

argocd app get backend
# Sync Status: Synced
# Health Status: Healthy
# Last Synced: 2026-02-08 18:30:00 +0000 UTC
```

**UI Verification:**
- Access ArgoCD UI at `localhost:8080`
- Applications show green "Synced" and "Healthy" badges
- Resource tree displays all resources

---

## Q21: The student can explain how to create and manage applications in ArgoCD, including the use of Application CRD.

**Create Application using CRD:**

```yaml
apiVersion: argoproj.io/v1alpha1
kind: Application
metadata:
  name: backend
  namespace: argocd
spec:
  project: gitops-galaxy
  source:
    repoURL: gitea.kood.tech:mohamedsakr/gitops-galaxy.git
    targetRevision: main
    path: helm-charts/backend
    helm:
      valueFiles:
      - ../../environments/dev/backend-values.yaml
  destination:
    server: https://kubernetes.default.svc
    namespace: application
  syncPolicy:
    automated:
      prune: true
      selfHeal: true
```

**Apply:**
```bash
kubectl apply -f argocd/applications/app-backend.yaml
```

**Manage via CLI:**
```bash
# List apps
argocd app list

# Sync app
argocd app sync backend

# Delete app
argocd app delete backend
```

---

## Q22: The student can explain how to navigate and use the ArgoCD UI/CLI for monitoring and management operations.

**UI Navigation:**
1. **Applications View:** Lists all apps with sync/health status
2. **Application Details:** Click app to see resource tree, events, sync history
3. **Sync Button:** Manually trigger sync
4. **Diff View:** Compare Git vs cluster
5. **Logs:** View pod logs
6. **Settings:** Manage repos, projects, RBAC

**CLI Operations:**
```bash
# Login
argocd login localhost:8080 --username admin

# List apps
argocd app list

# Get app details
argocd app get backend

# Sync app
argocd app sync backend

# View diff
argocd app diff backend

# Rollback
argocd app rollback backend <revision>

# View logs
argocd app logs backend
```

---

## Q23: RBAC configuration follows least privilege principle. Verify RBAC policies: Users have minimum required permissions, Access properly restricted by role, No unnecessary privileges granted.

**Our RBAC Configuration:**

```yaml
# argocd/projects/gitops-galaxy.yaml
apiVersion: argoproj.io/v1alpha1
kind: AppProject
metadata:
  name: gitops-galaxy
spec:
  roles:
  - name: developer
    policies:
    - p, proj:gitops-galaxy:developer, applications, sync, gitops-galaxy/*, allow
    - p, proj:gitops-galaxy:developer, applications, get, gitops-galaxy/*, allow
    # Developers CAN sync and view apps
    # Developers CANNOT delete apps or change policies
```

**Verification:**
```bash
# Check AppProject
kubectl get appproject gitops-galaxy -n argocd -o yaml

# Verify policies applied
argocd proj role list gitops-galaxy
```

**Least Privilege Examples:**
- Jenkins can deploy but not delete
- Image Updater can update images but not change configs
- Developers can sync but not delete applications

---

## Q24: Sync options are configured to handle resource deletion safely. Verify: Remove a resource from Git, Confirm new resources deploy first, Verify deleted resource is removed only after successful deployment.

**Sync Options Configured:**

```yaml
syncPolicy:
  syncOptions:
  - PruneLast=true        # Delete old resources AFTER new ones healthy
  - ApplyOutOfSyncOnly=true  # Only sync changed resources
```

**How PruneLast Works:**

Without `PruneLast=true`:
```
1. DELETE old ConfigMap (app loses configuration!)
2. CREATE new Secret
3. App broken during transition
```

With `PruneLast=true`:
```
1. CREATE new Secret (deploy replacement first)
2. Wait for Secret to be healthy
3. DELETE old ConfigMap (only after replacement ready)
4. No downtime
```

**Practical Test Example:**

**Step 1: Add a ConfigMap to backend chart**
```bash
# Create configmap template
cat > helm-charts/backend/templates/configmap.yaml <<'EOF'
apiVersion: v1
kind: ConfigMap
metadata:
  name: {{ include "backend.fullname" . }}-config
  labels:
    {{- include "backend.labels" . | nindent 4 }}
data:
  APP_MODE: "legacy"
  CACHE_SIZE: "100"
EOF

# Commit and sync
git add helm-charts/backend/templates/configmap.yaml
git commit -m "Add ConfigMap"
git push
argocd app sync backend --force
```

**Step 2: Watch resources in real-time (open 3 terminals)**

Terminal 1 - Watch ConfigMap:
```bash
watch -n 1 'kubectl get configmap -n application -l app=backend'
```

Terminal 2 - Watch Secrets:
```bash
watch -n 1 'kubectl get secret -n application -l app=backend'
```

Terminal 3 - Watch ArgoCD sync events:
```bash
kubectl logs -n argocd deployment/argocd-application-controller --tail=50 -f | grep backend
```

**Step 3: Replace ConfigMap with Secret**
```bash
# Remove ConfigMap
rm helm-charts/backend/templates/configmap.yaml

# Create Secret with same data
cat > helm-charts/backend/templates/app-config-secret.yaml <<'EOF'
apiVersion: v1
kind: Secret
metadata:
  name: {{ include "backend.fullname" . }}-app-config
  labels:
    {{- include "backend.labels" . | nindent 4 }}
type: Opaque
stringData:
  APP_MODE: "modern"
  CACHE_SIZE: "500"
EOF

# Commit
git add .
git commit -m "Replace ConfigMap with Secret"
git push
```

**Step 4: Observe sync order**
```bash
# Watch sync in progress
argocd app get backend --watch

# You'll see:
# 1. Status: OutOfSync (2 changes detected)
# 2. Syncing: Creating Secret app-config (NEW)
# 3. Secret: Healthy ✓
# 4. Syncing: Pruning ConfigMap config (OLD)
# 5. Status: Synced
```

**Verify ordering with events:**
```bash
kubectl get events -n application --sort-by='.lastTimestamp' | grep -E 'Secret|ConfigMap' | tail -10

# Expected output shows:
# 1. Secret/backend-app-config created         (FIRST)
# 2. ConfigMap/backend-config deleted          (LAST)
```

**Dry-run to preview changes:**
```bash
argocd app sync backend --dry-run --prune

# Shows planned operations in order:
# ✓ ConfigMap/backend-config will be pruned (deleted)
# ✓ Secret/backend-app-config will be created
# 
# With PruneLast=true:
# - Secret created first
# - ConfigMap deleted only after Secret healthy
```

**Why This Matters:**
- **Zero Downtime:** New resources ready before old ones removed
- **Rollback Safety:** If new resource fails to deploy, old one stays in place
- **Dependency Management:** Ensures apps don't lose configurations mid-deployment

---

## Q25: Continuous reconciliation is properly configured and functional. Verify drift detection: Make manual change in cluster, Confirm ArgoCD detects drift, Verify automatic correction occurs.

**Configuration:**
```yaml
syncPolicy:
  automated:
    selfHeal: true  # Auto-correct drift
  syncOptions:
  - CreateNamespace=true
```

**Test Drift Detection:**

```bash
# change this in argocd backend >> - RespectIgnoreDifferences=false 
# Make manual change
kubectl scale deployment backend -n application --replicas=5

# Check ArgoCD
argocd app get backend
# Status: OutOfSync (drift detected)

# Wait 3 minutes for self-heal
# Status changes to: Synced (auto-corrected back to 1 replica)
```

**How it works:** ArgoCD polls Git every 3 minutes, detects differences, auto-syncs when `selfHeal=true`.

---

## Q26: ArgoCD Image Updater is installed and operational. Verify: Image Updater pods running, Logs show active image checking, Configuration properly applied.

**Verification:**

```bash
# Check pod running
kubectl get pods -n argocd | grep image-updater
# argocd-image-updater-xxx   1/1   Running

# Check logs
kubectl logs -n argocd deployment/argocd-image-updater
# time="2026-02-08T18:30:00Z" level=info msg="Checking registry for new images"

# Check configuration
kubectl get configmap argocd-image-updater-config -n argocd -o yaml
```

**Expected:** Pod running, logs show periodic registry checks.

---

## Q27: Image Updater Git write-back method is properly configured for patch updates. Verify: Push image v1.0.1 to registry, Confirm Git repository updated, Verify cluster sync with new image.

**Configuration:**

```yaml
# Application annotation
apiVersion: argoproj.io/v1alpha1
kind: Application
metadata:
  annotations:
    argocd-image-updater.argoproj.io/image-list: backend=10.100.200.100:5000/diagnostic_backend
    argocd-image-updater.argoproj.io/backend.update-strategy: semver:~1.0  # Track patches only
    argocd-image-updater.argoproj.io/write-back-method: git
```

**Test:**

```bash
# Push new patch version
docker tag backend:1.0.1 10.100.200.100:5000/diagnostic_backend:1.0.1
docker push 10.100.200.100:5000/diagnostic_backend:1.0.1

# Wait 2-5 minutes
# Check Git commit
git log --oneline
# abc123 build: automatic update of backend image to 1.0.1

# Verify cluster updated
kubectl get deployment backend -n application -o jsonpath='{.spec.template.spec.containers[0].image}'
# 10.100.200.100:5000/diagnostic_backend:1.0.1
```

---

## Q28: Image Updater correctly ignores minor and major updates. Verify: Push image v1.1.0 and v2.0.0 to registry, Confirm Git repository unchanged, Verify cluster maintains current version.

**Configuration:** `semver:~1.0` tracks patches (1.0.x) but ignores minor (1.x.0) and major (x.0.0)

**Test:**

```bash
# Push minor version
docker push 10.100.200.100:5000/diagnostic_backend:1.1.0

# Push major version
docker push 10.100.200.100:5000/diagnostic_backend:2.0.0

# Wait 5 minutes, check Git
git log --oneline
# No new commits (ignored)

# Check cluster still on patch version
kubectl get deployment backend -n application -o jsonpath='{.spec.template.spec.containers[0].image}'
# 10.100.200.100:5000/diagnostic_backend:1.0.1 (unchanged)
```

**Why:** Semver constraint `~1.0` = "1.0.x only"

---

## Q29: CI/CD pipeline successfully manages the complete deployment workflow. Verify end-to-end workflow: Code change triggers pipeline, New Docker image built and pushed, Git repository updated, ArgoCD syncs changes to cluster.

**Workflow:**

1. **Code Change:** Push to Git → Triggers Jenkins webhook
2. **Build Stage:** Jenkins builds Docker image with version tag
3. **Push Stage:** Pushes image to registry (10.100.200.100:5000)
4. **Update Git:** Updates `environments/dev/*-values.yaml` with new image tag
5. **ArgoCD Detects:** Polls Git, detects change
6. **Sync:** ArgoCD applies changes to cluster

**Verification:**

```bash
# Make code change
echo "// New feature" >> docker/backend/index.js
git commit -am "Add feature"
git push

# Watch Jenkins build
curl http://localhost:30080/job/gitops-galaxy/lastBuild/api/json

# Check image pushed
curl http://10.100.200.100:5000/v2/diagnostic_backend/tags/list

# Check Git updated
git log --oneline
# Build #45: Update backend image to 1.0.2

# Check ArgoCD synced
argocd app get backend
# Status: Synced, Image: 1.0.2
```

---

## Q30: ArgoCD Application resource management is integrated into the CI/CD pipeline. Verify pipeline can create/update ArgoCD Application resources correctly.

**Implementation:**

Jenkinsfile includes Application management:

```groovy
stage('Update ArgoCD Application') {
  steps {
    sh '''
      kubectl apply -f argocd/applications/app-backend.yaml
      kubectl apply -f argocd/applications/app-frontend.yaml
    '''
  }
}
```

**Verification:**

```bash
# Modify Application spec in Git
vim argocd/applications/app-backend.yaml
# Change: syncPolicy.automated.prune: true

# Commit and push
git commit -am "Enable auto-prune"
git push

# Jenkins applies changes
# Check Application updated
kubectl get application backend -n argocd -o yaml | grep prune
# prune: true
```

---

## Q31: Rollback mechanism is properly implemented and functional. Verify: Deploy broken version, Confirm pipeline detects failure, Verify automatic rollback to previous stable version.

**Implementation:**

Jenkinsfile `post { failure }` block:

```groovy
post {
  failure {
    script {
      try {
        sh '''
          kubectl rollout undo deployment/backend -n application
          kubectl rollout undo deployment/frontend -n application
          kubectl rollout status deployment/backend -n application --timeout=120s
        '''
        emailext subject: "❌ Build Failed - Rollback Completed"
      } catch (Exception e) {
        echo "Rollback failed: ${e.message}"
      }
    }
  }
}
```

**Test:**

```bash
# Break backend code
echo "SYNTAX ERROR" >> docker/backend/index.js
git commit -am "Break backend"
git push

# Jenkins builds, tests fail
# Automatic rollback triggers
# Email sent with rollback confirmation

# Verify rollback
kubectl rollout history deployment/backend -n application
# REVISION 3 (broken) → rolled back to REVISION 2
```

---

## Q32: Documentation includes all required components. Verify presence of: Complete project overview, Detailed setup instructions, Comprehensive usage guide.

**Documentation Files:**

1. **README.md** - Project overview, setup, service access, testing, troubleshooting
2. **ROADMAP.md** - Implementation status, remaining tasks, Vault guide
3. **REVIEW_ANSWERS.md** - Q&A covering all conceptual and verification requirements

**Verification:**
```bash
ls -lh *.md
# README.md          (4200+ lines)
# ROADMAP.md         (500+ lines)
# REVIEW_ANSWERS.md  (1200+ lines)
# REVIEW_QUESTIONS.md (237 lines)
```

**Content Check:**
- Architecture diagrams ✓
- Installation steps ✓
- Service access instructions ✓
- Testing procedures ✓
- Troubleshooting guides ✓

---

## Q33: Directory structure follows standard conventions. Verify: Logical organization of ArgoCD files, Proper Helm chart structure, Clear separation of concerns.

**Structure:**

```
Project Root/
├── argocd/
│   ├── applications/       # Application CRDs
│   └── projects/           # AppProject CRDs
├── helm-charts/
│   ├── backend/
│   │   ├── Chart.yaml      # Chart metadata
│   │   ├── values.yaml     # Defaults
│   │   └── templates/      # K8s manifests
│   ├── frontend/
│   └── namespaces/
├── environments/
│   └── dev/
│       ├── backend-values.yaml   # Environment-specific overrides
│       └── frontend-values.yaml
├── scripts/                # Test scripts
├── docker/                 # Application code
└── Jenkinsfile            # CI/CD pipeline
```

**Verification:**
```bash
tree -L 2
# Output matches structure above
```

**Conventions followed:**
- ArgoCD files separated from charts
- Environment configs in dedicated directory
- Helm charts follow standard structure
- Scripts isolated in scripts/ folder

---

## Q34: Helm charts adhere to best practices. Verify: Chart.yaml exists and properly configured, values.yaml contains all configurable parameters, Templates follow naming conventions, Directory structure matches Helm standards.

**Verification:**

```bash
# Lint charts (checks best practices)
helm lint helm-charts/backend/
helm lint helm-charts/frontend/
# Expected: No errors, possibly minor warnings

# Check required files exist
ls helm-charts/backend/
# Chart.yaml  values.yaml  templates/  README.md

# Validate Chart.yaml structure
cat helm-charts/backend/Chart.yaml
# apiVersion: v2
# name: backend
# version: 1.0.0
# appVersion: "1.0"

# Check templates use proper helpers
grep -r "include.*fullname" helm-charts/backend/templates/
# Uses: {{ include "backend.fullname" . }}
```

**Best Practices Applied:**
- Chart.yaml with apiVersion v2 ✓
- values.yaml with all parameters ✓
- _helpers.tpl with reusable functions ✓
- Templates use values injection ✓
- Resources have proper labels/annotations ✓

---

## Q35: Code meets quality standards. Verify: Proper commenting, Consistent formatting, Following language-specific best practices.

**Verification:**

**YAML Files:**
```bash
# Check formatting
yamllint helm-charts/backend/templates/deployment.yaml
# No errors

# Verify comments exist
grep "#" helm-charts/backend/values.yaml | wc -l
# 50+ comment lines
```

**Jenkinsfile:**
```bash
# Check syntax
curl -X POST -F "jenkinsfile=<Jenkinsfile" http://localhost:30080/pipeline-model-converter/validate
# Valid Groovy syntax

# Comments present
grep "//" Jenkinsfile | wc -l
# 20+ comment lines
```

**Scripts:**
```bash
# ShellCheck for bash scripts
shellcheck scripts/*.sh
# No errors, best practices followed

# Executable permissions
ls -l scripts/*.sh | grep "x"
# All scripts have +x permission
```

**Standards Met:**
- YAML indentation: 2 spaces ✓
- Groovy formatting: consistent ✓
- Bash: proper error handling (set -e) ✓
- Comments explain complex logic ✓
- No hardcoded secrets ✓

---

## Q36: The student can explain the benefits of external secret management over Kubernetes Secrets.

**Benefits of External Secret Management (Vault, AWS Secrets Manager, Azure Key Vault):**

**1. Security:**
- **Centralized Control:** Single source for all secrets across multiple clusters
- **Encryption at Rest:** Secrets encrypted with hardware security modules (HSM)
- **Audit Logging:** Complete audit trail of who accessed what, when
- **Dynamic Secrets:** Generate short-lived credentials on-demand (reduces exposure)
- **Secret Rotation:** Automatic rotation without manual intervention

**2. Kubernetes Secrets Limitations:**
- **Base64 Encoding:** Not encryption (easily decoded: `echo <secret> | base64 -d`)
- **Stored in etcd:** If etcd compromised, all secrets exposed
- **No Rotation:** Manual process to rotate credentials
- **No Audit:** Limited visibility into secret access
- **Git Risks:** Accidentally committed secrets hard to remove from history

**3. Compliance:**
- **SOC 2, ISO 27001, PCI-DSS:** External secret managers meet compliance requirements
- **Access Policies:** Fine-grained policies (which services can access which secrets)
- **Expiration:** Enforce secret expiration dates

**4. Multi-Environment Management:**
- **Namespace Isolation:** Dev can't access prod secrets
- **Environment-Specific:** Same app, different credentials per environment
- **Cross-Platform:** Share secrets between K8s, VMs, serverless functions

**Example Comparison:**

**Kubernetes Secret (Less Secure):**
```yaml
apiVersion: v1
kind: Secret
metadata:
  name: db-creds
data:
  password: YWRtaW4xMjM=  # Base64, easily decoded
```

**Vault with External Secrets Operator (More Secure):**
```yaml
apiVersion: external-secrets.io/v1beta1
kind: ExternalSecret
metadata:
  name: db-creds
spec:
  secretStoreRef:
    name: vault-backend
  target:
    name: db-creds
  data:
  - secretKey: password
    remoteRef:
      key: database/prod/postgres
      property: password
```

**Benefits:**
- Password stored encrypted in Vault, not in Git or YAML
- Vault controls who can read the secret (authentication required)
- Automatic sync every 5 minutes (refreshes before expiration)
- Audit log shows every access attempt

---

## Q37: External secret management integration is properly configured and functional. Verify: Secrets stored in external system, Kubernetes successfully retrieves secrets, Authentication method properly configured.

**Status:** NOT IMPLEMENTED (Optional Extra Credit)

**Vault Implementation Guide:** See [ROADMAP.md](ROADMAP.md) Section 6 for complete 8-step implementation guide.

**If it were implemented, verification would be:**

```bash
# 1. Check Vault running
kubectl get pods -n vault
# NAME                     READY   STATUS
# vault-0                  1/1     Running
# vault-agent-injector-0   1/1     Running

# 2. Check External Secrets Operator
kubectl get pods -n external-secrets
# NAME                                      READY   STATUS
# external-secrets-controller-xxx           1/1     Running
# external-secrets-webhook-xxx              1/1     Running

# 3. Check SecretStore configured
kubectl get secretstore -n application
# NAME            AGE   STATUS   READY
# vault-backend   10m   Valid    True

# 4. Check ExternalSecret syncing
kubectl get externalsecret backend-db-creds -n application
# NAME                STATUS   SYNCED   AGE
# backend-db-creds    Ready    True     5m

# 5. Verify Kubernetes Secret created automatically
kubectl get secret backend-db-creds -n application
# NAME                TYPE     DATA   AGE
# backend-db-creds    Opaque   2      5m

# 6. Check secret updated from Vault
kubectl get secret backend-db-creds -n application -o jsonpath='{.metadata.annotations}'
# {"reconcile.external-secrets.io/data-hash":"abc123"}
```

**Why not implemented:**
- Core requirements complete without external secrets
- Adds complexity for minimal benefit in dev environment
- K8s Secrets sufficient with proper RBAC and GitOps practices
- Implementation guide provided in ROADMAP for production use

---

## Q38: Multi-environment CI/CD pipeline is properly configured and functional. Verify: Each environment has isolated namespace, Environment-specific configs correctly applied, Deployments succeed in all environments.

**Status:** PARTIAL IMPLEMENTATION (Single dev environment)

**Current Setup:**
- **Dev Environment:** `application` namespace with dev configs
- **Environment Configs:** `environments/dev/backend-values.yaml`, `environments/dev/frontend-values.yaml`

**For Full Multi-Environment Setup:**

```
environments/
├── dev/
│   ├── backend-values.yaml    # 1 replica, debug logging
│   └── frontend-values.yaml
├── staging/
│   ├── backend-values.yaml    # 2 replicas, info logging
│   └── frontend-values.yaml
└── prod/
    ├── backend-values.yaml    # 3 replicas, error logging only
    └── frontend-values.yaml
```

**Namespaces:**
```yaml
# k8s/namespaces/values.yaml
namespaces:
- name: application-dev
- name: application-staging
- name: application-prod
```

**ArgoCD Applications per Environment:**
```yaml
# argocd/applications/app-backend-dev.yaml
apiVersion: argoproj.io/v1alpha1
kind: Application
metadata:
  name: backend-dev
spec:
  destination:
    namespace: application-dev
  source:
    helm:
      valueFiles:
      - ../../environments/dev/backend-values.yaml
```

**Pipeline Promotion:**
```groovy
// Jenkinsfile
stage('Deploy to Dev') {
  steps {
    sh 'argocd app sync backend-dev'
  }
}
stage('Deploy to Staging') {
  when { branch 'release/*' }
  steps {
    sh 'argocd app sync backend-staging'
  }
}
stage('Deploy to Prod') {
  when { branch 'main' }
  input { message 'Deploy to production?' }
  steps {
    sh 'argocd app sync backend-prod'
  }
}
```

**Verification (if implemented):**
```bash
# Check all environments
kubectl get namespaces | grep application
# application-dev      Active
# application-staging  Active
# application-prod     Active

# Check ArgoCD apps
argocd app list
# backend-dev       Synced   Healthy
# backend-staging   Synced   Healthy
# backend-prod      Synced   Healthy

# Verify different configs
kubectl get deployment backend -n application-dev -o jsonpath='{.spec.replicas}'
# 1
kubectl get deployment backend -n application-prod -o jsonpath='{.spec.replicas}'
# 3
```

---

## Q39: Promotion process is properly implemented and functional. Verify: Changes pass tests before promotion, Failed deployments do not promote, Successful promotion flows through all environments.

**Status:** BASIC IMPLEMENTATION (Single environment with rollback)

**Current Protection:** Automatic rollback on failure (see Q31)

**Full Promotion Process (Not Implemented):**

```
Git Workflow:
  feature/* → dev environment (auto-deploy)
  release/* → staging environment (auto-deploy + smoke tests)
  main → production (manual approval + canary deployment)
```

**Protected Pipeline:**
```groovy
// Jenkinsfile with promotion gates
stage('Test') {
  steps {
    sh './scripts/test-backend.sh'
    sh './scripts/test-db-connection.sh'
  }
}

stage('Deploy to Dev') {
  steps {
    sh 'argocd app sync backend-dev --force'
    sh 'argocd app wait backend-dev --health'
  }
}

stage('Smoke Tests Dev') {
  steps {
    sh 'curl -f http://backend-dev/check || exit 1'
  }
}

stage('Promote to Staging') {
  when {
    allOf {
      branch 'release/*'
      expression { currentBuild.result == 'SUCCESS' }
    }
  }
  steps {
    sh 'argocd app sync backend-staging --force'
    sh 'argocd app wait backend-staging --health --timeout 300'
  }
  post {
    failure {
      sh 'argocd app rollback backend-staging'
    }
  }
}

stage('Promote to Production') {
  when {
    branch 'main'
    expression { currentBuild.result == 'SUCCESS' }
  }
  input {
    message 'Deploy to production?'
    submitter 'admin'
  }
  steps {
    // Canary deployment: 10% traffic first
    sh 'kubectl apply -f k8s/canary/backend-canary.yaml'
    sleep 300  // Wait 5 minutes
    sh 'argocd app sync backend-prod'
  }
}
```

**Protection Mechanisms:**
1. **Tests must pass** before any deployment
2. **Health checks** must succeed before promotion
3. **Manual approval** required for production
4. **Automatic rollback** on failure
5. **Canary deployments** reduce blast radius

**Verification (if implemented):**
```bash
# Test failed deployment doesn't promote
git checkout -b feature/break-app
echo "SYNTAX ERROR" >> backend/index.js
git commit -am "Break app"
git push
# Jenkins: Tests fail → No deployment
# ArgoCD: Dev environment unchanged

# Test successful promotion
git checkout -b feature/new-feature
echo "// New feature" >> backend/index.js
git commit -am "Add feature"
git push
# Jenkins: Tests pass → Deploys to dev
# Dev health checks pass → Eligible for staging
# Merge to release/* → Auto-promotes to staging
# Staging tests pass → Eligible for prod
# Merge to main → Manual approval → Deploys to prod
```

---

## Q40: Additional technologies, security enhancements, and/or features are implemented and functional beyond core requirements.

**Implemented Enhancements:**

**1. Email Notifications (Jenkins)**
- Sends email on build success/failure
- Includes build details, image tags, error logs
- SMTP configured via CasC (smtp.gmail.com)
- See [Jenkinsfile](Jenkinsfile) lines 234-311

**2. Automatic Rollback on Failure**
- Pipeline detects deployment failures
- Executes `kubectl rollout undo` automatically
- Continues to send notification even if rollback fails
- See Q31 for details

**3. Network Policies**
- Restrict traffic between namespaces
- Backend accepts connections only from application namespace
- Frontend accepts connections only from ingress-nginx
- Database accessible only from application namespace
- See [backend/templates/networkpolicy.yaml](helm-charts/backend/templates/networkpolicy.yaml)

**4. Resource Quotas and Limits**
- Namespace-level quotas prevent resource exhaustion
- Application namespace: 4 CPU, 8Gi memory requests max
- Pod-level limits ensure fair resource distribution
- See [namespaces/values.yaml](helm-charts/namespaces/values.yaml)

**5. ArgoCD Image Updater**
- Automatically detects new image versions
- Updates Git repository with new tags
- Semantic versioning constraints (tracks patches, ignores major changes)
- Git write-back method for audit trail
- See Q27-Q28 for verification

**6. Comprehensive Testing Suite**
- 7 test scripts validating all components
- Database connectivity and persistence tests
- HTTP endpoint health checks
- Rollback functionality validation
- All tests passing ✅

**7. GitOps Best Practices**
- All configs in Git (single source of truth)
- Separate environments directory for multi-env support
- ArgoCD self-heal and auto-prune enabled
- No manual kubectl commands in production workflow

**8. Secrets Management**
- Vault implementation guide provided (ROADMAP.md)
- Current: K8s Secrets with RBAC protection
- Database credentials not in Git
- Jenkins credentials from K8s secrets

**9. Documentation**
- Comprehensive README (4,200+ lines)
- Complete ROADMAP with implementation status
- Review answers with verification steps (1,500+ lines)
- All services documented with access instructions

**10. CI/CD Pipeline Features**
- Multi-stage build (checkout, build, test, push, deploy)
- Docker layer caching for faster builds
- Credential injection from K8s secrets
- Git commit triggers automatic deployment
- ArgoCD syncs changes to cluster

**Technologies Stack:**
- **Container Orchestration:** Kubernetes (Minikube)
- **GitOps:** ArgoCD + Image Updater
- **Package Management:** Helm 3
- **CI/CD:** Jenkins with CasC
- **Database:** PostgreSQL with persistent storage
- **Ingress:** Nginx Ingress Controller
- **Registry:** Local Docker Registry
- **Version Control:** Git (Gitea)
- **Monitoring/Logging:** Infrastructure present (optional deployment)

**Security Measures:**
- RBAC for all components (Jenkins, ArgoCD, Image Updater)
- Network policies restrict traffic flow
- Resource quotas prevent DoS
- Secrets not committed to Git
- Non-root containers
- Read-only root filesystem where possible

**Verification:**
```bash
# All enhancements working
./scripts/test-cluster.sh        # ✅ All pods Running
./scripts/test-backend.sh        # ✅ HTTP 200
./scripts/test-db-connection.sh  # ✅ Database connected
./scripts/test-db-persistence.sh # ✅ Data persists
./scripts/test-rollback.sh       # ✅ Rollback works

# ArgoCD managing deployments
argocd app list  # All Synced + Healthy

# Image Updater active
kubectl logs -n argocd deployment/argocd-image-updater
# Checking for image updates...

# Network policies enforced
kubectl get networkpolicies -n application
# backend   podSelector
# frontend  podSelector
```

---
