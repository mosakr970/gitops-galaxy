#!/bin/bash

# Helm Rollback Test
# Tests that rollback restores application to previous working state

set -e

echo "=================================="
echo "Helm Rollback Test"
echo "=================================="

# Check if backend application exists
if ! kubectl get deployment backend -n application &>/dev/null; then
  echo "❌ Backend deployment not found. Deploy first with ArgoCD."
  exit 1
fi

echo ""
echo "Step 1: Get current working version"
CURRENT_IMAGE=$(kubectl get deployment backend -n application -o jsonpath='{.spec.template.spec.containers[0].image}')
echo "   Current image: $CURRENT_IMAGE"

echo ""
echo "Step 2: Deploy broken version (bad image tag 'nonexistent')"
kubectl set image deployment/backend backend=10.100.200.100:5000/diagnostic_backend:nonexistent -n application

echo ""
echo "Step 3: Wait 30 seconds for rollout to fail"
sleep 30

POD_STATUS=$(kubectl get pods -n application -l app=backend -o jsonpath='{.items[0].status.phase}')
echo "   Pod status: $POD_STATUS (should be failing)"

if [ "$POD_STATUS" = "Running" ]; then
  echo "⚠️  WARNING: Pod still running with bad image (unexpected)"
fi

echo ""
echo "Step 4: Rollback to previous revision"
kubectl rollout undo deployment/backend -n application

echo ""
echo "Step 5: Wait for rollback to complete"
kubectl rollout status deployment/backend -n application --timeout=120s

echo ""
echo "Step 6: Verify pods are healthy"
READY_PODS=$(kubectl get deployment backend -n application -o jsonpath='{.status.readyReplicas}')
DESIRED_PODS=$(kubectl get deployment backend -n application -o jsonpath='{.spec.replicas}')
ROLLBACK_IMAGE=$(kubectl get deployment backend -n application -o jsonpath='{.spec.template.spec.containers[0].image}')

echo "   Ready pods: $READY_PODS/$DESIRED_PODS"
echo "   Current image: $ROLLBACK_IMAGE"

if [ "$READY_PODS" = "$DESIRED_PODS" ] && [ "$ROLLBACK_IMAGE" = "$CURRENT_IMAGE" ]; then
  echo "✅ PASSED: Rollback successful, application restored"
  exit 0
else
  echo "❌ FAILED: Rollback did not restore application"
  exit 1
fi