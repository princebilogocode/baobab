# Backend — Laravel 11 + Sanctum (real data)

The backend is the source of truth. Every endpoint returns real MySQL rows. No fixtures faking a
network, no in-memory arrays pretending to be a database.

## Auth (token, mobile-friendly)
Use **Sanctum personal access tokens** (not cookie sessions — simpler for Capacitor).
```php
// AuthController@login
$user = User::where('email', $r->email)->first();
if (!$user || !Hash::check($r->password, $user->password)) abort(422, 'Identifiants invalides');
return ['token' => $user->createToken('app')->plainTextToken, 'user' => Presenter::user($user)];
```
Protect routes with `auth:sansanctum` → actually `auth:sanctum`. Return the current user from `/me`.

## Route shape (`routes/api.php`)
```php
Route::prefix('v1')->group(function () {
    Route::get('/ping', fn () => ['ok' => true]);
    Route::get('/config', [ConfigController::class, 'index']);      // public, drives the app
    Route::post('/auth/register', [AuthController::class, 'register']);
    Route::post('/auth/login', [AuthController::class, 'login']);

    Route::middleware('auth:sanctum')->group(function () {
        Route::get('/me', [AuthController::class, 'me']);
        // ... feature routes, all returning real rows
        Route::middleware(EnsureAdmin::class)->prefix('admin')->group(function () {
            // admin-only, gated server-side by role scope
        });
    });
});
```

## Patterns that paid off
- **Presenter** (`app/Support/Presenter.php`): one place that serializes models to the exact JSON the
  frontend types expect, and enforces **gating** (hide phone/coords unless the caller is entitled).
  Gating in the Presenter, never only in the UI.
- **Media via routes, not static nginx.** Store uploads on the `public` disk; serve through
  `MediaController@serve` (`/api/v1/media/{type}/{file}`) because prod nginx routes everything to
  `index.php`. Same route works in dev and prod.
- **Config endpoint.** A public `/config` returns app-wide settings (name, slogan, contacts,
  toggles, refresh interval). The app reads it on boot so the admin controls what's shown.
- **Roles & permissions.** A `roles` table with `scope` (admin|user) + JSON `permissions`. The
  `EnsureAdmin` middleware checks scope. This is how you cleanly separate a user app from an admin app.
- **Presence.** A `TouchPresence` middleware stamps `last_seen_at`; `isOnline()` = within 2 min.

## Seeders — real reference data, non-destructive
- Seed real reference rows (plans, categories, geography), never `User::factory()->count(50)` junk in
  a shipped DB.
- Use `firstOrCreate` (NOT `updateOrCreate`) for anything an admin can later edit, so a redeploy
  never clobbers their changes. One-time value corrections go in a dedicated migration.

## Files & queues
- `CACHE_STORE=redis`, `QUEUE_CONNECTION=redis`. Long work (emails, push, exports) → jobs.
- Scheduler (`routes/console.php` / `app/Console`) for reminders, expiries, cleanup. Run it as its
  own container in prod.

## Validation & errors
- Validate every request (`$r->validate([...])`). Return 422 with field messages.
- Errors speak to the user in the app's voice, in French, and say how to fix it. No stack traces.
```
