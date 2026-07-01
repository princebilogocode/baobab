#!/usr/bin/env bash
# bootstrap.sh — scaffold a full-stack mobile app (React + Capacitor + Laravel + MySQL/Redis/Adminer in Docker)
# Usage: bash bootstrap.sh <name> [primaryColor] [bundleId]
set -euo pipefail
NAME="${1:?usage: bootstrap.sh <name> [color] [bundleId]}"
COLOR="${2:-#4F46E5}"
APP="$(echo "$NAME" | tr -cd '[:alnum:]' | tr '[:upper:]' '[:lower:]')"
BUNDLE="${3:-com.${APP}.app}"
[ -n "$APP" ] || { echo "name must contain letters/digits"; exit 1; }
echo "Scaffolding '$APP'  color=$COLOR  bundle=$BUNDLE"

mkdir -p docker/php docker/nginx backend/src app vitrine/assets scripts

cat > docker-compose.yml <<YAML
name: $APP
services:
  app:
    build: { context: ., dockerfile: docker/php/Dockerfile }
    volumes: [ "./backend/src:/var/www/html" ]
    depends_on: { db: { condition: service_healthy }, redis: { condition: service_started } }
    environment:
      DB_HOST: db
      DB_DATABASE: $APP
      DB_USERNAME: $APP
      DB_PASSWORD: secret
      REDIS_HOST: redis
    networks: [ appnet ]
  web:
    image: nginx:1.27-alpine
    ports: [ "8090:80" ]
    volumes:
      - "./backend/src:/var/www/html"
      - "./docker/nginx/default.conf:/etc/nginx/conf.d/default.conf"
    depends_on: [ app ]
    networks: [ appnet ]
  db:
    image: mysql:8.0
    command: --default-authentication-plugin=mysql_native_password
    environment:
      MYSQL_DATABASE: $APP
      MYSQL_USER: $APP
      MYSQL_PASSWORD: secret
      MYSQL_ROOT_PASSWORD: rootsecret
    volumes: [ "db_data:/var/lib/mysql" ]
    ports: [ "3307:3306" ]
    healthcheck:
      test: ["CMD","mysqladmin","ping","-h","localhost","-prootsecret"]
      interval: 5s
      timeout: 5s
      retries: 20
    networks: [ appnet ]
  redis:
    image: redis:7-alpine
    volumes: [ "redis_data:/data" ]
    networks: [ appnet ]
  adminer:
    image: adminer:latest
    ports: [ "8080:8080" ]
    environment: { ADMINER_DEFAULT_SERVER: db, ADMINER_DESIGN: dracula }
    depends_on: [ db ]
    networks: [ appnet ]
volumes: { db_data: {}, redis_data: {} }
networks: { appnet: { driver: bridge } }
YAML

cat > docker/php/Dockerfile <<'DOCKER'
FROM php:8.3-fpm-alpine
RUN apk add --no-cache git unzip icu-dev libzip-dev oniguruma-dev $PHPIZE_DEPS \
 && docker-php-ext-install pdo_mysql intl zip bcmath pcntl opcache \
 && pecl install redis && docker-php-ext-enable redis && rm -rf /tmp/pear
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer
WORKDIR /var/www/html
DOCKER

cat > docker/nginx/default.conf <<'NGINX'
server {
    listen 80;
    root /var/www/html/public;
    index index.php;
    resolver 127.0.0.11 valid=10s ipv6=off;
    set $upstream app:9000;
    location / { try_files $uri $uri/ /index.php?$query_string; }
    location ~ \.php$ {
        include fastcgi_params;
        fastcgi_param SCRIPT_FILENAME $document_root$fastcgi_script_name;
        fastcgi_pass $upstream;
    }
    client_max_body_size 20M;
}
NGINX

cat > .gitignore <<'GIT'
node_modules/
dist/
backend/src/vendor/
backend/src/.env
**/android/
*.keystore
google-services.json
.env*
GIT

cat <<DONE

Files written. Next steps:
  1) docker compose up -d --build
  2) docker compose exec app sh -c "composer create-project laravel/laravel . '^11.0' && composer require laravel/sanctum"
  3) Edit backend/src/.env: DB_HOST=db DB_DATABASE=$APP DB_USERNAME=$APP DB_PASSWORD=secret REDIS_HOST=redis
  4) docker compose exec app php artisan migrate
  5) API -> http://localhost:8090   Adminer -> http://localhost:8080 (server=db user=$APP pass=secret)
  6) Frontend: npm create vite@latest app -- --template react-ts ; add tailwind framer-motion zustand axios react-router-dom @capacitor/core
  7) Capacitor: see references/capacitor-native.md
Primary color $COLOR -> Tailwind theme + design tokens.
DONE
