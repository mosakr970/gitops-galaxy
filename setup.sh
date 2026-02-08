#!/bin/bash
set -euo pipefail

# ============================================
# GitOps Galaxy - Setup Script
# ============================================
# Sets up the entire GitOps Galaxy infrastructure:
#   - Minikube cluster
#   - Namespaces & resource quotas (via Helm)
#   - ArgoCD + Image Updater (via Helm)
#   - PostgreSQL (via Helm)
#   - Backend & Frontend (via ArgoCD)
#   - Jenkins CI/CD & Registry (via ArgoCD)

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

# ---- Load .env ----
if [ ! -f .env ]; then
    echo "ERROR: .env file not found. Copy .env.example to .env and fill in values."
    exit 1
fi
set -a
source .env
set +a

# ---- Configuration ----
MINIKUBE_CPUS="${MINIKUBE_CPUS:-4}"
MINIKUBE_MEMORY="${MINIKUBE_MEMORY:-8192}"
MINIKUBE_DISK="${MINIKUBE_DISK:-40g}"
MINIKUBE_DRIVER="${MINIKUBE_DRIVER:-docker}"
ARGOCD_CHART_VERSION="${ARGOCD_CHART_VERSION:-5.51.0}"
IMAGE_UPDATER_CHART_VERSION="${IMAGE_UPDATER_CHART_VERSION:-0.9.1}"
POSTGRESQL_CHART_VERSION="${POSTGRESQL_CHART_VERSION:-18.2.4}"
GITEA_REPO_URL="https://gitea.kood.tech/${GITEA_REPO_USERNAME}/${GITEA_REPO_NAME}.git"

# ---- Color helpers ----
RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; BLUE='\033[0;34m'; NC='\033[0m'
log()    { echo -e "${GREEN}[OK]${NC} $*"; }
warn()   { echo -e "${YELLOW}[!!]${NC} $*"; }
err()    { echo -e "${RED}[ERR]${NC} $*"; }
info()   { echo -e "${BLUE}[..]${NC} $*"; }
header() { echo -e "\n${BLUE}======== $* ========${NC}"; }

# ---- Prerequisites ----
check_prerequisites() {
    header "Checking prerequisites"
    for cmd in minikube kubectl helm; do
        command -v "$cmd" &>/dev/null || { err "$cmd not found"; exit 1; }
        log "$cmd found"
    done
}

# ---- Minikube ----
setup_minikube() {
    header "Setting up Minikube"

    if minikube status &>/dev/null; then
        warn "Minikube already running — deleting old cluster..."
        minikube delete
    fi

    info "Starting Minikube (${MINIKUBE_MEMORY}Mi memory, ${MINIKUBE_CPUS} CPUs)..."
    minikube start \
        --cpus="$MINIKUBE_CPUS" \
        --memory="$MINIKUBE_MEMORY" \
        --disk-size="$MINIKUBE_DISK" \
        --driver="$MINIKUBE_DRIVER" \
        --addons=ingress,metrics-server,default-storageclass,storage-provisioner

    # Wait for cluster to be fully ready
    info "Waiting for cluster to stabilize..."
    kubectl wait --for=condition=Ready nodes --all --timeout=120s
    
    log "Minikube started"
}

# ---- Namespaces & quotas (via Helm) ----
setup_namespaces() {
    header "Creating namespaces"
    helm upgrade --install namespaces helm-charts/namespaces/ \
        --namespace default \
        --wait --timeout 60s
    # ArgoCD namespace managed separately (needs to exist before ArgoCD install)
    kubectl create namespace argocd --dry-run=client -o yaml | kubectl apply -f -
    log "Namespaces ready"
}

# ---- Helm repos ----
setup_helm_repos() {
    header "Adding Helm repos"
    helm repo add bitnami https://charts.bitnami.com/bitnami 2>/dev/null || true
    helm repo add argo https://argoproj.github.io/argo-helm 2>/dev/null || true
    helm repo update
    log "Helm repos updated"
}

# ---- ArgoCD ----
setup_argocd() {
    header "Installing ArgoCD"

    helm upgrade --install argocd argo/argo-cd \
        --namespace argocd \
        --version "$ARGOCD_CHART_VERSION" \
        -f argocd-values.yaml \
        --wait --timeout 180s

    kubectl rollout status deployment/argocd-server -n argocd --timeout=60s

    local pw
    pw=$(kubectl -n argocd get secret argocd-initial-admin-secret \
         -o jsonpath="{.data.password}" 2>/dev/null | base64 -d || echo "")
    [ -n "$pw" ] && log "ArgoCD admin password: $pw"
    log "ArgoCD installed"
}

# ---- Image Updater ----
setup_image_updater() {
    header "Installing ArgoCD Image Updater"
    kubectl apply -f argocd/image-updater/rbac.yaml

    helm upgrade --install argocd-image-updater argo/argocd-image-updater \
        --namespace argocd \
        --version "$IMAGE_UPDATER_CHART_VERSION" \
        -f argocd/image-updater/values.yaml \
        --wait --timeout 120s

    log "Image Updater installed"
}

# ---- ArgoCD credentials & project ----
setup_argocd_config() {
    header "Configuring ArgoCD (repo creds + project)"

    kubectl apply -f - <<EOF
apiVersion: v1
kind: Secret
metadata:
  name: gitea-repo-creds
  namespace: argocd
  labels:
    argocd.argoproj.io/secret-type: repo-creds
type: Opaque
stringData:
  type: git
  url: ${GITEA_REPO_URL}
  username: ${GITEA_REPO_USERNAME}
  password: ${GITEA_TOKEN}
EOF

    kubectl apply -f argocd/projects/gitops-galaxy.yaml
    log "ArgoCD configured"
}

# ---- PostgreSQL ----
setup_postgresql() {
    header "Installing PostgreSQL"

    # Clean previous installs
    helm uninstall postgresql -n database --no-hooks 2>/dev/null || true
    kubectl delete statefulset,pod,pvc --all -n database --ignore-not-found --force --grace-period=0 2>/dev/null || true
    sleep 3

    helm upgrade --install postgresql bitnami/postgresql \
        --namespace database \
        --version "$POSTGRESQL_CHART_VERSION" \
        -f environments/dev/postgresql-values.yaml \
        --set auth.postgresPassword="${POSTGRES_ADMIN_PASSWORD}" \
        --set auth.username="${POSTGRES_USER}" \
        --set auth.password="${POSTGRES_PASSWORD}" \
        --set auth.database="${POSTGRES_DB}" \
        --wait --timeout 300s

    log "PostgreSQL running"
}

# ---- Applications (ArgoCD) ----
setup_applications() {
    header "Deploying applications via ArgoCD"

    kubectl apply -f argocd/applications/app-backend.yaml
    kubectl apply -f argocd/applications/app-frontend.yaml

    info "Waiting for ArgoCD sync..."
    local waited=0
    while [ $waited -lt 120 ]; do
        local bh fh
        bh=$(kubectl get application backend -n argocd -o jsonpath='{.status.health.status}' 2>/dev/null || echo "Unknown")
        fh=$(kubectl get application frontend -n argocd -o jsonpath='{.status.health.status}' 2>/dev/null || echo "Unknown")
        [ "$bh" = "Healthy" ] && [ "$fh" = "Healthy" ] && { log "Backend: Healthy | Frontend: Healthy"; return 0; }
        info "Backend: $bh | Frontend: $fh (${waited}s)"
        sleep 10; waited=$((waited + 10))
    done
    warn "Apps may still be syncing — check: argocd app list"
}


# ---- Secrets (from .env) ----
setup_secrets() {
    header "Creating secrets from .env"

    # Backend database credentials
    kubectl -n application create secret generic backend-db-credentials \
        --from-literal=username="${POSTGRES_USER}" \
        --from-literal=password="${POSTGRES_PASSWORD}" \
        --dry-run=client -o yaml | kubectl apply -f -
    log "Backend DB credentials secret created"

    # Jenkins environment secret
    kubectl -n ci-cd create secret generic jenkins-env \
        --from-literal=JENKINS_ADMIN_ID="${JENKINS_ADMIN_ID}" \
        --from-literal=JENKINS_ADMIN_PASSWORD="${JENKINS_ADMIN_PASSWORD}" \
        --from-literal=SMTP_EMAIL="${SMTP_EMAIL}" \
        --from-literal=SMTP_PASSWORD="${SMTP_PASSWORD}" \
        --from-literal=GITEA_REPO_NAME="${GITEA_REPO_NAME}" \
        --from-literal=GITEA_REPO_EMAIL="${GITEA_REPO_EMAIL}" \
        --from-literal=GITEA_TOKEN="${GITEA_TOKEN}" \
        --dry-run=client -o yaml | kubectl apply -f -
    log "Jenkins env secret created"
}

# ---- CI/CD ----
setup_cicd() {
    header "Deploying CI/CD stack"

    kubectl apply -f argocd/applications/app-ci-cd.yaml

    info "Waiting for CI/CD to sync..."
    local waited=0
    while [ $waited -lt 120 ]; do
        local ch
        ch=$(kubectl get application ci-cd -n argocd -o jsonpath='{.status.health.status}' 2>/dev/null || echo "Unknown")
        [ "$ch" = "Healthy" ] && { log "CI/CD: Healthy"; return 0; }
        info "CI/CD: $ch (${waited}s)"
        sleep 10; waited=$((waited + 10))
    done
    warn "CI/CD may still be syncing — check: argocd app list"
}

# ---- Verification ----
verify_deployment() {
    header "Verification"

    for ns in application database argocd ci-cd; do
        echo -e "\n${YELLOW}--- $ns ---${NC}"
        kubectl get pods -n "$ns" 2>/dev/null || echo "  (empty)"
    done

    echo ""
    info "ArgoCD apps:"
    kubectl get applications -n argocd 2>/dev/null || true

    echo ""
    info "Helm releases:"
    helm list -A 2>/dev/null || true

    echo ""
    log "Setup complete!"
    echo ""
    info "Access:"
    info "  ArgoCD:     kubectl port-forward svc/argocd-server -n argocd 8080:443"
    info "  Jenkins:    kubectl port-forward svc/jenkins -n ci-cd 8081:8080"
    info "  Frontend:   kubectl port-forward svc/frontend -n application 3000:3000"
    info "  Backend:    kubectl port-forward svc/backend -n application 5000:5000"
    info "  PostgreSQL: kubectl port-forward svc/postgresql -n database 5432:5432"
}

# ---- Main ----
main() {
    header "GitOps Galaxy - Full Setup"
    info "Sourced .env with GITEA_REPO_USERNAME=${GITEA_REPO_USERNAME}"
    echo ""

    check_prerequisites
    setup_minikube
    setup_namespaces
    setup_helm_repos
    setup_argocd
    setup_image_updater
    setup_argocd_config
    setup_secrets
    setup_postgresql
    setup_applications
    setup_cicd
    verify_deployment
}

main "$@"
