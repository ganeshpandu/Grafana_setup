#!/bin/bash

echo "====================================="
echo "Stopping Native Observability Stack"
echo "====================================="

sudo systemctl stop grafana-server

sudo systemctl stop nginx-exporter
sudo systemctl stop node_exporter
sudo systemctl stop promtail
sudo systemctl stop loki
sudo systemctl stop prometheus

sudo systemctl stop nginx

echo ""
echo "====================================="
echo "All Services Stopped"
echo "====================================="
echo ""
