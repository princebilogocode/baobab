#!/usr/bin/env bash
# create-app.sh — Baobab advanced scaffolder (goes further than bootstrap.sh)
# Author: Prince BILOGO  (+226 73 80 38 73)
#
# Writes the Docker stack AND creates the React+Vite app, installs Tailwind + Framer Motion +
# Zustand + axios + router + Capacitor + requested native plugins, wires a starter API client,
# theme color, and adds mobile platforms. Optionally brings the backend up and installs Laravel.
#
# Usage:
#   bash create-app.sh --name myapp --color "#E8521A" --platforms android,ios \
#        --features camera,geolocation,push,haptics,share --up
set -euo pipefail

NAME="" ; COLOR="#4F46E5" ; BUNDLE="" ; PLATFORMS="android" ; FEATURES="camera,geolocation" ; UP=0 ; NOFRONT=0
while [ $# -gt 0 ]; do case "$1" in
  --name) NAME="$2"; shift 2;;
  --color) COLOR="$2"; shift 2;;
  --bundle) BUNDLE="$2"; shift 2;;
  --platforms) PLATFORMS="$2"; shift 2;;
  --features) FEATURES="$2"; shift 2;;
  --up) UP=1; shift;;
  --no-frontend) NOFRONT=1; shift;;
  *) echo "unknown arg: $1"; exit 1;;
esac; done
[ -n "$NAME" ] || { echo "usage: create-app.sh --name <app> [--color #hex] [--platforms android,ios] [--features camera,geolocation,push] [--up]"; exit 1; }

APP="$(echo "$NAME" | tr -cd '[:alnum:]' | tr '[:upper:]' '[:lower:]')"
[ -n "$APP" ] || { echo "name must contain letters/digits"; exit 1; }
[ -n "$BUNDLE" ] || BUNDLE="com.${APP}.app"
DIR="$(cd "$(dirname "$0")" && pwd)"
IS_MAC=0; [ "$(uname)" = "Darwin" ] && IS_MAC=1

echo "🌳 Baobab — création de '$APP'  couleur=$COLOR  bundle=$BUNDLE  plateformes=$PLATFORMS"

# 1) Docker stack via bootstrap.sh
bash "$DIR/bootstrap.sh" "$NAME" "$COLOR" "$BUNDLE" >/dev/null
echo "✔ Docker stack écrite (compose + Dockerfile + nginx + adminer)."

# 2) Backend Laravel (optional --up)
if [ "$UP" = "1" ]; then
  command -v docker >/dev/null || { echo "docker introuvable"; exit 1; }
  docker compose up -d --build
  docker compose exec -T app sh -lc "test -f artisan || composer create-project laravel/laravel . '^11.0'; composer require laravel/sanctum"
  docker compose exec -T app sh -lc "php artisan migrate --force || true"
  echo "✔ Backend prêt — API http://localhost:8090 · Adminer http://localhost:8080 (server=db user=$APP pass=secret)"
fi

[ "$NOFRONT" = "1" ] && { echo "Terminé (backend seulement)."; exit 0; }

# 3) Frontend React + Vite
command -v npm >/dev/null || { echo "npm introuvable"; exit 1; }
npm create vite@latest app -- --template react-ts
cd app
npm install
npm install -D tailwindcss postcss autoprefixer
npm install framer-motion zustand axios react-router-dom @capacitor/core @capacitor/cli @capacitor/preferences

# native plugins from --features
declare -A MAP=( [camera]="@capacitor/camera" [geolocation]="@capacitor/geolocation" [push]="@capacitor/push-notifications"
  [filesystem]="@capacitor/filesystem" [haptics]="@capacitor/haptics" [share]="@capacitor/share"
  [network]="@capacitor/network" [device]="@capacitor/device" [scanner]="@capacitor-mlkit/barcode-scanning" )
PKGS=""
IFS=',' read -ra FS <<< "$FEATURES"
for f in "${FS[@]}"; do if [ -n "${MAP[$f]:-}" ]; then PKGS="$PKGS ${MAP[$f]}"; else echo "  (feature inconnue ignorée: $f)"; fi; done
[ -n "$PKGS" ] && { echo "▶ Plugins natifs :$PKGS"; npm install $PKGS; }

# Tailwind
npx tailwindcss init -p
cat > tailwind.config.js <<TW
/** @type {import('tailwindcss').Config} */
export default {
  content: ["./index.html", "./src/**/*.{ts,tsx}"],
  theme: { extend: { colors: { primary: "$COLOR" } } },
  plugins: [],
}
TW

cat > src/index.css <<CSS
@tailwind base;
@tailwind components;
@tailwind utilities;

:root { color-scheme: light; }
body { margin: 0; font-family: Inter, system-ui, sans-serif; -webkit-tap-highlight-color: transparent; }
.inp { width: 100%; border: 1px solid #e5e7eb; border-radius: .75rem; padding: .625rem .75rem; outline: none; }
.inp:focus { border-color: $COLOR; }
CSS

cat > .env <<ENV
VITE_API_URL=http://localhost:8090/api/v1
# For a device build, set this to your real HTTPS API domain, e.g.:
# VITE_API_URL=https://api.$APP.example/api/v1
ENV

mkdir -p src/lib
cat > src/lib/db.ts <<'TS'
import axios from "axios"
import { Preferences } from "@capacitor/preferences"

const http = axios.create({ baseURL: import.meta.env.VITE_API_URL })
http.interceptors.request.use(async (c) => {
  const { value } = await Preferences.get({ key: "token" })
  if (value) c.headers.Authorization = `Bearer ${value}`
  return c
})
http.interceptors.response.use(
  (r) => r,
  (e) => Promise.reject(new Error(e.response?.data?.message ?? "Connexion impossible"))
)

export const api = {
  async ping() { return (await http.get("/ping")).data },
  async config() { return (await http.get("/config")).data },
  async login(email: string, password: string) {
    const { data } = await http.post("/auth/login", { email, password })
    await Preferences.set({ key: "token", value: data.token })
    return data.user
  },
  async me() { return (await http.get("/me")).data },
}
TS

# Capacitor
npx cap init "$NAME" "$BUNDLE" --web-dir=dist
npm run build
case ",$PLATFORMS," in *,android,*) npx cap add android; echo "✔ Android ajouté.";; esac
case ",$PLATFORMS," in *,ios,*)
  if [ "$IS_MAC" = "1" ]; then npx cap add ios; echo "✔ iOS ajouté.";
  else echo "⚠ iOS demandé mais pas sur macOS. Code prêt ; build l'IPA sur un Mac / CI macOS (references/capacitor-ios.md).";
  fi;;
esac
npx cap sync

echo ""
echo "🌳 Baobab a terminé."
echo "  Frontend: cd app && npm run dev     API: http://localhost:8090     Adminer: http://localhost:8080"
echo "  Avant un build device: mets VITE_API_URL sur ton domaine HTTPS réel, puis npm run build && npx cap sync."
