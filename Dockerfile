# =========================================
# Dockerfile for Odoo VA Scan Toolkit
# =========================================
FROM debian:stable-slim

ENV DEBIAN_FRONTEND=noninteractive
ENV PYTHONUNBUFFERED=1

# Install dependencies
RUN apt-get update && apt-get install -y \
    python3 python3-pip python3-venv \
    nmap nikto curl unzip git make \
    openjdk-17-jre-headless \
    && rm -rf /var/lib/apt/lists/*

# Install Python security tools
RUN pip install --no-cache-dir bandit safety reportlab beautifulsoup4

# Install OWASP ZAP
RUN curl -L https://github.com/zaproxy/zaproxy/releases/download/v2.15.0/ZAP_2.15.0_Linux.tar.gz \
    -o /tmp/zap.tar.gz \
    && mkdir -p /opt/zap \
    && tar -xzf /tmp/zap.tar.gz -C /opt/zap --strip-components=1 \
    && rm /tmp/zap.tar.gz

ENV PATH="/opt/zap:$PATH"

# Copy scripts
WORKDIR /app
COPY odoo_va_scan.sh combine_reports.py Makefile entrypoint.sh /app/

RUN chmod +x /app/odoo_va_scan.sh /app/entrypoint.sh

ENTRYPOINT ["/app/entrypoint.sh"]
