#!/bin/bash

echo "====================================="
echo "Starting Native Observability Stack"
echo "====================================="

sudo systemctl start nginx

sudo systemctl start prometheus
sudo systemctl start loki
sudo systemctl start promtail
sudo systemctl start node_exporter
sudo systemctl start nginx-exporter
sudo systemctl start grafana-server

echo ""
echo "====================================="
echo "All Services Started"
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
