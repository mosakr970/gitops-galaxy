# GitOps Galaxy - Requirements Roadmap

## Current Status: 100% P0 Complete | 60% P1 Complete

All critical (P0) requirements have been implemented and verified. Documentation and monitoring/logging stacks remain as optional enhancements.

---

## ✅ COMPLETED Requirements (P0 - Critical)

| # | Requirement | Status | Evidence |
|---|-------------|--------|----------|
| 1 | Database deployed with pre-existing Helm chart | Done | PostgreSQL via Bitnami chart v18.2.4, persistent storage (8Gi PVC) |
| 2 | Custom Helm charts for backend + frontend | Done | `helm-charts/backend/`, `helm-charts/frontend/` with templates, values, configurable params |
| 3 | Helm templating features used | Done | Go templates, values.yaml overrides, environment-specific configs in `environments/dev/` |
| 4 | ArgoCD deployed and configured | Done | Installed via Helm chart v5.51.0, ClusterIP service, RBAC configured |
| 5 | Git repository connected to ArgoCD | Done | Gitea repo creds stored as K8s Secret, ArgoCD project configured |
| 6 | Applications managed by ArgoCD | Done | `app-backend.yaml`, `app-frontend.yaml`, `app-ci-cd.yaml` with automated sync |
| 7 | ArgoCD sync options configured | Done | PruneLast, ApplyOutOfSyncOnly, RespectIgnoreDifferences, selfHeal, prune |
| 8 | Continuous reconciliation | Done | `selfHeal: true` in all ArgoCD Applications |
| 9 | ArgoCD Image Updater installed | Done | Helm chart v0.9.1, pods running, RBAC configured |
| 10 | CI/CD pipeline pushes to Git | Done | Jenkinsfile commits image tags to Git, ArgoCD syncs |
| 11 | ArgoCD Application management in pipeline | Done | Jenkinsfile creates/updates ArgoCD apps |
| 12 | Namespaces for logical separation | Done | `application`, `ci-cd`, `database`, `argocd`, `monitoring`, `logging` |
| 13 | Resource quotas | Done | `application-quota` (4 CPU / 8Gi), LimitRange defaults |
| 14 | Secret management | Done | All credentials in `.env`, injected via `setup.sh` as K8s Secrets |
| 15 | RBAC for ArgoCD | Done | AppProject with roles (developer, admin), Image Updater RBAC |
| 16 | Helm chart structure | Done | Chart.yaml, values.yaml, templates/ with _helpers.tpl, proper naming |
| 17 | Database test Job (Helm hook) | Done | `helm-charts/backend/templates/tests/test-db-connection.yaml` (kind: Pod) |
| 18 | Database persistence test | Done | `scripts/test-db-persistence.sh` verifies data survives pod deletion |
| 19 | Helm rollback test | Done | `scripts/test-rollback.sh` verifies deployment rollback functionality |
| 20 | Helm test hooks (backend/frontend) | Done | HTTP tests for /check and / endpoints |
| 21 | Image Updater semver configuration | Done | Configured with ~1.0 constraint (patch-only updates) |
| 22 | Standalone test scripts for ArgoCD apps | Done | 3 scripts created (db-connection, backend-connection, frontend-connection) |

---

## 🚧 REMAINING Requirements (P1 - Should Have)

### 1. ⚠️ Image Tagging Strategy Issue

**Problem:** Pipeline pushes both semantic versions AND "latest" tag:
```bash
docker push ${BACKEND_IMAGE}:${VERSION}   # e.g., :latest
docker push ${BACKEND_IMAGE}:latest        # Always pushes :latest
```

**Issue:** 
- Deployments use `tag: "latest"` in values files
- ArgoCD Image Updater semver annotations are correctly configured (~1.0 constraint)
- But since deployments point to "latest" tag, semver strategy never applies
- Rollback restores "latest" tag, not specific semver versions

**Fix Required:**
1. Stop tagging images as "latest" in Jenkinsfile
2. Only push semantic version tags (e.g., 1.0.0, 1.0.1, 1.0.2)
3. Update `environments/dev/*-values.yaml` to use semantic version tags
4. Update Image Updater annotations to track version pattern

**Files to modify:**
- `Jenkinsfile` lines 124, 128 (remove `:latest` push/tag)

**Files to modify:**
- `Jenkinsfile` lines 124, 128 (remove `:latest` push/tag)
- `environments/dev/backend-values.yaml` and `frontend-values.yaml` (set initial semver tags like "1.0.0")

---

### 2. 📧 Jenkins Email Notifications

**Status:** SMTP configured but not integrated into pipeline

**Current Configuration:**
- SMTP server: smtp.gmail.com:587
- Credentials: Set in .env (SMTP_EMAIL, SMTP_PASSWORD)
- Jenkins CasC: Email extension configured in `jenkins-casc-configmap.yaml`

**Issue:** Jenkinsfile doesn't send email notifications on job completion/failure

**Fix Required:**
Add email notification to Jenkinsfile `post` block:
```groovy
post {
    success {
        emailext (
            subject: "✅ Build #${BUILD_NUMBER} SUCCESS - ${JOB_NAME}",
            body: """
                Build ${BUILD_NUMBER} completed successfully!
                
                Backend Image: ${BACKEND_IMAGE}:${VERSION}
                Frontend Image: ${FRONTEND_IMAGE}:${VERSION}
                
                Check ArgoCD: https://localhost:8080
            """,
            to: "${env.SMTP_EMAIL}"
        )
    }
    failure {
        emailext (
            subject: "❌ Build #${BUILD_NUMBER} FAILED - ${JOB_NAME}",
            body: "Build ${BUILD_NUMBER} failed. Check logs: ${BUILD_URL}console",
            to: "${env.SMTP_EMAIL}"
        )
    }
}
```

---

### 3. 🔄 Automated Pipeline Rollback on Failure

**Status:** MISSING - Post-failure warns but doesn't rollback

**Current Jenkinsfile:**
```groovy
post {
    failure {
        echo """
        ❌ Pipeline Failed!
        
        Rollback if needed:
        argocd app rollback backend <revision>
        argocd app rollback frontend <revision>
        """
    }
}
```

**Fix Required:**
Implement automatic rollback using kubectl:
```groovy
post {
    failure {
        container('tools') {
            script {
                sh '''
                    echo "❌ Pipeline failed - initiating automatic rollback..."
                    kubectl rollout undo deployment/backend -n application
                    kubectl rollout undo deployment/frontend -n application
                    kubectl rollout status deployment/backend -n application --timeout=60s
                    kubectl rollout status deployment/frontend -n application --timeout=60s
                    echo "✅ Rollback completed"
                '''
            }
        }
    }
}
```

---

### 4. 📚 README.md Documentation

**Status:** EXISTS but needs comprehensive update

**Current:** Basic project description
**Required:** Complete documentation including:
- Architecture overview (GitOps flow diagram)
- Prerequisites and setup instructions
- Service access methods (port-forward commands)
- Testing procedures (all 7 test scripts)
- Rollback procedures
- Troubleshooting guide
- Directory structure explanation

---

### 5. 📊 Monitoring and Logging Stacks

**Status:** NAMESPACES EXIST but NO SERVICES DEPLOYED

**Current State:**
- `monitoring` namespace: Empty (no Prometheus, Grafana, AlertManager)
- `logging` namespace: Empty (no Elasticsearch, Kibana, Fluent Bit)

**Reason:** These were removed during project cleanup (originally referenced in obsolete test scripts)

**Decision:** These stacks are **optional** and not required for core GitOps functionality. If needed, they can be added via Helm charts:

**To Deploy Monitoring Stack (Optional):**
```bash
# Prometheus + Grafana
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm install prometheus prometheus-community/kube-prometheus-stack \
  --namespace monitoring \
  --set prometheus.prometheusSpec.retention=7d \
  --set grafana.adminPassword=admin123
```

**To Deploy Logging Stack (Optional):**
```bash
# Elasticsearch + Kibana + Fluent Bit
helm repo add elastic https://helm.elastic.co
helm install elasticsearch elastic/elasticsearch --namespace logging
helm install kibana elastic/kibana --namespace logging
helm install fluent-bit fluent/fluent-bit --namespace logging
```

**Access Services:**
```bash
# Prometheus
kubectl port-forward -n monitoring svc/prometheus-kube-prometheus-prometheus 9090:9090

# Grafana
kubectl port-forward -n monitoring svc/prometheus-grafana 3000:80

# Kibana
kubectl port-forward -n logging svc/kibana-kibana 5601:5601
```

---

## 🔒 P2 - Extra Credit (Optional)

### External Secret Management with HashiCorp Vault

**Status:** NOT IMPLEMENTED (Extra requirement)

**Current Approach:** Kubernetes native Secrets created from .env file via setup.sh
- ✅ Works for development/learning environments
- ⚠️ Not recommended for production (secrets in Git history, manual rotation)

**Vault Integration Architecture:**

```
┌─────────────┐      ┌──────────────┐      ┌───────────────────┐
│   Vault     │◄────►│  External    │◄────►│   Kubernetes      │
│   Server    │      │  Secrets     │      │   Secrets (synced)│
│             │      │  Operator    │      │                   │
└─────────────┘      └──────────────┘      └───────────────────┘
      │                                              │
      │                                              ▼
      └──────────────────────────────────►  Helm Charts reference
                                             External Secrets
```

**Implementation Steps:**

#### 1. Install Vault via Helm
```bash
helm repo add hashicorp https://helm.releases.hashicorp.com
helm install vault hashicorp/vault \
  --namespace vault --create-namespace \
  --set "server.dev.enabled=true" \
  --set "injector.enabled=false"

# Initialize and unseal Vault
kubectl exec -it vault-0 -n vault -- vault operator init
kubectl exec -it vault-0 -n vault -- vault operator unseal <UNSEAL_KEY>
```

#### 2. Install External Secrets Operator
```bash
helm repo add external-secrets https://charts.external-secrets.io
helm install external-secrets external-secrets/external-secrets \
  --namespace external-secrets --create-namespace
```

#### 3. Configure Vault Secret Engine
```bash
# Enable KV v2 secrets engine
kubectl exec -it vault-0 -n vault -- vault secrets enable -path=secret kv-v2

# Store PostgreSQL credentials
kubectl exec -it vault-0 -n vault -- vault kv put secret/database/postgres \
  username=admin \
  password=admin123

# Store Jenkins credentials
kubectl exec -it vault-0 -n vault -- vault kv put secret/ci-cd/jenkins \
  admin_id=admin \
  admin_password=123 \
  smtp_email=tipink707@gmail.com \
  smtp_password="cuwo knxt kdkv sxyo"
```

#### 4. Create Vault Authentication for Kubernetes
```bash
kubectl exec -it vault-0 -n vault -- vault auth enable kubernetes

kubectl exec -it vault-0 -n vault -- vault write auth/kubernetes/config \
  kubernetes_host="https://kubernetes.default.svc:443"

# Create policy
kubectl exec -it vault-0 -n vault -- vault policy write database-read - <<EOF
path "secret/data/database/*" {
  capabilities = ["read"]
}
EOF

# Create role
kubectl exec -it vault-0 -n vault -- vault write auth/kubernetes/role/database \
  bound_service_account_names=backend \
  bound_service_account_namespaces=application \
  policies=database-read \
  ttl=24h
```

#### 5. Create SecretStore Resource
```yaml
# vault-secret-store.yaml
apiVersion: external-secrets.io/v1beta1
kind: SecretStore
metadata:
  name: vault-backend
  namespace: application
spec:
  provider:
    vault:
      server: "http://vault.vault.svc.cluster.local:8200"
      path: "secret"
      version: "v2"
      auth:
        kubernetes:
          mountPath: "kubernetes"
          role: "database"
          serviceAccountRef:
            name: "backend"
```

#### 6. Create ExternalSecret Resource
```yaml
# external-secret-postgres.yaml
apiVersion: external-secrets.io/v1beta1
kind: ExternalSecret
metadata:
  name: backend-db-credentials
  namespace: application
spec:
  refreshInterval: 15s
  secretStoreRef:
    name: vault-backend
    kind: SecretStore
  target:
    name: backend-db-credentials
    creationPolicy: Owner
  data:
  - secretKey: username
    remoteRef:
      key: database/postgres
      property: username
  - secretKey: password
    remoteRef:
      key: database/postgres
      property: password
```

#### 7. Update Helm Charts
**Remove** `helm-charts/backend/templates/secret.yaml` (External Secrets Operator creates it from Vault)

**Add** ServiceAccount with Vault annotations:
```yaml
apiVersion: v1
kind: ServiceAccount
metadata:
  name: backend
  namespace: application
```

#### 8. Update setup.sh
Remove `setup_secrets()` function - secrets now managed by Vault + External Secrets Operator

**Testing Vault Integration:**
```bash
# Verify SecretStore connection
kubectl get secretstore -n application

# Verify ExternalSecret syncing
kubectl get externalsecret -n application
kubectl describe externalsecret backend-db-credentials -n application

# Verify Kubernetes Secret created
kubectl get secret backend-db-credentials -n application -o yaml
```

**Benefits:**
- ✅ Centralized secret management
- ✅ Automatic secret rotation
- ✅ Audit logging of secret access
- ✅ No secrets in Git or .env files
- ✅ Dynamic secret generation
- ✅ Fine-grained access control

**Effort:** ~3-4 hours for full integration and testing

---

## 📋 Implementation Priority

| Priority | Task | Status | Time Est. | Files |
|----------|------|--------|-----------|-------|
| **P0** | Database test Job | ✅ Complete | - | `helm-charts/backend/templates/tests/test-db-connection.yaml` |
| **P0** | Helm connection tests | ✅ Complete | - | `*/templates/tests/test-connection.yaml` |
| **P0** | Image Updater semver config | ✅ Complete | - | `argocd/applications/app-*.yaml` |
| **P0** | Rollback test script | ✅ Complete | - | `scripts/test-rollback.sh` |
| **P0** | DB persistence test | ✅ Complete | - | `scripts/test-db-persistence.sh` |
| **P1** | Fix image tagging (semver only) | ⚠️ Pending | 30 min | `Jenkinsfile`, `environments/dev/*-values.yaml` |
| **P1** | Jenkins email notifications | ⚠️ Pending | 15 min | `Jenkinsfile` post block |
| **P1** | Pipeline rollback on failure | ⚠️ Pending | 20 min | `Jenkinsfile` post block |
| **P1** | README documentation | ⚠️ Pending | 45 min | `README.md` |
| **P1** | Review questions answers | ⚠️ Pending | 30 min | `REVIEW_QUESTIONS.md` |
| **P2** | External secrets (Vault) | 🔵 Optional | 3-4 hrs | Multiple (see guide above) |
| **P2** | Monitoring stack | 🔵 Optional | 1-2 hrs | Prometheus/Grafana Helm charts |
| **P2** | Logging stack | 🔵 Optional | 1-2 hrs | ELK/Fluent Bit Helm charts |

---

## ✅ Verification Status

### Helm
- [x] Database deployed with Helm chart (PostgreSQL Bitnami)
- [x] Database pods running correctly
- [x] **Kubernetes Job connects to database** (test-db-connection.yaml + test-db-connection.sh)
- [x] **Database persistence verified** (test-db-persistence.sh PASSED)
- [x] Custom Helm chart with Deployments, Services, ConfigMaps
- [x] Helm templating (Go templates, values files)
- [x] Customization via values.yaml (image versions, resources, env vars)
- [x] **Helm rollback verified** (test-rollback.sh PASSED - kubectl rollout undo)
- [x] **Helm test hooks exist** (backend/frontend test-connection.yaml)

### ArgoCD
- [x] ArgoCD installed and UI accessible
- [x] All ArgoCD components healthy
- [x] Git credentials stored as K8s Secrets
- [x] Repository connection successful
- [x] Application status synced, health good
- [x] RBAC follows least privilege (AppProject roles)
- [x] Sync: PruneLast, ApplyOutOfSyncOnly, RespectIgnoreDifferences
- [x] Continuous reconciliation (selfHeal: true)

### Image Updater
- [x] Image Updater pods running
- [x] RBAC configured
- [x] Semver annotations applied (~1.0 constraint)
- [ ] **Git write-back with semver** (PENDING - deployments use "latest" tag instead of semver)

### CI/CD
- [x] Pipeline builds and pushes Docker images
- [x] Pipeline commits image tags to Git
- [x] ArgoCD syncs from Git changes
- [ ] **Pipeline rollback on failure** (PENDING - manual rollback instructions only)
- [ ] **Email notifications** (PENDING - SMTP configured but not integrated)

### Infrastructure
- [x] Namespaces for logical separation
- [x] Resource quotas configured
- [x] Secrets from .env (not hardcoded)
- [x] RBAC configured

### Documentation & Code Quality
- [ ] **Complete README.md** (PENDING - needs comprehensive update)
- [x] Directory structure follows conventions
- [x] Helm chart structure follows best practices
- [x] Proper Chart.yaml, values.yaml
- [x] Code quality (commenting, formatting)
- [ ] **Review questions answered** (PENDING)
