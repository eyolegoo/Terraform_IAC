#cloud-config
package_update: true
package_upgrade: true
packages:
  - git
  - curl
  - nginx
  - mysql-client
runcmd:
  - |
    set -euo pipefail
    # install Node.js LTS
    curl -fsSL https://deb.nodesource.com/setup_lts.x | bash -
    apt-get install -y nodejs build-essential

    # prepare app directory
    mkdir -p /opt/epicbook
    cd /opt/epicbook

    # clone or update repo
    if [ ! -d /opt/epicbook/.git ]; then
      git clone https://github.com/eyolegoo/theepicbook.git /opt/epicbook
    else
      cd /opt/epicbook && git pull
    fi

    cd /opt/epicbook
    npm install --no-audit --no-fund

    # write DB config
    cat > /opt/epicbook/config/config.json <<'EOF'
{
  "development": {
    "username": "${db_app_user}",
    "password": "${db_app_password}",
    "database": "${db_name}",
    "host": "${db_host}",
    "port": "3306",
    "dialect": "mysql",
    "dialectOptions": {
      "ssl": {
        "require": true,
        "rejectUnauthorized": false
      }
    }
  }
}
EOF

    # wait for MySQL to accept connections (retries)
    retries=60
    delay=10
    i=0
    echo "Waiting for MySQL ${db_host} to be reachable..."
    until mysqladmin ping -h "${db_host}" --silent; do
      i=$((i+1))
      if [ $i -ge $retries ]; then
        echo "MySQL did not become reachable (timeout). Continuing; DB import skipped."
        break
      fi
      sleep ${delay}
    done

    if mysqladmin ping -h "${db_host}" --silent; then
      echo "MySQL reachable; creating DB and importing schema..."

      # create database if not exists
      mysql -h "${db_host}" -u"${db_admin_user}" -p'${db_admin_password}' -e "CREATE DATABASE IF NOT EXISTS \`${db_name}\`;" || true

      # create/ensure app user and grant privileges
      mysql -h "${db_host}" -u"${db_admin_user}" -p'${db_admin_password}' -e "CREATE USER IF NOT EXISTS '${db_app_user}'@'%' IDENTIFIED BY '${db_app_password}'; GRANT ALL PRIVILEGES ON \`${db_name}\`.* TO '${db_app_user}'@'%'; FLUSH PRIVILEGES;" || true

      # import schema & seeds (if files exist)
      for f in /opt/epicbook/db/BuyTheBook_Schema.sql /opt/epicbook/db/author_seed.sql /opt/epicbook/db/books_seed.sql; do
        if [ -f "$f" ]; then
          echo "Importing $f"
          mysql -h "${db_host}" -u"${db_admin_user}" -p'${db_admin_password}' "${db_name}" < "$f" || true
        else
          echo "File $f not present; skipping"
        fi
      done
    fi

    # create systemd service to run the Node app
    cat > /etc/systemd/system/epicbook.service <<'EOF'
[Unit]
Description=EpicBook Node App
After=network.target

[Service]
Type=simple
User=root
WorkingDirectory=/opt/epicbook
ExecStart=/usr/bin/node server.js
Restart=on-failure
Environment=NODE_ENV=development

[Install]
WantedBy=multi-user.target
EOF

    systemctl daemon-reload
    systemctl enable epicbook
    systemctl start epicbook || journalctl -u epicbook -n 200

    # configure nginx: serve SPA and reverse-proxy /api to Node backend
    cat > /etc/nginx/sites-available/default <<'EOF'
server {
  listen 80 default_server;
  listen [::]:80 default_server;
  server_name _;

  root /opt/epicbook/public;
  index index.html index.htm;

  location / {
    try_files \$uri \$uri/ @app;
  }

  location @app {
    proxy_pass http://localhost:8080;
    proxy_http_version 1.1;
    proxy_set_header Upgrade \$http_upgrade;
    proxy_set_header Connection 'upgrade';
    proxy_set_header Host \$host;
    proxy_cache_bypass \$http_upgrade;
  }

  location /api {
    proxy_pass http://localhost:8080;
    proxy_http_version 1.1;
    proxy_set_header Upgrade \$http_upgrade;
    proxy_set_header Connection 'upgrade';
    proxy_set_header Host \$host;
    proxy_cache_bypass \$http_upgrade;
  }
}
EOF

    nginx -t && systemctl restart nginx || journalctl -u nginx -n 200
