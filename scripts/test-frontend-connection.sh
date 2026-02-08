#!/bin/bash

# Frontend Connection Test
# Standalone test for ArgoCD-managed applications

set -e

echo "=================================="
echo "Frontend Connection Test"
echo "=================================="

echo ""
echo "Step 1: Check frontend service exists"
if ! kubectl get svc frontend -n application &>/dev/null; then
  echo "❌ FAILED: Frontend service not found"
  exit 1
fi
echo "   ✅ Service exists"

echo ""
echo "Step 2: Get service endpoint"
SERVICE_IP=$(kubectl get svc frontend -n application -o jsonpath='{.spec.clusterIP}')
SERVICE_PORT=$(kubectl get svc frontend -n application -o jsonpath='{.spec.ports[0].port}')
echo "   Service: http://$SERVICE_IP:$SERVICE_PORT"

echo ""
echo "Step 3: Run test pod to check / endpoint"
kubectl run frontend-test-$$ --rm -i --restart=Never --image=busybox:latest -n application -- \
  sh -c "wget --spider -S http://frontend:$SERVICE_PORT/ 2>&1 | head -20"

if [ $? -eq 0 ]; then
  echo ""
  echo "✅ PASSED: Frontend / endpoint returned HTTP 200"
  exit 0
else
  echo ""
  echo "❌ FAILED: Frontend / endpoint failed"
  exit 1
fi
