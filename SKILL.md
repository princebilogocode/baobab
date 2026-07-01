---
name: baobab
description: >
  Baobab — build a complete, production-real full-stack mobile app from scratch:
  React + TypeScript + Vite frontend, Capacitor native mobile for BOTH Android and iOS
  (camera, GPS, push, filesystem, haptics...), and a Laravel + MySQL + Redis + Adminer
  backend running entirely in Docker. Use whenever someone wants to create a new app,
  mobile app, or full-stack app with a REAL backend (no mocks, no fake data), real native
  device features, polished animations, human (anti-AI) marketing copy, and hyper-fluid
  performance. Triggers: "crée une app", "build me an app", "nouvelle application mobile",
  "full-stack app", "app avec caméra/GPS", "app iOS et Android", "React + Laravel + Docker".
author: Prince BILOGO
contact: "+226 73 80 38 73"
version: "1.1.0"
license: MIT
---

# 🌳 Baobab — Full-Stack Mobile App Factory
> Par **Prince BILOGO** · +226 73 80 38 73
>
> Racines profondes (backend Laravel/MySQL/Redis en Docker), large canopée (React + mobile
> Android **et** iOS via Capacitor). Un arbre solide : des apps **100% réelles**, sans mock.

Build a real app end to end: a Dockerized Laravel/MySQL/Redis/Adminer backend, a React+Vite
frontend, and native Android + iOS builds via Capacitor with real device features. No mocks, no
placeholder data, no "this would call an API" comments — everything is wired to real data.

## Non-negotiable principles
1. **100% real, zero mock.** Every screen reads/writes a real endpoint backed by MySQL. Build the
   feature, never stub it. No fake arrays, no fake `setTimeout` "network" calls, no lorem ipsum.
2. **Real native features, Android AND iOS.** Camera, geolocation, push, filesystem, haptics, share
   through Capacitor plugins, with permissions wired per platform AND a graceful web fallback.
3. **Anti-AI content.** All user-facing copy follows `stop-slop`: active voice, no em dashes, no
   "not X but Y", specific over vague.
4. **Marketed, not just functional.** Apply `cro` + `copywriting` to onboarding, paywalls, empty
   states and the landing page. Sell the benefit.
5. **Beautiful, deliberate animation.** Framer Motion in-app; GSAP + ScrollTrigger on the site.
6. **Hyper-fluid.** Lazy routes, no `backdrop-filter: blur()` on persistent surfaces, transform/opacity
   only, debounced polling. See `references/performance.md`.
7. **Distinctive design.** Invoke `frontend-design`. Never the generic template look.

## Workflow — follow in order

### Step 0 — Confirm the brief (once, briefly)
Ask ONLY: app name, one-line purpose, primary color, target platforms (Android / iOS / both), and
which native features are needed. Default everything else and state your defaults. Don't interrogate.

### Step 1 — Scaffold
Two options, pick by how much you want automated:
- **Simple** (writes the Docker stack + folders, you drive the rest):
  `scripts/bootstrap.ps1 -Name <app> -PrimaryColor "#RRGGBB"` (or `bootstrap.sh`).
- **Advanced — "va plus loin"** (Docker stack + Laravel + Sanctum + Vite app + Tailwind + Framer
  Motion + Zustand + Capacitor + plugins + Android/iOS, all installed and wired):
  `scripts/create-app.ps1 -Name <app> -PrimaryColor "#RRGGBB" -Platforms android,ios -Features camera,geolocation,push`
  (or `create-app.sh`). Read the `scripts/create-app.ps1` header for all flags.

### Step 2 — Docker backend
Bring the stack up (`app`/`web`/`db`/`redis`/`adminer`). Verify Adminer on `:8080` and the API on
`:8090`. Do not proceed until the DB is reachable and migrations run. See `references/docker-stack.md`.

### Step 3 — Backend features (real data)
Migrations → models → controllers → routes → seeders (real reference data). Sanctum token auth.
Media via Laravel routes. `references/backend-laravel.md`.

### Step 4 — Frontend
Typed API client, Zustand, lazy routes, a small design system. Wire every screen to the real API.
Apply `frontend-design`. `references/frontend-react.md`.

### Step 5 — Native mobile
- **Android**: `references/capacitor-native.md` (plugins, permissions, APK build).
- **iOS**: `references/capacitor-ios.md` (Xcode, CocoaPods, Info.plist, APNs, signing).
  iOS building requires **macOS + Xcode** — if the user is on Windows, do all the code/config and hand
  off the `.ipa` build to a Mac (or a Mac CI runner). Say this plainly; don't pretend to build iOS on Windows.
Build with the **real API domain** in `VITE_API_URL` (Capacitor won't proxy a custom domain).

### Step 6 — Marketing surface
Onboarding + a static landing page (GSAP/Lenis) with a direct app download. Copy passes `stop-slop`;
layout passes `cro`. `references/content-and-marketing.md`.

### Step 7 — Verify, then ship
`vite build` after each phase. Smoke-test real flows on device/simulator. Deploy the backend
(`references/deployment.md`) and produce the APK/IPA + landing zip. Write a `memoire.md`.

## Reference index
- `references/project-layout.md` — folder tree
- `references/docker-stack.md` — compose + Dockerfiles + entrypoint (MySQL/Redis/Adminer/PHP/nginx)
- `references/backend-laravel.md` — Laravel 11 + Sanctum, media, gotchas
- `references/frontend-react.md` — Vite/Tailwind/Framer Motion/Zustand skeleton
- `references/capacitor-native.md` — **Android** + shared native features
- `references/capacitor-ios.md` — **iOS** variant (Xcode, CocoaPods, Info.plist, APNs, build)
- `references/content-and-marketing.md` — anti-AI copy, CRO, animation
- `references/performance.md` — fluidity checklist
- `references/deployment.md` — APK/IPA build + Docker deploy + gotchas
- `scripts/bootstrap.*` — simple scaffolder
- `scripts/create-app.*` — advanced, fully-wired scaffolder
- `templates/ci/build-mobile.yml` — GitHub Actions: build the **Android APK** + **iOS IPA** (macOS
  runner). Copy it into the generated app's `.github/workflows/`. Lets a Windows author still ship iOS.

## Companion skills (install if missing)
- **frontend-design** (Anthropic plugin) — `/plugin` → install `frontend-design`.
- **stop-slop**, **cro**, **copywriting** — usually in `~/.claude/skills/`.
If absent, tell the user and install via `/plugin marketplace add <repo>` or drop the folder into
`~/.claude/skills/`. Don't fabricate repo URLs — if unsure, say so.

---
*Baobab © Prince BILOGO — MIT. Contact : +226 73 80 38 73.*
