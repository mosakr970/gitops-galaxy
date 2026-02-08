#!/bin/bash

# Database Connection Test
# Standalone test for database connectivity (equivalent to Helm test)

set -e

echo "=================================="
echo "Database Connection Test"
echo "=================================="

echo ""
echo "Step 1: Get database credentials"
DB_USER=$(kubectl get secret backend-db-credentials -n application -o jsonpath='{.data.username}' | base64 -d)
DB_PASS=$(kubectl get secret backend-db-credentials -n application -o jsonpath='{.data.password}' | base64 -d)
DB_HOST="postgresql.database.svc.cluster.local"
DB_NAME="appdb"
TEST_VALUE="standalone-test-$(date +%s)"

echo "   Host: $DB_HOST"
echo "   User: $DB_USER"
echo "   Database: $DB_NAME"

echo ""
echo "Step 2: Run test pod to connect to database"
cat <<EOF | kubectl apply -f -
apiVersion: v1
kind: Pod
metadata:
  name: db-connection-test
  namespace: application
spec:
  containers:
  - name: db-test
    image: bitnami/postgresql:latest
    command: ['sh', '-c']
    args:
    - |
      set -e
      echo "Testing database connection..."
      export PGPASSWORD
      psql -h \$DATABASE_HOST -U \$DATABASE_USER -d \$DATABASE_NAME -c "CREATE TABLE IF NOT EXISTS standalone_test (id SERIAL PRIMARY KEY, data TEXT, created_at TIMESTAMP DEFAULT NOW());" >/dev/null
      psql -h \$DATABASE_HOST -U \$DATABASE_USER -d \$DATABASE_NAME -c "INSERT INTO standalone_test (data) VALUES ('$TEST_VALUE');" >/dev/null
      psql -h \$DATABASE_HOST -U \$DATABASE_USER -d \$DATABASE_NAME -c "SELECT COUNT(*) as total_tests FROM standalone_test;"
      echo "✅ Database connection test PASSED"
    env:
    - name: DATABASE_HOST
      value: "$DB_HOST"
    - name: DATABASE_USER
      value: "$DB_USER"
    - name: PGPASSWORD
      value: "$DB_PASS"
    - name: DATABASE_NAME
      value: "$DB_NAME"
  restartPolicy: Never
EOF

echo ""
echo "Step 3: Wait for test pod to complete"
kubectl wait --for=condition=ready pod/db-connection-test -n application --timeout=30s || true
sleep 5

echo ""
echo "Step 4: Get test results"
kubectl logs db-connection-test -n application

POD_STATUS=$(kubectl get pod db-connection-test -n application -o jsonpath='{.status.phase}')
echo ""
echo "   Pod status: $POD_STATUS"

echo ""
echo "Step 5: Cleanup test pod"
kubectl delete pod db-connection-test -n application --ignore-not-found=true

if [ "$POD_STATUS" = "Succeeded" ]; then
  echo ""
  echo "✅ PASSED: Database connection test completed successfully"
  exit 0
else
  echo ""
  echo "❌ FAILED: Database connection test failed"
  exit 1
fi
