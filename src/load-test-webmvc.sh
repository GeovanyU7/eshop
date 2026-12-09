#!/bin/sh
# load-test-webmvc.sh - runs inside a pod in the cluster:
#   Get-Content .\load-test-webmvc.sh -Raw | kubectl run load-test-webmvc --image=golang:alpine -i --rm --restart=Never --pod-running-timeout=5m -- sh

# Install hey if this pod doesn't have it yet. The README's hey-release S3 link now
# returns 403, so build it from the official source (github.com/rakyll/hey) instead.
if ! command -v hey >/dev/null 2>&1; then
  echo "Installing hey..."
  go install github.com/rakyll/hey@v0.1.5
fi

echo "Starting load test for WebMVC..."

# Go through the ingress controller with the Ingress host name, so NGINX spreads
# requests over every webmvc pod, including the new ones the HPA adds
INGRESS_URL="http://ingress-nginx-controller.ingress-nginx"
WEBMVC_HOST="webmvc.eshop.local"

# Start multiple concurrent load tests
echo "Running load test for 5 minutes with 50 concurrent connections..."
hey -z 5m -c 50 -q 10 -host $WEBMVC_HOST $INGRESS_URL/ &

echo "Running burst load test..."
hey -z 2m -c 100 -q 20 -host $WEBMVC_HOST $INGRESS_URL/catalog &

wait
echo "Load tests completed!"
exit 0  # stop here: PowerShell adds a CRLF after piped text, which sh would try to run
