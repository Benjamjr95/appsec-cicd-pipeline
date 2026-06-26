#!/bin/bash
# Stage 5: DAST (Dynamic Application Security Testing) with OWASP ZAP
# Purpose: Attack the RUNNING application like a real attacker would.
# Unlike SAST (reads code), DAST sends real HTTP requests and analyzes responses.
# It finds XSS, SQLi, broken auth, and other runtime vulnerabilities.
# ZAP is the industry-standard open-source DAST tool — used by most AppSec teams.

REPORT_DIR="$(dirname "$0")/../reports"
REPORT_ABS="$(realpath "$REPORT_DIR")"
IMAGE_NAME="secureshop-app:latest"
APP_CONTAINER="secureshop-running"
TARGET_URL="http://secureshop-app:5000"

echo ""
echo "=============================================="
echo " STAGE 5: DAST (OWASP ZAP)"
echo "=============================================="
echo "Starting target application..."
echo ""

# Create a Docker network so ZAP can reach the app by container name
docker network create appsec-net 2>/dev/null || true

# Start the vulnerable app
docker rm -f "$APP_CONTAINER" 2>/dev/null || true
docker run -d \
  --name "$APP_CONTAINER" \
  --network appsec-net \
  "$IMAGE_NAME"

echo "Waiting for app to start..."
sleep 5

echo ""
echo "Running ZAP baseline scan against $TARGET_URL ..."
echo ""

MSYS_NO_PATHCONV=1 docker run --rm \
  --network appsec-net \
  -v "$REPORT_ABS:/zap/wrk" \
  ghcr.io/zaproxy/zaproxy:stable \
  zap-baseline.py \
  -t "$TARGET_URL" \
  -J zap-report.json \
  -r zap-report.html \
  -I

echo ""
echo "Stopping target application..."
docker rm -f "$APP_CONTAINER" 2>/dev/null || true
docker network rm appsec-net 2>/dev/null || true

echo ""
echo "[Stage 5 Complete] Reports saved to reports/zap-report.json and reports/zap-report.html"
echo ""
