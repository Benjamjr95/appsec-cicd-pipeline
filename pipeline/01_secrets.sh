#!/bin/bash
# Stage 1: Secret Scanning with Gitleaks
# Purpose: Find hardcoded credentials, API keys, tokens in source code.
# In real AppSec, leaked secrets are a Critical/P1 finding — they give
# attackers direct access to cloud accounts, databases, and third-party services.

REPORT_DIR="$(dirname "$0")/../reports"
TARGET_DIR="$(dirname "$0")/../target-app"
TARGET_ABS="$(realpath "$TARGET_DIR")"

echo ""
echo "=============================================="
echo " STAGE 1: SECRET SCANNING (Gitleaks)"
echo "=============================================="
echo "Scanning for hardcoded secrets in source code..."
echo ""

# MSYS_NO_PATHCONV=1 prevents Git Bash on Windows from mangling Docker volume paths
MSYS_NO_PATHCONV=1 docker run --rm \
  -v "$TARGET_ABS:/repo" \
  zricethezav/gitleaks:latest \
  detect \
  --source /repo \
  --report-format json \
  --report-path /repo/gitleaks-report.json \
  --no-git \
  -v

# Move report to reports folder
cp "$TARGET_DIR/gitleaks-report.json" "$REPORT_DIR/gitleaks-report.json" 2>/dev/null

echo ""
echo "[Stage 1 Complete] Report saved to reports/gitleaks-report.json"
echo ""
