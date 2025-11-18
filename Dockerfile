FROM php:7.4-apache

LABEL maintainer="Armory Lite"
LABEL description="Armory Lite - WoW Character Profile Viewer"

# Set working directory
WORKDIR /var/www/html

# Install system dependencies
RUN apt-get update && apt-get install -y \
    git \
    curl \
    libpng-dev \
    libonig-dev \
    libxml2-dev \
    libzip-dev \
    zip \
    unzip \
    libfreetype6-dev \
    libjpeg62-turbo-dev \
    libwebp-dev \
    libxpm-dev \
    zlib1g-dev \
    libicu-dev \
    g++ \
    && rm -rf /var/lib/apt/lists/*

# Install PHP extensions
RUN docker-php-ext-configure gd \
    --with-freetype \
    --with-jpeg \
    --with-webp \
    --with-xpm \
    && docker-php-ext-install -j$(nproc) \
    pdo \
    pdo_mysql \
    mysqli \
    mbstring \
    exif \
    pcntl \
    bcmath \
    gd \
    zip \
    intl \
    opcache

# Install Redis extension
RUN pecl install redis-5.3.7 \
    && docker-php-ext-enable redis

# Enable Apache modules
RUN a2enmod rewrite headers expires deflate filter

# Install Composer
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

# Copy custom PHP configuration
COPY docker/php/php.ini /usr/local/etc/php/conf.d/custom.ini

# Set Apache document root
ENV APACHE_DOCUMENT_ROOT=/var/www/html/app/webroot
RUN sed -ri -e 's!/var/www/html!${APACHE_DOCUMENT_ROOT}!g' /etc/apache2/sites-available/*.conf
RUN sed -ri -e 's!/var/www/!${APACHE_DOCUMENT_ROOT}!g' /etc/apache2/apache2.conf /etc/apache2/conf-available/*.conf

# Copy application files
COPY . /var/www/html

# Create necessary directories and set permissions
RUN mkdir -p \
    app/tmp/cache/models \
    app/tmp/cache/persistent \
    app/tmp/cache/views \
    app/tmp/logs \
    app/tmp/sessions \
    app/tmp/tests \
    app/webroot/img/icons \
    && chown -R www-data:www-data \
    app/tmp \
    app/webroot/img/icons \
    && chmod -R 755 app/tmp

# Install PHP dependencies
RUN if [ -f composer.json ]; then \
    composer install --no-dev --optimize-autoloader --no-interaction; \
    fi

# Copy config files if they don't exist
RUN if [ ! -f app/config/config.php ] && [ -f app/config/config.php-default ]; then \
    cp app/config/config.php-default app/config/config.php; \
    fi

RUN if [ ! -f app/config/database.php ] && [ -f app/config/database.php-default ]; then \
    cp app/config/database.php-default app/config/database.php; \
    fi

# Set proper permissions for Apache
RUN chown -R www-data:www-data /var/www/html

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
    CMD curl -f http://localhost/ || exit 1

# Expose port 80
EXPOSE 80

# Start Apache
CMD ["apache2-foreground"]
