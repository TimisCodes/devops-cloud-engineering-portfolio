#!/bin/bash
set -euxo pipefail

dnf update -y
dnf install -y nginx
rm -f /etc/nginx/conf.d/default.conf

cat > /usr/share/nginx/html/index.html <<'HTML'
<!doctype html>
<html>
<head><title>AWS Three-Tier Application</title></head>
<body>
  <h1>AWS Three-Tier Application</h1>
  <p>Web tier is running behind an Application Load Balancer.</p>
  <p>Try the backend endpoint: <a href="/api">/api</a></p>
</body>
</html>
HTML

cat > /etc/nginx/conf.d/three-tier.conf <<'NGINX'
server {
    listen 80 default_server;
    server_name _;

    location / {
        root /usr/share/nginx/html;
        index index.html;
    }

    location /api {
        proxy_pass http://${internal_alb_dns}:3000;
        proxy_http_version 1.1;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    }
}
NGINX

nginx -t
systemctl enable nginx
systemctl restart nginx
