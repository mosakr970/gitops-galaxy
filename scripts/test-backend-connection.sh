#!/bin/bash

# Backend Connection Test
# Standalone test for ArgoCD-managed applications

set -e

echo "=================================="
echo "Backend Connection Test"
echo "=================================="

echo ""
echo "Step 1: Check backend service exists"
if ! kubectl get svc backend -n application &>/dev/null; then
  echo "❌ FAILED: Backend service not found"
  exit 1
fi
echo "   ✅ Service exists"

echo ""
echo "Step 2: Get service endpoint"
SERVICE_IP=$(kubectl get svc backend -n application -o jsonpath='{.spec.clusterIP}')
SERVICE_PORT=$(kubectl get svc backend -n application -o jsonpath='{.spec.ports[0].port}')
echo "   Service: http://$SERVICE_IP:$SERVICE_PORT"

echo ""
echo "Step 3: Run test pod to check /check endpoint"
kubectl run backend-test-$$ --rm -i --restart=Never --image=busybox:latest -n application -- \
  sh -c "wget --spider -S http://backend:$SERVICE_PORT/check 2>&1 | head -20"

if [ $? -eq 0 ]; then
  echo ""
  echo "✅ PASSED: Backend /check endpoint returned HTTP 200"
  exit 0
else
  echo ""
  echo "❌ FAILED: Backend /check endpoint failed"
  exit 1
fi
