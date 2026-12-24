# Dev image for backend/ (Laravel API + admin dashboard).
# Pins PHP 8.4, Composer 2 and Node 24 so every developer runs the same toolchain.
# Changing a version here is its own small PR (see specs/.../requirements.md, Decision 8).

FROM node:24-trixie-slim AS node
FROM composer:2 AS composer
FROM mlocati/php-extension-installer:2 AS php-ext

FROM php:8.4-cli-trixie

RUN apt-get update \
 && apt-get install -y --no-install-recommends git unzip \
 && rm -rf /var/lib/apt/lists/*

# PHP extensions for Laravel and PostgreSQL (Supabase)
COPY --from=php-ext /usr/bin/install-php-extensions /usr/local/bin/
RUN install-php-extensions pdo_pgsql pgsql intl zip bcmath pcntl

COPY --from=composer /usr/bin/composer /usr/local/bin/composer

# Node + npm for Vite / Tailwind
COPY --from=node /usr/local/bin/node /usr/local/bin/node
COPY --from=node /usr/local/lib/node_modules /usr/local/lib/node_modules
RUN ln -s ../lib/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm \
 && ln -s ../lib/node_modules/npm/bin/npx-cli.js /usr/local/bin/npx

# Non-root user, so files created in backend/ are not owned by root
RUN groupadd --gid 1000 dev && useradd --uid 1000 --gid 1000 --create-home dev
USER dev
WORKDIR /app
