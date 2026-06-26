#!/bin/bash
# Stage 2: SAST (Static Application Security Testing) with Semgrep
# Purpose: Analyze source code for security vulnerabilities WITHOUT running the app.
# Semgrep uses rule patterns to catch issues like SQL injection, command injection,
# hardcoded secrets, insecure crypto, and more — across many languages.
# In real AppSec, SAST runs on every pull request to catch bugs before merge.

REPORT_DIR="$(dirname "$0")/../reports"
TARGET_DIR="$(dirname "$0")/../target-app"
TARGET_ABS="$(realpath "$TARGET_DIR")"

echo ""
echo "=============================================="
echo " STAGE 2: SAST (Semgrep)"
echo "=============================================="
echo "Scanning source code for security vulnerabilities..."
echo ""

MSYS_NO_PATHCONV=1 docker run --rm \
  -v "$TARGET_ABS:/src" \
  semgrep/semgrep:latest \
  semgrep scan \
  --config "p/python" \
  --config "p/owasp-top-ten" \
  --config "p/jwt" \
  --json \
  --output /src/semgrep-report.json \
  /src

cp "$TARGET_DIR/semgrep-report.json" "$REPORT_DIR/semgrep-report.json" 2>/dev/null

echo ""
echo "[Stage 2 Complete] Report saved to reports/semgrep-report.json"
echo ""
