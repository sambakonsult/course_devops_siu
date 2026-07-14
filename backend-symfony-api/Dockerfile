FROM php:8.2-apache

# Install PHP extensions required by Symfony
RUN apt-get update && \
    apt-get install -y libicu-dev libzip-dev zip unzip && \
    docker-php-ext-install intl zip pdo pdo_pgsql && \
    rm -rf /var/lib/apt/lists/*

# Enable Apache rewrite module for Symfony
RUN a2enmod rewrite

# Copy the application source code
COPY . /var/www/html/

# Set proper permissions
RUN chown -R www-data:www-data /var/www/html

# Expose the HTTP port
EXPOSE 80
