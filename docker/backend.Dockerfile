FROM php:8.5-cli-bookworm

RUN apt-get update \
    && apt-get install -y --no-install-recommends git libicu-dev libpq-dev unzip \
    && docker-php-ext-install intl pdo_pgsql \
    && rm -rf /var/lib/apt/lists/*

RUN pecl install xdebug-3.5.3 \
    && docker-php-ext-enable xdebug \
    && rm -rf /tmp/pear

COPY --from=composer:2 /usr/bin/composer /usr/bin/composer
COPY docker/backend-entrypoint.sh /usr/local/bin/backend-entrypoint
COPY docker/backend-php.ini ${PHP_INI_DIR}/conf.d/zz-task.ini

ARG TASK_UID=1000
ARG TASK_GID=1000

ENV COMPOSER_HOME=/tmp/composer
WORKDIR /app
RUN chown "${TASK_UID}:${TASK_GID}" /app
COPY --chown=${TASK_UID}:${TASK_GID} backend/ ./

USER ${TASK_UID}:${TASK_GID}
RUN composer install --no-interaction --prefer-dist \
    && mkdir -p config/jwt var

ENTRYPOINT ["sh", "/usr/local/bin/backend-entrypoint"]
CMD ["php", "-S", "0.0.0.0:8080", "-t", "public"]
