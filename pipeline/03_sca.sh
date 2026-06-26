#!/bin/bash
# Stage 3: SCA (Software Composition Analysis) with Trivy
# Purpose: Scan your dependencies (requirements.txt, package.json, pom.xml, etc.)
# for known CVEs (Common Vulnerabilities and Exposures).
# Your app is only as secure as its weakest dependency.
# PyJWT 1.7.1 for example has a critical CVE allowing authentication bypass.
# In real AppSec, SCA findings often outnumber SAST findings 10-to-1.

REPORT_DIR="$(dirname "$0")/../reports"
TARGET_DIR="$(dirname "$0")/../target-app"
TARGET_ABS="$(realpath "$TARGET_DIR")"

echo ""
echo "=============================================="
echo " STAGE 3: SCA - DEPENDENCY SCAN (Trivy)"
echo "=============================================="
echo "Scanning dependencies for known CVEs..."
echo ""

MSYS_NO_PATHCONV=1 docker run --rm \
  -v "$TARGET_ABS:/target" \
  aquasec/trivy:latest \
  fs \
  --scanners vuln \
  --format json \
  --output /target/trivy-sca-report.json \
  /target

cp "$TARGET_DIR/trivy-sca-report.json" "$REPORT_DIR/trivy-sca-report.json" 2>/dev/null

echo ""
echo "[Stage 3 Complete] Report saved to reports/trivy-sca-report.json"
echo ""
