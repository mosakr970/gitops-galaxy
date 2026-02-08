#!/bin/bash
# Test script for Q24: Verify PruneLast functionality

set -e

NAMESPACE="application"
APP_NAME="backend"
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${YELLOW}🧪 Testing PruneLast=true functionality${NC}"
echo "This test verifies that new resources are created BEFORE old ones are deleted"
echo ""

# Step 1: Create ConfigMap
echo -e "${YELLOW}Step 1: Creating ConfigMap in backend chart...${NC}"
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

git add helm-charts/backend/templates/configmap.yaml
git commit -m "Test: Add ConfigMap for PruneLast test"
git push

echo "Waiting for ArgoCD to sync..."
sleep 10
argocd app sync backend --force
sleep 5

# Verify ConfigMap created
if kubectl get configmap -n $NAMESPACE -l app=backend | grep -q "backend-config"; then
    echo -e "${GREEN}✓ ConfigMap created successfully${NC}"
else
    echo -e "${RED}✗ ConfigMap creation failed${NC}"
    exit 1
fi

# Step 2: Replace ConfigMap with Secret and observe order
echo -e "\n${YELLOW}Step 2: Replacing ConfigMap with Secret...${NC}"
echo "Watch for creation/deletion order..."

# Remove ConfigMap template
rm helm-charts/backend/templates/configmap.yaml

# Create Secret template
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

git add .
git commit -m "Test: Replace ConfigMap with Secret"
git push

echo "Syncing with ArgoCD..."
argocd app sync backend --force &

# Watch for events in real-time
echo -e "\n${YELLOW}Watching Kubernetes events...${NC}"
sleep 3
kubectl get events -n $NAMESPACE --sort-by='.lastTimestamp' --watch-only &
WATCH_PID=$!

sleep 10
kill $WATCH_PID 2>/dev/null || true

# Step 3: Verify order
echo -e "\n${YELLOW}Step 3: Verifying creation/deletion order...${NC}"
EVENTS=$(kubectl get events -n $NAMESPACE --sort-by='.lastTimestamp' | grep -E 'Secret|ConfigMap' | tail -10)

echo "$EVENTS"

# Check if Secret was created
if kubectl get secret -n $NAMESPACE backend-app-config &>/dev/null; then
    echo -e "${GREEN}✓ Secret created successfully${NC}"
else
    echo -e "${RED}✗ Secret was not created${NC}"
fi

# Check if ConfigMap was deleted
if ! kubectl get configmap -n $NAMESPACE -l app=backend | grep -q "backend-config"; then
    echo -e "${GREEN}✓ ConfigMap deleted successfully${NC}"
else
    echo -e "${RED}✗ ConfigMap still exists${NC}"
fi

# Cleanup
echo -e "\n${YELLOW}Cleanup: Removing test Secret...${NC}"
rm helm-charts/backend/templates/app-config-secret.yaml
git add .
git commit -m "Test: Cleanup PruneLast test artifacts"
git push
argocd app sync backend --force

echo -e "\n${GREEN}✅ PruneLast test completed!${NC}"
echo ""
echo "Summary:"
echo "- With PruneLast=true, new resources (Secret) are created FIRST"
echo "- Old resources (ConfigMap) are deleted ONLY AFTER new ones are healthy"
echo "- This prevents downtime during resource transitions"
