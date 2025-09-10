# Odoo VA Scan Toolkit 🛡️

An **open-source toolkit** for performing **Vulnerability Assessment (VA Scan)** on **Odoo applications**.  
It integrates multiple popular security tools:

* 🔎 **Nmap** – Network port & service scanning
* 🌐 **Nikto** – Web server vulnerability analysis
* 🐍 **Bandit** – Static analysis for Python code
* 📦 **Safety** – Dependency vulnerability scanning (`requirements.txt`)
* 🕷 **OWASP ZAP** – Web application security scanning (OWASP Top 10)
* 📑 **Report Combiner (Python)** – Aggregate all results into a single **PDF report**

---

## 📂 Project Structure

```

odoo-va-scan/
├── odoo\_va\_scan.sh        # Main script to run all tools
├── combine\_reports.py     # Python script to combine reports into PDF
├── Makefile               # Make automation
├── Dockerfile             # Build container with all tools
├── docker-compose.yml     # Docker Compose integration
├── entrypoint.sh          # Entrypoint script for the container
└── README.md              # Documentation

````

---

## 🚀 Usage

### 1. Direct installation (Linux/Mac)

#### Requirements

- `nmap`
- `nikto`
- `python3`, `pip`
- `bandit`
- `safety`
- Python libs: `reportlab`, `beautifulsoup4`

#### Install on Linux (Ubuntu/Debian)

```bash
# Update packages
sudo apt update

# Install required tools
sudo apt install -y nmap nikto python3 python3-pip

# Install Python packages
pip3 install bandit safety reportlab beautifulsoup4
````

#### Install on MacOS (Homebrew)

```bash
brew install nmap nikto python3
pip3 install bandit safety reportlab beautifulsoup4
```

---

### Run scan

```bash
make scan TARGET=192.168.1.100 ODOO_DIR=/opt/odoo MODE=baseline
```

For a **deeper scan**:

```bash
make scan TARGET=192.168.1.100 ODOO_DIR=/opt/odoo MODE=full
```

📌 **Explanation:**

* `MODE=baseline`: quick scan (5–10 minutes). Focuses on **OWASP Top 10** and common misconfigurations. Safe for staging/production environments.
* `MODE=full`: deep scan (can take hours). Includes **active scanning** (SQL injection, XSS, Path Traversal...). May generate heavy traffic and should be used only in staging/testing.

Results:

* 📂 Folder `va_scan_reports_YYYYMMDD_HHMMSS/` → raw reports
* 📑 File `odoo_va_report.pdf` → consolidated report

---

### 2. Run with Docker (recommended)

#### Build image

```bash
docker build -t odoo-va-scan .
```

#### Run scan

Example: scan server `192.168.1.100` with Odoo source at `/home/user/odoo_custom`:

```bash
docker run --rm \
  -v $(pwd)/reports:/app/reports \
  -v /home/user/odoo_custom:/app/odoo \
  odoo-va-scan \
  make scan TARGET=192.168.1.100 ODOO_DIR=/app/odoo MODE=baseline
```

For deep scan:

```bash
docker run --rm \
  -v $(pwd)/reports:/app/reports \
  -v /home/user/odoo_custom:/app/odoo \
  odoo-va-scan \
  make scan TARGET=192.168.1.100 ODOO_DIR=/app/odoo MODE=full
```

📂 Reports will be stored in `./reports` on your host.

---

### 3. Run with Docker Compose (interactive mode)

```bash
# Build image
docker-compose build

# Run scan (will ask interactively for TARGET, ODOO_DIR, MODE)
docker-compose up
```

When running, the container will prompt:

```
👉 Enter Target IP/Domain (e.g., 192.168.1.100): 
👉 Enter Odoo source code path inside container (/app/odoo): 
👉 Choose scan mode [baseline|full] (default: baseline):
```

📂 Reports will be available in `./reports/`.

---

## 📊 Reports Generated

1. **Nmap** → `nmap.txt`
2. **Nikto** → `nikto.txt`
3. **Bandit** → `bandit.txt`
4. **Safety** → `safety.txt`
5. **OWASP ZAP** → `zap_report.html` (baseline or full)
6. **Consolidated PDF** → `odoo_va_report.pdf`

---

## ⚠️ Notes

* **Baseline scan**: quick, safe for production.
* **Full scan**: slow, aggressive, may cause disruptions → use in staging/test environments.
* Always review scan permissions before testing production systems.

---

## 🛠 Roadmap

* [ ] Add export in JSON/CSV
* [ ] Add lightweight dashboard to view scan results

---

## 📜 License

MIT License © 2025