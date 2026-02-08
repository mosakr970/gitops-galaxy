#!/bin/bash

# Database Persistence Test
# Tests that data survives pod deletion (persistent storage)

set -e

echo "=================================="
echo "Database Persistence Test"
echo "=================================="

# Get credentials
DB_USER=$(kubectl get secret backend-db-credentials -n application -o jsonpath='{.data.username}' | base64 -d)
DB_PASS=$(kubectl get secret backend-db-credentials -n application -o jsonpath='{.data.password}' | base64 -d)
DB_NAME="appdb"
TEST_VALUE="persistence-test-$(date +%s)"

echo ""
echo "Step 1: Insert test data"
kubectl exec -n database postgresql-0 -- env PGPASSWORD="$DB_PASS" psql -h localhost -U "$DB_USER" -d "$DB_NAME" -c "CREATE TABLE IF NOT EXISTS persistence_test (id SERIAL PRIMARY KEY, value TEXT, created_at TIMESTAMP DEFAULT NOW()); INSERT INTO persistence_test (value) VALUES ('$TEST_VALUE'); SELECT * FROM persistence_test WHERE value='$TEST_VALUE';"

echo ""
echo "Step 2: Delete PostgreSQL pod"
kubectl delete pod postgresql-0 -n database

echo ""
echo "Step 3: Wait for pod to restart (60 seconds)"
kubectl wait --for=condition=ready pod/postgresql-0 -n database --timeout=120s

echo ""
echo "Step 4: Query data - confirm it still exists"
RESULT=$(kubectl exec -n database postgresql-0 -- env PGPASSWORD="$DB_PASS" psql -h localhost -U "$DB_USER" -d "$DB_NAME" -t -c "SELECT value FROM persistence_test WHERE value='$TEST_VALUE';")

if echo "$RESULT" | grep -q "$TEST_VALUE"; then
  echo "✅ PASSED: Data survived pod deletion"
  echo "   Found: $TEST_VALUE"
  exit 0
else
  echo "❌ FAILED: Data was lost after pod deletion"
  exit 1
fi