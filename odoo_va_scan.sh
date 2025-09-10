#!/bin/bash

# =========================================
# Odoo VA Scan Automation Script
# Supports: Nmap, Nikto, Bandit, Safety, OWASP ZAP
# =========================================
# Usage: ./odoo_va_scan.sh <server-ip/domain> <odoo-dir> [--mode baseline|full]
# Example:
#   ./odoo_va_scan.sh 192.168.1.100 /opt/odoo/custom_addons --mode full
# =========================================

TARGET=$1
ODOO_DIR=$2
MODE="baseline"   # default mode

# Parse optional args
for arg in "$@"; do
  case $arg in
    --mode=*)
      MODE="${arg#*=}"
      shift
      ;;
    --mode)
      MODE="$2"
      shift 2
      ;;
  esac
done

REPORT_DIR="va_scan_reports_$(date +%Y%m%d_%H%M%S)"
mkdir -p $REPORT_DIR

echo "[*] Starting Vulnerability Assessment Scan for Odoo..."
echo "[*] Target: $TARGET"
echo "[*] Odoo Source: $ODOO_DIR"
echo "[*] ZAP Mode: $MODE"
echo "[*] Reports will be saved in $REPORT_DIR"

# ----------------------------
# 1. Nmap Scan
# ----------------------------
echo "[*] Running Nmap scan..."
nmap -sV -p- $TARGET -oN $REPORT_DIR/nmap.txt

# ----------------------------
# 2. Nikto Scan
# ----------------------------
echo "[*] Running Nikto scan..."
nikto -h http://$TARGET:8069 -o $REPORT_DIR/nikto.txt

# ----------------------------
# 3. Bandit Scan
# ----------------------------
if [ -d "$ODOO_DIR" ]; then
  echo "[*] Running Bandit scan on source code..."
  bandit -r $ODOO_DIR -f txt -o $REPORT_DIR/bandit.txt
else
  echo "[!] Odoo source directory not found. Skipping Bandit scan."
fi

# ----------------------------
# 4. Safety Scan
# ----------------------------
if [ -f "$ODOO_DIR/requirements.txt" ]; then
  echo "[*] Running Safety scan on dependencies..."
  safety check -r $ODOO_DIR/requirements.txt --full-report > $REPORT_DIR/safety.txt
else
  echo "[!] requirements.txt not found. Skipping Safety scan."
fi

# ----------------------------
# 5. OWASP ZAP Scan
# ----------------------------
echo "[*] Starting OWASP ZAP ($MODE) scan..."

if [ "$MODE" == "full" ]; then
  ZAP_SCRIPT="zap-full-scan.py"
else
  ZAP_SCRIPT="zap-baseline.py"
fi

docker run -u zap --rm \
  -v $(pwd)/$REPORT_DIR:/zap/wrk/:rw \
  owasp/zap2docker-stable $ZAP_SCRIPT \
  -t http://$TARGET:8069 \
  -r zap_report.html \
  -I

echo "[*] OWASP ZAP report generated: $REPORT_DIR/zap_report.html"

# ----------------------------
# 6. Summary
# ----------------------------
echo "[*] Scan completed!"
echo "Reports generated in: $REPORT_DIR"
ls -1 $REPORT_DIR
