#!/bin/bash

set -e

BASE_DIR=$(cd "$(dirname "$0")/.." && pwd)

echo "====================================="
echo "Removing Native Observability Stack"
echo "====================================="

echo "[1/9] Stopping services..."

sudo systemctl stop prometheus || true
sudo systemctl stop loki || true
sudo systemctl stop promtail || true
sudo systemctl stop node_exporter || true
sudo systemctl stop nginx-exporter || true
sudo systemctl stop grafana-server || true

echo "[2/9] Disabling services..."

sudo systemctl disable prometheus || true
sudo systemctl disable loki || true
sudo systemctl disable promtail || true
sudo systemctl disable node_exporter || true
sudo systemctl disable nginx-exporter || true
sudo systemctl disable grafana-server || true

echo "[3/9] Removing systemd service files..."

sudo rm -f /etc/systemd/system/prometheus.service
sudo rm -f /etc/systemd/system/loki.service
sudo rm -f /etc/systemd/system/promtail.service
sudo rm -f /etc/systemd/system/node_exporter.service
sudo rm -f /etc/systemd/system/nginx-exporter.service

sudo systemctl daemon-reload

echo "[4/9] Removing binaries..."

sudo rm -f /usr/local/bin/prometheus
sudo rm -f /usr/local/bin/promtool
sudo rm -f /usr/local/bin/node_exporter
sudo rm -f /usr/local/bin/loki
sudo rm -f /usr/local/bin/promtail
sudo rm -f /usr/local/bin/nginx-prometheus-exporter

echo "[5/9] Removing configuration and data directories..."

echo "[5/9] Removing configuration and data directories..."

sudo rm -rf /etc/prometheus /var/lib/prometheus
sudo rm -rf /etc/loki /var/lib/loki
sudo rm -rf /etc/promtail /var/lib/promtail

# Remove full Grafana state
sudo rm -rf /var/lib/grafana/*
sudo rm -rf /etc/grafana/provisioning/*

# Remove Grafana configs
sudo rm -rf /etc/grafana

# Remove nginx exporter config
sudo rm -f /etc/nginx/conf.d/nginx-status.conf

echo "[6/9] Removing downloaded files..."

rm -rf $BASE_DIR/downloads/prometheus*
rm -rf $BASE_DIR/downloads/node_exporter*
rm -rf $BASE_DIR/downloads/loki*
rm -rf $BASE_DIR/downloads/promtail*
rm -rf $BASE_DIR/downloads/nginx-prometheus-exporter*

echo "[7/9] Removing users..."

sudo userdel prometheus 2>/dev/null || true
sudo userdel loki 2>/dev/null || true
sudo userdel promtail 2>/dev/null || true

echo "[8/9] Removing Grafana..."

sudo apt purge -y grafana || true

sudo apt autoremove -y

echo "[9/9] Reloading systemd..."

sudo systemctl daemon-reexec

echo ""
echo "====================================="
echo "Native Observability Stack Removed Successfully"
echo "====================================="
