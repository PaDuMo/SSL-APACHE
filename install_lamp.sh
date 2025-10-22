#!/bin/bash
set -e

sudo apt update

sudo apt install apache2 mysql-server php libapache2-mod-php php-mysql -y

echo "Pila LAMP instalada correctamente."
