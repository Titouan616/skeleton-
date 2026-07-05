#!/bin/bash
set -euo pipefail

yum update -y
yum install -y python3-pip git jq gzip

# Récupération de l'URL de connexion à la base depuis SSM Parameter Store
DB_URL=$(aws ssm get-parameter --name "${db_ssm_path}" --with-decryption --query "Parameter.Value" --output text --region "${aws_region}")

mkdir -p /opt/inventra/backend
cd /opt/inventra/backend

# Décodage des fichiers applicatifs (base64 + gzip)
echo "${app_py}" | base64 -d | gunzip > app.py
echo "${models_py}" | base64 -d | gunzip > models.py

# Dépendances Python
cat > requirements.txt << 'EOF'
flask==3.0.3
flask-cors==4.0.1
flask-sqlalchemy==3.1.1
sqlalchemy==2.0.31
psycopg2-binary==2.9.9
gunicorn==22.0.0
EOF

pip3 install -r requirements.txt

# Création du service systemd du backend
cat > /etc/systemd/system/inventra-backend.service << EOF
[Unit]
Description=Inventra Backend API
After=network.target

[Service]
Environment="DATABASE_URL=$DB_URL"
Environment="PORT=5000"
WorkingDirectory=/opt/inventra/backend
ExecStart=/usr/local/bin/gunicorn --bind 0.0.0.0:5000 --workers 2 app:app
Restart=always

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable --now inventra-backend
