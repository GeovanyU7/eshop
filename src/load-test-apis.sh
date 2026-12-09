#!/bin/sh
# load-test-apis.sh - runs inside a pod in the cluster:
#   Get-Content .\load-test-apis.sh -Raw | kubectl run load-test-apis --image=golang:alpine -i --rm --restart=Never --pod-running-timeout=5m -- sh

# Install hey if this pod doesn't have it yet. The README's hey-release S3 link now
# returns 403, so build it from the official source (github.com/rakyll/hey) instead.
if ! command -v hey >/dev/null 2>&1; then
  echo "Installing hey..."
  go install github.com/rakyll/hey@v0.1.5
fi

echo "Starting API load tests..."

# The APIs have no Ingress, so call their Services by cluster DNS name (service.namespace)
# Test Catalog API
CATALOG_URL="http://catalog-api.eshop-apis/catalog-api"
echo "Testing Catalog API..."
hey -z 3m -c 30 -q 15 $CATALOG_URL/api/v1/catalog/items &

# Test Basket API
BASKET_URL="http://basket-api.eshop-apis/basket-api"
echo "Testing Basket API..."
hey -z 3m -c 20 -q 10 $BASKET_URL/api/v1/basket &

# Test Ordering API
ORDERING_URL="http://ordering-api.eshop-apis/ordering-api"
echo "Testing Ordering API..."
hey -z 3m -c 25 -q 12 $ORDERING_URL/api/v1/orders &

wait
echo "API load tests completed!"
exit 0  # stop here: PowerShell adds a CRLF after piped text, which sh would try to run
