FROM php:8.2-apache

# Extensões PHP e ferramentas usadas pelo Composer
RUN apt-get update \
    && apt-get install -y --no-install-recommends unzip \
    && rm -rf /var/lib/apt/lists/* \
    && docker-php-ext-install mysqli

COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

# Apenas a pasta public/ fica exposta pelo Apache
ENV APACHE_DOCUMENT_ROOT=/var/www/medsync/public
RUN sed -ri 's#/var/www/html#${APACHE_DOCUMENT_ROOT}#g' /etc/apache2/sites-available/*.conf \
    && printf '<Directory ${APACHE_DOCUMENT_ROOT}>\n    AllowOverride All\n    Require all granted\n</Directory>\n' \
       > /etc/apache2/conf-enabled/medsync.conf

WORKDIR /var/www/medsync

# Instala as dependências na primeira execução e inicia o Apache
CMD ["sh", "-c", "[ -f vendor/autoload.php ] || composer install --no-interaction --no-progress; exec apache2-foreground"]
