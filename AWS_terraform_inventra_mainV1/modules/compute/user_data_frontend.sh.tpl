#!/bin/bash
set -euo pipefail

yum update -y
yum install -y nginx gzip

mkdir -p /usr/share/nginx/html/
# Les fichiers du frontend sont injectés ici (décodés depuis base64 + gzip)
echo "${index_html}" | base64 -d | gunzip > /usr/share/nginx/html/index.html
echo "${style_css}" | base64 -d | gunzip > /usr/share/nginx/html/style.css
echo "${app_js}" | base64 -d | gunzip > /usr/share/nginx/html/app.js

cat > /etc/nginx/conf.d/inventra.conf << 'EOF'
server {
    listen 80;
    root /usr/share/nginx/html;
    index index.html;

    location / {
        try_files $uri $uri/ /index.html;
    }

    location /api/ {
        proxy_pass http://${backend_private_ip}:5000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }

    location /health {
        proxy_pass http://${backend_private_ip}:5000/health;
    }
}
EOF

# Suppression de la configuration nginx par défaut
rm -f /etc/nginx/conf.d/default.conf || true

systemctl enable --now nginx
systemctl restart nginx
