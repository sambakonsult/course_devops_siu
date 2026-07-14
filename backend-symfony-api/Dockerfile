FROM php:8.2-apache AS builder

RUN apt-get update && \
    apt-get install -y libicu-dev libzip-dev zip unzip git && \
    docker-php-ext-install intl zip pdo pdo_pgsql && \
    rm -rf /var/lib/apt/lists/*

COPY --from=composer:2.7 /usr/bin/composer /usr/bin/composer

WORKDIR /build
COPY composer.json composer.lock ./
RUN composer install --no-dev --optimize-autoloader --no-interaction

FROM php:8.2-apache

RUN apt-get update && \
    apt-get install -y libicu-dev libzip-dev libpq-dev && \
    docker-php-ext-install intl zip pdo pdo_pgsql && \
    rm -rf /var/lib/apt/lists/*

RUN a2enmod rewrite

COPY --from=builder /build/vendor /var/www/html/vendor
COPY . /var/www/html/

RUN chown -R www-data:www-data /var/www/html

ENV APP_ENV=prod
ENV APP_SECRET=8f9b21c563d91480528401fe63fda49a

EXPOSE 80

HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
    CMD curl -f http://localhost/ || exit 1
