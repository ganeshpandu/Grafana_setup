#!/bin/bash

echo "====================================="
echo "Restarting Native Observability Stack"
echo "====================================="

sudo systemctl restart nginx

sudo systemctl restart prometheus
sudo systemctl restart loki
sudo systemctl restart promtail
sudo systemctl restart node_exporter
sudo systemctl restart nginx-exporter
sudo systemctl restart grafana-server

echo ""
echo "====================================="
echo "All Services Restarted"
echo "====================================="
echo ""

echo "Grafana:"
echo "http://localhost:3000"

echo ""

echo "Prometheus:"
echo "http://localhost:9090"

echo ""

echo "Loki:"
echo "http://localhost:3100/ready"

echo ""

echo "Nginx Exporter:"
echo "http://localhost:9113/metrics"

echo ""
