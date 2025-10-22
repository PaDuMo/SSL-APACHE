#!/bin/bash
set -e
source "$(dirname "$0")/.env"

echo "Creando certificado autofirmado..."
sudo openssl req \
  -x509 -nodes -days 365 \
  -newkey rsa:2048 \
  -keyout /etc/ssl/private/apache-selfsigned.key \
  -out /etc/ssl/certs/apache-selfsigned.crt \
  -subj "/C=$OPENSSL_COUNTRY/ST=$OPENSSL_PROVINCE/L=$OPENSSL_LOCALITY/O=$OPENSSL_ORGANIZATION/OU=$OPENSSL_ORGUNIT/CN=$OPENSSL_COMMON_NAME/emailAddress=$OPENSSL_EMAIL"

echo "Habilitando módulos SSL y rewrite..."
sudo a2enmod ssl
sudo a2enmod rewrite

echo "Habilitando sitio SSL..."
sudo a2ensite default-ssl.conf

echo "Redirigiendo HTTP a HTTPS..."
sudo tee /etc/apache2/sites-available/000-default.conf > /dev/null <<EOF
<VirtualHost *:80>
  DocumentRoot /var/www/html
  RewriteEngine On
  RewriteCond %{HTTPS} off
  RewriteRule ^ https://%{HTTP_HOST}%{REQUEST_URI} [L,R=301]
</VirtualHost>
EOF

echo "Reiniciando Apache..."
sudo systemctl restart apache2

echo "Certificado SSL/TLS autofirmado configurado correctamente."
