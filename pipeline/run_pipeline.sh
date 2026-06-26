#!/bin/bash
# Master Pipeline Script — SecureShop AppSec Pipeline
# Runs all 5 stages in order. In a real CI/CD system (GitHub Actions, GitLab CI),
# each stage would be a separate job that runs automatically on every code push.

SCRIPT_DIR="$(dirname "$0")"

echo ""
echo "##############################################"
echo "#   SECURESHOP APPSEC PIPELINE              #"
echo "#   Powered by: Gitleaks | Semgrep | Trivy | ZAP"
echo "##############################################"
echo ""

bash "$SCRIPT_DIR/01_secrets.sh"
bash "$SCRIPT_DIR/02_sast.sh"
bash "$SCRIPT_DIR/03_sca.sh"
bash "$SCRIPT_DIR/04_container.sh"
bash "$SCRIPT_DIR/05_dast.sh"

echo ""
echo "##############################################"
echo "#   ALL STAGES COMPLETE"
echo "#   Reports are in: reports/"
echo "##############################################"
echo ""
echo "Reports generated:"
ls -lh "$(dirname "$0")/../reports/"
