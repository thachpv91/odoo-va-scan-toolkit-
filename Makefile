# ===============================
# Makefile for Odoo VA Scan
# ===============================
# Usage:
#   make scan TARGET=<server-ip/domain> ODOO_DIR=<odoo-source-dir> MODE=baseline|full
# Example:
#   make scan TARGET=192.168.1.100 ODOO_DIR=/opt/odoo/custom_addons MODE=full
# ===============================

TARGET ?= 127.0.0.1
ODOO_DIR ?= .
MODE ?= baseline
REPORT_DIR := $(shell date +va_scan_reports_%Y%m%d_%H%M%S)
PDF_REPORT := odoo_va_report.pdf

.PHONY: scan clean

scan:
	@echo "[*] Running VA Scan on $(TARGET) in mode: $(MODE)..."
	./odoo_va_scan.sh $(TARGET) $(ODOO_DIR) --mode $(MODE)
	@latest_dir=$$(ls -td va_scan_reports_* | head -1); \
	echo "[*] Combining reports from $$latest_dir into PDF..."; \
	python3 combine_reports.py $$latest_dir -o $(PDF_REPORT)
	@echo "[+] Done! Final report: $(PDF_REPORT)"

clean:
	@echo "[*] Cleaning reports..."
	rm -rf va_scan_reports_* $(PDF_REPORT)
	@echo "[+] Cleaned!"
