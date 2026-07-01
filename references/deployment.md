# Deployment — Docker host (Dokploy) + APK + landing

## Backend on a Docker host (Dokploy example)
- Use `docker-compose.prod.yml`: `app` (PHP), `web` (nginx), `db`, `redis`, `queue`, `scheduler`,
  and optionally `admin-web` (built SPA). Put `web` on both the app network and the reverse-proxy
  network (Traefik/dokploy-network) so HTTPS + Let's Encrypt terminate at the proxy.
- Prod PHP image: `composer install --no-dev --no-scripts`, then `php artisan config:cache`.
- Entrypoint waits for the DB (PDO loop), runs `migrate --force` (+ seed when `RUN_MIGRATIONS=true`),
  `package:discover`, `config:cache`, then starts php-fpm.
- Point a subdomain at the API (`api.<domain>`), one at the admin (`admin.<domain>`).

## The gotchas that WILL bite (learned the hard way)
1. **Clean build context.** `.dockerignore` must exclude `src/vendor`, `src/bootstrap/cache/*.php`,
   and `src/.env`. A leftover dev provider (e.g. Pail) or stale cached config breaks the prod boot.
2. **nginx 502 after every redeploy.** nginx caches the old `app` container IP. Permanent fix: the
   `resolver 127.0.0.11 valid=10s; set $upstream app:9000; fastcgi_pass $upstream;` block from
   `docker-stack.md`. Quick unblock: restart the `web` container.
3. **Non-destructive seeder.** `firstOrCreate` for admin-editable rows so a deploy never overwrites
   live prices/content. One-time corrections → a dedicated migration.
4. **Media on Laravel routes**, not static nginx (prod nginx sends everything to `index.php`).
5. **Migrations + seed at boot**, guarded by an env flag, so first deploy provisions the DB.

## APK
- Build with the **real API domain**: `.env.production` → `VITE_API_URL=https://api.<domain>/api/v1`
  (Capacitor won't proxy a domain; only `localhost` is intercepted).
- `npm run build && npx cap sync android && (cd android && ./gradlew assembleDebug)` with
  `JAVA_HOME` = JDK 17.
- If there are two apps, **rebuild AND reinstall BOTH** after any shared-code change — otherwise the
  second app runs stale code and looks "broken".
- `adb install -r app-debug.apk`. Verify the real flows on device.

## Landing page
- Static files → cPanel `public_html` (or any static host). Zip `vitrine/` including the APK.
- Set the DNS A record to the host IP; issue HTTPS.

## Secrets & git
- `.gitignore`: `.env*`, `*.keystore`, `google-services.json`, `node_modules`, `vendor`.
- Never print secrets into tool output or commit them. Publish the private repo via the user's own
  Git client if the automated path is blocked.

## Ship a `memoire.md`
Record: prod URLs, admin accounts (placeholders), the gotchas above, and the "nothing hardcoded,
admin controls everything" principle. Future-you and the user will need it.
```
