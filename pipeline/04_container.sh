#!/bin/bash
# Stage 4: Container Image Scanning with Trivy
# Purpose: Scan the built Docker image for OS-level and package-level CVEs.
# Developers pick base images without realizing they contain hundreds of
# vulnerable OS packages. python:3.9.7 (used in this app) has known CVEs.
# In real AppSec, container scanning gates deployments — critical CVEs block release.

REPORT_DIR="$(dirname "$0")/../reports"
REPORT_ABS="$(realpath "$REPORT_DIR")"
TARGET_DIR="$(dirname "$0")/../target-app"
TARGET_ABS="$(realpath "$TARGET_DIR")"
IMAGE_NAME="secureshop-app:latest"

echo ""
echo "=============================================="
echo " STAGE 4: CONTAINER IMAGE SCAN (Trivy)"
echo "=============================================="
echo "Building Docker image..."
echo ""

docker build -t "$IMAGE_NAME" "$TARGET_ABS"

echo ""
echo "Scanning image for OS and package CVEs..."
echo ""

# MSYS_NO_PATHCONV=1 prevents Git Bash from mangling the docker socket path
MSYS_NO_PATHCONV=1 docker run --rm \
  -v //var/run/docker.sock:/var/run/docker.sock \
  -v "$REPORT_ABS:/report" \
  aquasec/trivy:latest \
  image \
  --format json \
  --output /report/trivy-container-report.json \
  "$IMAGE_NAME"

echo ""
echo "[Stage 4 Complete] Report saved to reports/trivy-container-report.json"
echo ""
