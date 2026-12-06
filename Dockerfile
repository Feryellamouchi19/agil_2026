FROM php:8.2-cli

# Installation rapide des extensions PHP précompilées
COPY --from=mlocati/php-extension-installer /usr/bin/install-php-extensions /usr/local/bin/
RUN install-php-extensions pdo_mysql intl zip gd opcache

RUN apt-get update && apt-get install -y git unzip && rm -rf /var/lib/apt/lists/*

# Installation de Composer
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

WORKDIR /app
COPY . .
RUN touch /app/.env

# Installation des dépendances PHP (sans dev)
ENV APP_ENV=prod
ENV COMPOSER_ALLOW_SUPERUSER=1
RUN composer install --no-dev --optimize-autoloader --no-interaction --no-scripts

# Exposition du port 8080 (port par défaut attendu par Fly.io)
EXPOSE 8080

CMD ["sh", "-c", "php bin/console doctrine:migrations:migrate --no-interaction || true; php -S 0.0.0.0:8080 -t public"]
