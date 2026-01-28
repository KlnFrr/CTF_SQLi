FROM php:8.2-fpm

# Installer nginx + mysql + outils
RUN apt-get update && apt-get install -y \
    nginx \
    mariadb-server \
    mariadb-client \
    && docker-php-ext-install mysqli pdo_mysql \
    && apt-get clean

# Dossier web
WORKDIR /var/www/html

# Copier les fichiers web
COPY web/ /var/www/html/

# Copier la config nginx
COPY nginx.conf /etc/nginx/sites-available/default

# Copier le SQL
COPY sql/loginsystem.sql /init.sql

# Variables d'environnement
ENV DB_HOST=localhost \
    DB_NAME=loginsystem \
    DB_USER=root \
    DB_PASSWORD=""

# Script de démarrage
RUN echo '#!/bin/bash\n\
service mariadb start\n\
sleep 5\n\
mysql -u root < /init.sql\n\
php-fpm -D\n\
nginx -g "daemon off;"' > /start.sh \
&& chmod +x /start.sh

EXPOSE 80

CMD ["/start.sh"]

