# GitOps Galaxy - Requirements Roadmap

## Current Status: ~80% Complete

Based on analysis against [REVIEW_QUESTIONS.md](REVIEW_QUESTIONS.md).

---

## COMPLETED Requirements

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

---

## MISSING Requirements (Action Items)

### P0 - Critical (Must Have)

#### 1. Database Test Job
**Requirement:** "Create a custom Kubernetes job script to connect to the database and test its functionality"
**Verification:** "A Kubernetes job exists and successfully connects to the deployed database. Verify the job execution log shows successful connection and completion of basic database operations."

**File to create:** `helm-charts/backend/templates/tests/test-db-connection.yaml`

```yaml
# Helm test hook - runs with: helm test backend -n application
apiVersion: batch/v1
kind: Job
metadata:
  name: {{ include "backend.fullname" . }}-db-test
  annotations:
    "helm.sh/hook": test
spec:
  template:
    spec:
      containers:
      - name: db-test
        image: bitnami/postgresql:latest
        command: ['sh', '-c']
        args:
        - |
          echo "Testing PostgreSQL connection..."
          PGPASSWORD=$DATABASE_PASSWORD psql -h $DATABASE_HOST -U $DATABASE_USER -d $DATABASE_NAME -c "
            CREATE TABLE IF NOT EXISTS test_table (id SERIAL PRIMARY KEY, data TEXT, created_at TIMESTAMP DEFAULT NOW());
            INSERT INTO test_table (data) VALUES ('helm-test-$(date +%s)');
            SELECT * FROM test_table;
            DROP TABLE test_table;
          "
          echo "Database test completed successfully!"
        env:
        - name: DATABASE_HOST
          value: "postgresql.database.svc.cluster.local"
        - name: DATABASE_USER
          valueFrom:
            secretKeyRef:
              name: backend-db-credentials
              key: username
        - name: DATABASE_PASSWORD
          valueFrom:
            secretKeyRef:
              name: backend-db-credentials
              key: password
        - name: DATABASE_NAME
          value: "appdb"
      restartPolicy: Never
  backoffLimit: 3
```

**Also create standalone Job:** `scripts/test-db.yaml` for direct `kubectl apply`

---

#### 2. Database Persistence Verification
**Requirement:** "Insert test data, delete the database pod, confirm data exists after pod restart"

**File to create:** `scripts/test-db-persistence.sh`
```bash
# 1. Insert test data
# 2. Delete pod: kubectl delete pod postgresql-0 -n database
# 3. Wait for pod restart
# 4. Query data - confirm still exists
```

---

#### 3. Image Updater: Semantic Versioning (NOT latest)
**Requirement:** "Configure the Image Updater to use the Git write-back method with semantic versioning tracking patches"
**Verification:** "Push image v1.0.1 → Git updated. Push v1.1.0 or v2.0.0 → Git NOT updated (patch only)"

**Current:** Uses `latest` strategy in `app-backend.yaml` and `app-frontend.yaml`
**Fix:** Change Image Updater annotations:

```yaml
# In app-backend.yaml:
argocd-image-updater.argoproj.io/backend.update-strategy: semver
argocd-image-updater.argoproj.io/backend.allow-tags: "regexp:^\\d+\\.\\d+\\.\\d+$"
argocd-image-updater.argoproj.io/backend.semver-constraint: ~1.0
```

This constrains updates to patch versions only (1.0.x), ignoring minor (1.1.0) and major (2.0.0).

---

#### 4. Helm Rollback Verification
**Requirement:** "Deploy a broken version → Execute rollback → Confirm application returns to previous stable state"

**File to create:** `scripts/test-rollback.sh`
```bash
# 1. Deploy working version
# 2. Deploy broken version (bad image tag)
# 3. Run: helm rollback backend 1 -n application
# 4. Verify pods healthy again
```

---

#### 5. Helm Test Hooks
**Requirement:** "The student can explain the methods for testing Helm charts, including the use of Helm test hooks and the helm test command"

**Files to create:**
- `helm-charts/backend/templates/tests/test-connection.yaml` - HTTP test to /check
- `helm-charts/frontend/templates/tests/test-connection.yaml` - HTTP test to /

---

### P1 - Important (Should Have)

#### 6. Pipeline Rollback on Failure
**Requirement:** "Deploy a broken version → Confirm pipeline detects failure → Verify automatic rollback"

**Current Jenkinsfile:** Has post-failure handling but no automatic rollback
**Fix:** Add rollback stage in Jenkinsfile post-failure block

---

#### 7. Documentation
**Requirement:** "Complete project overview, detailed setup instructions, comprehensive usage guide"

**File to create/update:** `README.md` should include:
- Project overview & architecture diagram
- Setup instructions (./setup.sh)
- Usage guide (how to deploy changes, access services)
- Directory structure explanation
- Rollback procedures
- Troubleshooting

---

### P2 - Nice to Have (Extra)

#### 8. External Secret Management (Vault)
**Requirement (Extra):** "Integrate HashiCorp Vault or another secret management solution"

This is an **extra requirement** - not mandatory. Current approach (K8s Secrets from .env) is acceptable.

---

## Implementation Roadmap

### Phase 1: Critical Fixes (1-2 hours)

```
[ ] 1. Create database test Job (Helm test hook)
        → helm-charts/backend/templates/tests/test-db-connection.yaml
        → scripts/test-db.yaml (standalone)

[ ] 2. Fix Image Updater to use semver
        → Update argocd/applications/app-backend.yaml annotations
        → Update argocd/applications/app-frontend.yaml annotations

[ ] 3. Create Helm test hooks
        → helm-charts/backend/templates/tests/test-connection.yaml
        → helm-charts/frontend/templates/tests/test-connection.yaml
```

### Phase 2: Verification Scripts (30 min)

```
[ ] 4. Create database persistence test script
        → scripts/test-db-persistence.sh

[ ] 5. Create rollback test script
        → scripts/test-rollback.sh
```

### Phase 3: Documentation (1 hour)

```
[ ] 6. Update README.md with full documentation
        → Project overview & architecture
        → Setup instructions
        → Usage guide
        → Directory structure
        → Rollback procedures

[ ] 7. Add pipeline rollback in Jenkinsfile
        → post { failure { ... rollback ... } }
```

### Phase 4: Extra Credit (Optional)

```
[ ] 8. External secret management (Vault)
```

---

## Verification Checklist (from REVIEW_QUESTIONS.md)

### Helm
- [x] Database deployed with Helm chart (PostgreSQL Bitnami)
- [x] Database pods running correctly
- [ ] **Kubernetes Job connects to database and runs operations**
- [ ] **Database persistence verified (insert → delete pod → data survives)**
- [x] Custom Helm chart with Deployments, Services, ConfigMaps
- [x] Helm templating (Go templates, values files)
- [x] Customization via values.yaml (image versions, resources, env vars)
- [ ] **Helm rollback verified (deploy broken → rollback → restored)**
- [ ] **Helm test hooks exist and pass**

### ArgoCD
- [x] ArgoCD installed and UI accessible
- [x] All ArgoCD components healthy
- [x] Git credentials stored as K8s Secrets
- [x] Repository connection successful
- [x] Application status synced, health good
- [x] RBAC follows least privilege (AppProject roles)
- [x] Sync: PruneLast (delete after deploy)
- [x] Sync: ApplyOutOfSyncOnly
- [x] Sync: RespectIgnoreDifferences
- [x] Continuous reconciliation (selfHeal: true)

### Image Updater
- [x] Image Updater pods running
- [x] RBAC configured (image-updater role)
- [ ] **Git write-back with semver (patch only)**
- [ ] **Push v1.0.1 → Git updated**
- [ ] **Push v1.1.0/v2.0.0 → Git NOT updated**

### CI/CD
- [x] Pipeline builds and pushes Docker images
- [x] Pipeline commits image tags to Git
- [x] ArgoCD syncs from Git changes
- [x] ArgoCD Application management in pipeline
- [ ] **Pipeline rollback on failure**

### Infrastructure
- [x] Namespaces for logical separation
- [x] Resource quotas configured
- [x] Secrets from .env (not hardcoded)
- [x] RBAC configured

### Documentation & Code Quality
- [ ] **Complete README.md** (overview, setup, usage)
- [x] Directory structure follows conventions
- [x] Helm chart structure follows best practices
- [x] Proper Chart.yaml, values.yaml
- [x] Code quality (commenting, formatting)

---

## Quick Reference: What to Build Next

| Priority | Task | Time Est. | Files |
|----------|------|-----------|-------|
| P0 | Database test Job | 15 min | `helm-charts/backend/templates/tests/test-db-connection.yaml` |
| P0 | Helm connection tests | 15 min | `*/templates/tests/test-connection.yaml` |
| P0 | Image Updater semver | 10 min | `argocd/applications/app-backend.yaml`, `app-frontend.yaml` |
| P0 | Rollback test script | 15 min | `scripts/test-rollback.sh` |
| P1 | DB persistence test | 10 min | `scripts/test-db-persistence.sh` |
| P1 | Pipeline rollback | 20 min | `Jenkinsfile` post block |
| P1 | README documentation | 45 min | `README.md` |
| P2 | External secrets (Vault) | 2+ hrs | Extra credit |

**Total estimated time to 100%: ~2-3 hours**
