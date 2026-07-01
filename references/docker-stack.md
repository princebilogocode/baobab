# Docker stack — MySQL + Redis + Adminer + PHP-FPM + nginx

Everything runs in Docker. Dev and prod share the same shape; prod adds a queue + scheduler and
serves the built frontend. Bring this up FIRST and confirm the DB is reachable before coding.

## `docker-compose.yml` (development)

```yaml
name: {{APP}}
services:
  app:                                  # PHP-FPM 8.3 (Laravel)
    build: { context: ., dockerfile: docker/php/Dockerfile }
    volumes: [ "./backend/src:/var/www/html" ]
    depends_on: { db: { condition: service_healthy }, redis: { condition: service_started } }
    environment:
      DB_HOST: db
      DB_DATABASE: {{APP}}
      DB_USERNAME: {{APP}}
      DB_PASSWORD: secret
      REDIS_HOST: redis
    networks: [ appnet ]

  web:                                  # nginx -> php-fpm
    image: nginx:1.27-alpine
    ports: [ "8090:80" ]                # API at http://localhost:8090
    volumes:
      - "./backend/src:/var/www/html"
      - "./docker/nginx/default.conf:/etc/nginx/conf.d/default.conf"
    depends_on: [ app ]
    networks: [ appnet ]

  db:                                   # MySQL 8
    image: mysql:8.0
    command: --default-authentication-plugin=mysql_native_password
    environment:
      MYSQL_DATABASE: {{APP}}
      MYSQL_USER: {{APP}}
      MYSQL_PASSWORD: secret
      MYSQL_ROOT_PASSWORD: rootsecret
    volumes: [ "db_data:/var/lib/mysql" ]
    ports: [ "3307:3306" ]              # optional host access
    healthcheck:
      test: ["CMD", "mysqladmin", "ping", "-h", "localhost", "-prootsecret"]
      interval: 5s
      timeout: 5s
      retries: 20
    networks: [ appnet ]

  redis:
    image: redis:7-alpine
    volumes: [ "redis_data:/data" ]
    networks: [ appnet ]

  adminer:                              # DB UI at http://localhost:8080
    image: adminer:latest
    ports: [ "8080:8080" ]
    environment:
      ADMINER_DEFAULT_SERVER: db
      ADMINER_DESIGN: dracula
    depends_on: [ db ]
    networks: [ appnet ]

volumes: { db_data: {}, redis_data: {} }
networks: { appnet: { driver: bridge } }
```

**Adminer login:** server `db`, user `{{APP}}`, password `secret`, database `{{APP}}` (or root/rootsecret).

## `docker/php/Dockerfile` (dev)

```dockerfile
FROM php:8.3-fpm-alpine
RUN apk add --no-cache git unzip icu-dev libzip-dev oniguruma-dev $PHPIZE_DEPS \
 && docker-php-ext-install pdo_mysql intl zip bcmath pcntl opcache \
 && pecl install redis && docker-php-ext-enable redis \
 && rm -rf /tmp/pear
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer
WORKDIR /var/www/html
```

## `docker/nginx/default.conf`

```nginx
server {
    listen 80;
    root /var/www/html/public;
    index index.php;
    # Dynamic DNS so a recreated `app` container's new IP is re-resolved (prevents 502).
    resolver 127.0.0.11 valid=10s ipv6=off;
    set $upstream app:9000;

    location / { try_files $uri $uri/ /index.php?$query_string; }
    location ~ \.php$ {
        include fastcgi_params;
        fastcgi_param SCRIPT_FILENAME $document_root$fastcgi_script_name;
        fastcgi_pass $upstream;
    }
    client_max_body_size 20M;   # allow document/photo uploads
}
```

## First boot (run once)
```bash
docker compose up -d --build
# create the Laravel app inside the container (if backend/src is empty):
docker compose exec app sh -c "composer create-project laravel/laravel . '^11.0' && composer require laravel/sanctum"
docker compose exec app php artisan migrate
docker compose exec app php artisan serve --host=0.0.0.0 # not needed; nginx already serves
```
Point Laravel's `.env` at `DB_HOST=db`, `REDIS_HOST=redis`, `CACHE_STORE=redis`, `QUEUE_CONNECTION=redis`.

## Production notes (see `deployment.md`)
- Add `queue` (`php artisan queue:work`) and `scheduler` (loop calling `schedule:run`) services.
- Serve the built frontend with a tiny nginx SPA container, or ship it to cPanel separately.
- Prod PHP image: `composer install --no-dev`, a clean `.dockerignore` (exclude `vendor`,
  `bootstrap/cache/*.php`, `.env`), and an entrypoint that waits for the DB then migrates.
- Keep the nginx `resolver` block above in prod too — it is what stops the post-deploy 502.
```
