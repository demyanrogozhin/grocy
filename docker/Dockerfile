# syntax=docker/dockerfile:1

# grocy application image (php-fpm + nginx in one container) for linux/amd64
# and linux/arm64 (OpenWrt routers).
#
# The application tree is NOT taken from the build context: it is fetched FROM
# the operator's branch pinned to the exact commit in SRC_SHA, so the image
# records precisely which tree it was built from. To update the pin, bump
# SRC_SHA here AND in compose.yaml (or set SRC_SHA in .env - it wins); previous
# pins stay recorded in git history.
#
# Base images are multi-arch (linux/amd64 + linux/arm64 verified via registry
# manifest index, 2026-12-13): php:8.5-fpm-alpine, composer:2, node:24-alpine.
# grocy requires PHP >= 8.5.0 with fileinfo, pdo_sqlite, gd, ctype, intl,
# zlib, mbstring, filter, iconv, tokenizer, json (helpers/PrerequisiteChecker.php).
# The php:*-fpm-alpine base already ships ctype, fileinfo, filter, iconv,
# json, mbstring, tokenizer, zlib, pdo_sqlite and sqlite3; only gd, intl and
# opcache are compiled below.

ARG PHP_IMAGE=php:8.5-fpm-alpine
ARG COMPOSER_IMAGE=composer:2
# node >= 24 is required by the js build: @zxing/library@0.23.0 (locked in
# yarn.lock) declares engines.node >= 24.0.0 and yarn 1 hard-fails on the
# mismatch (found by the no-docker build rehearsal on 2026-12-13; node 22
# aborts the install, node 24 completes it). node:24-alpine is multi-arch
# (linux/amd64 + linux/arm64 registry manifest verified 2026-12-13).
ARG NODE_IMAGE=node:24-alpine

# --- source: fetch the pinned commit once, share it with the build stages ----
FROM ${NODE_IMAGE} AS source
ARG SRC_REPO=demyanrogozhin/grocy
ARG SRC_BRANCH=int/mcp
ARG SRC_SHA=3546eee98a1d4fbe9992c8d6ea2a4033fc2b9ed5
RUN apk add --no-cache git \
 && git init /src \
 && git -C /src remote add origin "https://github.com/${SRC_REPO}.git" \
 && git -C /src fetch --depth 1 origin "${SRC_SHA}" \
 && test "$(git -C /src rev-parse FETCH_HEAD)" = "${SRC_SHA}" \
 && git -C /src checkout --detach FETCH_HEAD

# --- php build: compile extensions, install composer dependencies ------------
FROM ${PHP_IMAGE} AS php-build
RUN apk add --no-cache --virtual .php-build-deps \
      icu-dev \
      libpng-dev \
      libjpeg-turbo-dev \
      freetype-dev \
      sqlite-dev \
 && docker-php-ext-configure gd --with-freetype --with-jpeg \
 && docker-php-ext-install -j"$(nproc)" gd intl pdo_sqlite \
 # opcache is compiled into php:8.5 alpine builds (docker-php-ext-enable would fail)
 && mv "$PHP_INI_DIR/php.ini-production" "$PHP_INI_DIR/php.ini" \
 && sed -i 's/^expose_php = On/expose_php = Off/' "$PHP_INI_DIR/php.ini"
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer
WORKDIR /app
# composer dependencies first: cached until composer.lock changes
COPY --from=source /src/composer.json /src/composer.lock ./
RUN composer install --no-dev --no-interaction --no-progress --optimize-autoloader
COPY --from=source /src /app
RUN composer dump-autoload --optimize --no-dev

# --- js build: yarn production dependencies into public/packages -------------
FROM ${NODE_IMAGE} AS js-build
WORKDIR /app
# the project .yarnrc (--modules-folder public/packages --install.production ...)
# comes with the pinned source, so a plain yarn install mirrors the upstream
# release assembly
COPY --from=source /src/package.json /src/yarn.lock /src/.yarnrc ./
# yarn needs git: locked deps resolve some tarballs via git; node alpine lacks it
RUN apk add --no-cache git \
 && corepack enable \
 && corepack prepare yarn@1.22.22 --activate \
 && yarn install --frozen-lockfile --production

# --- runtime: fpm + nginx, no build tooling ----------------------------------
FROM ${PHP_IMAGE} AS runtime
ARG SRC_REPO=demyanrogozhin/grocy
ARG SRC_SHA=3546eee98a1d4fbe9992c8d6ea2a4033fc2b9ed5
RUN apk add --no-cache \
      nginx \
      icu-libs \
      libpng \
      libjpeg-turbo \
      freetype \
      sqlite-libs
# compiled extensions + ini snippets + production php.ini from the build stage
COPY --from=php-build /usr/local/lib/php/extensions/ /usr/local/lib/php/extensions/
COPY --from=php-build /usr/local/etc/php/conf.d/ /usr/local/etc/php/conf.d/
COPY --from=php-build /usr/local/etc/php/php.ini /usr/local/etc/php/php.ini
COPY --from=php-build /app /app
COPY --from=js-build /app/public/packages /app/public/packages
COPY nginx.conf /etc/nginx/http.d/default.conf
COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod 0755 /usr/local/bin/entrypoint.sh \
 && mkdir -p /data
ENV GROCY_DATAPATH=/data
VOLUME /data
EXPOSE 80
# first boot runs database migrations on request; give that time before failing
HEALTHCHECK --interval=30s --timeout=30s --start-period=180s --retries=3 \
  CMD ["wget", "-q", "--spider", "-T", "25", "http://127.0.0.1/"]
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
CMD ["nginx", "-g", "daemon off;"]
LABEL org.opencontainers.image.title="grocy (int/mcp build)" \
      org.opencontainers.image.description="grocy php-fpm+nginx single container (amd64/arm64, OpenWrt)" \
      org.opencontainers.image.source="https://github.com/${SRC_REPO}" \
      org.opencontainers.image.revision="${SRC_SHA}"
