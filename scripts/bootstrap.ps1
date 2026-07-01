# bootstrap.ps1 — scaffold a full-stack mobile app (React + Capacitor + Laravel + MySQL/Redis/Adminer in Docker)
# Usage: .\bootstrap.ps1 -Name myapp -PrimaryColor "#E8521A" [-BundleId com.acme.myapp]
param(
  [Parameter(Mandatory=$true)][string]$Name,
  [string]$PrimaryColor = "#4F46E5",
  [string]$BundleId = ""
)
$ErrorActionPreference = "Stop"
$app = ($Name -replace '[^a-zA-Z0-9]', '').ToLower()
if (-not $app) { throw "Name must contain letters/digits" }
if (-not $BundleId) { $BundleId = "com.$app.app" }
Write-Host "Scaffolding '$app'  color=$PrimaryColor  bundle=$BundleId" -ForegroundColor Cyan

# --- folders ---
$dirs = @("docker/php","docker/nginx","backend/src","app","vitrine/assets","scripts")
foreach ($d in $dirs) { New-Item -ItemType Directory -Force -Path $d | Out-Null }

# --- docker-compose.yml ---
$compose = @"
name: $app
services:
  app:
    build: { context: ., dockerfile: docker/php/Dockerfile }
    volumes: [ "./backend/src:/var/www/html" ]
    depends_on: { db: { condition: service_healthy }, redis: { condition: service_started } }
    environment:
      DB_HOST: db
      DB_DATABASE: $app
      DB_USERNAME: $app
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
      MYSQL_DATABASE: $app
      MYSQL_USER: $app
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
"@
Set-Content -Path "docker-compose.yml" -Value $compose -Encoding utf8

# --- Dockerfile (dev) --- single-quoted here-string: literal $ and \
$dockerfile = @'
FROM php:8.3-fpm-alpine
RUN apk add --no-cache git unzip icu-dev libzip-dev oniguruma-dev $PHPIZE_DEPS \
 && docker-php-ext-install pdo_mysql intl zip bcmath pcntl opcache \
 && pecl install redis && docker-php-ext-enable redis && rm -rf /tmp/pear
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer
WORKDIR /var/www/html
'@
Set-Content -Path "docker/php/Dockerfile" -Value $dockerfile -Encoding utf8

# --- nginx conf (resolver fix baked in) --- single-quoted: literal nginx $vars
$nginx = @'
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
'@
Set-Content -Path "docker/nginx/default.conf" -Value $nginx -Encoding utf8

# --- .gitignore ---
@"
node_modules/
dist/
backend/src/vendor/
backend/src/.env
**/android/
*.keystore
google-services.json
.env*
"@ | Set-Content -Path ".gitignore" -Encoding utf8

Write-Host "`nFiles written. Next steps:" -ForegroundColor Green
Write-Host "  1) docker compose up -d --build" -ForegroundColor Yellow
Write-Host '  2) docker compose exec app sh -c "composer create-project laravel/laravel . ''^11.0'' && composer require laravel/sanctum"' -ForegroundColor Yellow
Write-Host "  3) Edit backend/src/.env: DB_HOST=db DB_DATABASE=$app DB_USERNAME=$app DB_PASSWORD=secret REDIS_HOST=redis" -ForegroundColor Yellow
Write-Host "  4) docker compose exec app php artisan migrate" -ForegroundColor Yellow
Write-Host "  5) API -> http://localhost:8090   Adminer -> http://localhost:8080 (server=db user=$app pass=secret)" -ForegroundColor Yellow
Write-Host "  6) Frontend: npm create vite@latest app -- --template react-ts ; then add tailwind, framer-motion, zustand, axios, react-router-dom, @capacitor/core" -ForegroundColor Yellow
Write-Host "  7) Capacitor: see references/capacitor-native.md" -ForegroundColor Yellow
Write-Host "`nPrimary color $PrimaryColor -> put it in the Tailwind theme + design tokens." -ForegroundColor Green
