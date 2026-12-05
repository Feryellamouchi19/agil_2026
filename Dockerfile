FROM php:8.2-cli

# Installation des dépendances système et extensions PHP pour Symfony + MySQL
RUN apt-get update && apt-get install -y \
    git unzip libzip-dev libicu-dev libpng-dev libonig-dev \
    && docker-php-ext-install pdo_mysql intl zip gd opcache \
    && rm -rf /var/lib/apt/lists/*

# Installation de Composer
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

WORKDIR /app
COPY . .

# Installation des dépendances PHP (sans dev)
ENV APP_ENV=prod
RUN composer install --no-dev --optimize-autoloader --no-interaction

# Exposition du port 8080 (port par défaut attendu par Fly.io)
EXPOSE 8080

CMD ["php", "-S", "0.0.0.0:8080", "-t", "public"]
