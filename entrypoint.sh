#!/bin/bash
set -e

echo "========================================="
echo " 🚀 Odoo VA Scan Toolkit"
echo "========================================="

# Ask for TARGET if not set
if [ -z "$TARGET" ]; then
  read -p "👉 Enter Target IP/Domain (e.g., 192.168.1.100): " TARGET
fi

# Ask for ODOO_DIR if not set
if [ -z "$ODOO_DIR" ]; then
  read -p "👉 Enter Odoo source code path inside container (/app/odoo): " ODOO_DIR
fi

# Ask for MODE if not set
if [ -z "$MODE" ]; then
  read -p "👉 Choose scan mode [baseline|full] (default: baseline): " MODE
  MODE=${MODE:-baseline}
fi

echo "[*] Target: $TARGET"
echo "[*] Odoo source: $ODOO_DIR"
echo "[*] Scan mode: $MODE"

# Run make scan
make scan TARGET=$TARGET ODOO_DIR=$ODOO_DIR MODE=$MODE
````