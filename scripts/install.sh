#!/bin/bash

set -e

BASE_DIR=$(cd "$(dirname "$0")/.." && pwd)

echo "====================================="
echo "Installing Native Observability Stack"
echo "====================================="

sudo apt update -y

sudo apt install -y \
software-properties-common \
apt-transport-https \
wget \
curl \
tar \
gzip \
unzip \
nginx \
sqlite3

mkdir -p $BASE_DIR/downloads

echo "====================================="
echo "Creating Users"
echo "====================================="

sudo useradd --no-create-home --shell /bin/false prometheus 2>/dev/null || true
sudo useradd --no-create-home --shell /bin/false loki 2>/dev/null || true
sudo useradd --no-create-home --shell /bin/false promtail 2>/dev/null || true

echo "====================================="
echo "Creating Directories"
echo "====================================="

sudo mkdir -p /etc/prometheus
sudo mkdir -p /var/lib/prometheus

sudo mkdir -p /etc/loki
sudo mkdir -p /var/lib/loki

sudo mkdir -p /etc/promtail
sudo mkdir -p /var/lib/promtail

echo "====================================="
echo "Setting Permissions"
echo "====================================="

sudo chown -R prometheus:prometheus /etc/prometheus
sudo chown -R prometheus:prometheus /var/lib/prometheus

sudo chown -R loki:loki /etc/loki
sudo chown -R loki:loki /var/lib/loki

sudo chown -R promtail:promtail /etc/promtail
sudo chown -R promtail:promtail /var/lib/promtail

cd $BASE_DIR/downloads

echo "====================================="
echo "Cleaning Previous Downloads"
echo "====================================="

rm -rf \
prometheus-* \
node_exporter-* \
loki-* \
promtail-* \
nginx-prometheus-exporter* 2>/dev/null || true

echo "====================================="
echo "Installing Prometheus"
echo "====================================="

wget -q https://github.com/prometheus/prometheus/releases/download/v3.4.1/prometheus-3.4.1.linux-amd64.tar.gz

tar -xvf prometheus-3.4.1.linux-amd64.tar.gz

sudo cp prometheus-3.4.1.linux-amd64/prometheus /usr/local/bin/
sudo cp prometheus-3.4.1.linux-amd64/promtool /usr/local/bin/

sudo chmod +x /usr/local/bin/prometheus
sudo chmod +x /usr/local/bin/promtool

echo "====================================="
echo "Installing Node Exporter"
echo "====================================="

wget -q https://github.com/prometheus/node_exporter/releases/download/v1.9.1/node_exporter-1.9.1.linux-amd64.tar.gz

tar -xvf node_exporter-1.9.1.linux-amd64.tar.gz

sudo cp node_exporter-1.9.1.linux-amd64/node_exporter /usr/local/bin/

sudo chmod +x /usr/local/bin/node_exporter

echo "====================================="
echo "Installing Loki"
echo "====================================="

wget -q https://github.com/grafana/loki/releases/download/v3.5.0/loki-linux-amd64.zip

unzip -o loki-linux-amd64.zip

chmod +x loki-linux-amd64

sudo cp loki-linux-amd64 /usr/local/bin/loki

sudo chmod +x /usr/local/bin/loki

echo "====================================="
echo "Installing Promtail"
echo "====================================="

wget -q https://github.com/grafana/loki/releases/download/v3.5.0/promtail-linux-amd64.zip

unzip -o promtail-linux-amd64.zip

chmod +x promtail-linux-amd64

sudo cp promtail-linux-amd64 /usr/local/bin/promtail

sudo chmod +x /usr/local/bin/promtail

echo "====================================="
echo "Installing Nginx Exporter"
echo "====================================="

wget -q https://github.com/nginx/nginx-prometheus-exporter/releases/download/v1.4.2/nginx-prometheus-exporter_1.4.2_linux_amd64.tar.gz

tar -xvf nginx-prometheus-exporter_1.4.2_linux_amd64.tar.gz

chmod +x nginx-prometheus-exporter

sudo cp nginx-prometheus-exporter /usr/local/bin/

sudo chmod +x /usr/local/bin/nginx-prometheus-exporter

echo "====================================="
echo "Installing Grafana"
echo "====================================="

sudo apt install -y grafana

echo "====================================="
echo "Configuring Nginx Metrics Endpoint"
echo "====================================="

sudo mkdir -p /etc/nginx/conf.d

cat <<EOF | sudo tee /etc/nginx/conf.d/nginx-status.conf

server {

    listen 8080;

    location /nginx_status {

        stub_status;

        allow 127.0.0.1;

        deny all;
    }
}
EOF

echo "====================================="
echo "Copying Configurations"
echo "====================================="

sudo cp $BASE_DIR/prometheus/prometheus.yml /etc/prometheus/

sudo cp $BASE_DIR/loki/loki-config.yml /etc/loki/

sudo cp $BASE_DIR/promtail/promtail-config.yml /etc/promtail/

echo "====================================="
echo "Configuring Grafana Provisioning"
echo "====================================="

sudo mkdir -p /etc/grafana/provisioning/datasources
sudo mkdir -p /etc/grafana/provisioning/dashboards
sudo mkdir -p /etc/grafana/provisioning/alerting

sudo rm -rf /etc/grafana/provisioning/datasources/*
sudo rm -rf /etc/grafana/provisioning/dashboards/*
sudo rm -rf /etc/grafana/provisioning/alerting/*.yml

sudo cp -r \
$BASE_DIR/grafana/provisioning/datasources/* \
/etc/grafana/provisioning/datasources/

sudo cp -r \
$BASE_DIR/grafana/provisioning/dashboards/* \
/etc/grafana/provisioning/dashboards/

sudo cp -r \
$BASE_DIR/grafana/provisioning/alerting/* \
/etc/grafana/provisioning/alerting/

sudo chown -R grafana:grafana /etc/grafana/provisioning

find /etc/grafana/provisioning -type d -exec chmod 755 {} \;

find /etc/grafana/provisioning -type f -exec chmod 644 {} \;

echo "====================================="
echo "Configuring Grafana Dashboards"
echo "====================================="

sudo rm -rf /var/lib/grafana/dashboards

sudo ln -s $BASE_DIR/grafana/dashboards /var/lib/grafana/dashboards

sudo chown -R grafana:grafana $BASE_DIR/grafana/dashboards

find $BASE_DIR/grafana/dashboards -type d -exec chmod 755 {} \;

find $BASE_DIR/grafana/dashboards -type f -exec chmod 644 {} \;

echo "====================================="
echo "Fixing Promtail Permissions"
echo "====================================="

sudo usermod -aG adm promtail

echo "====================================="
echo "Installing Services"
echo "====================================="

sudo cp $BASE_DIR/services/prometheus.service /etc/systemd/system/

sudo cp $BASE_DIR/services/loki.service /etc/systemd/system/

sudo cp $BASE_DIR/services/promtail.service /etc/systemd/system/

sudo cp $BASE_DIR/services/node_exporter.service /etc/systemd/system/

sudo cp $BASE_DIR/services/nginx-exporter.service /etc/systemd/system/

echo "====================================="
echo "Configuring Grafana SMTP"
echo "====================================="

echo "" | sudo tee -a /etc/grafana/grafana.ini >/dev/null

sudo tee -a /etc/grafana/grafana.ini < \
/opt/native-observability-platform/grafana/config/smtp.conf >/dev/null

echo "SMTP configuration applied."

echo "====================================="
echo "Reloading Systemd"
echo "====================================="

sudo systemctl daemon-reload

echo "====================================="
echo "Enabling Services"
echo "====================================="

sudo systemctl enable nginx
sudo systemctl enable prometheus
sudo systemctl enable loki
sudo systemctl enable promtail
sudo systemctl enable node_exporter
sudo systemctl enable nginx-exporter
sudo systemctl enable grafana-server

echo "====================================="
echo "Restarting Services"
echo "====================================="

sudo nginx -t

sudo systemctl restart nginx

sudo promtool check config /etc/prometheus/prometheus.yml

sudo systemctl restart prometheus

sudo systemctl restart loki

sudo rm -f /var/lib/promtail/positions.yaml

sudo systemctl restart promtail

sudo systemctl restart node_exporter

sudo systemctl restart nginx-exporter

sudo systemctl restart grafana-server

sleep 10

echo ""
echo "====================================="
echo "Checking Service Health"
echo "====================================="

sudo systemctl is-active prometheus
sudo systemctl is-active loki
sudo systemctl is-active promtail
sudo systemctl is-active node_exporter
sudo systemctl is-active nginx-exporter
sudo systemctl is-active grafana-server

echo ""
echo "====================================="
echo "Native Observability Installed"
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
echo "====================================="
echo "Installation Completed"
echo "====================================="
