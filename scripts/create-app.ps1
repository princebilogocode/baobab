# create-app.ps1 — Baobab advanced scaffolder (goes further than bootstrap.ps1)
# Author: Prince BILOGO  (+226 73 80 38 73)
#
# Writes the Docker stack AND creates the React+Vite app, installs Tailwind + Framer Motion +
# Zustand + axios + router + Capacitor + the requested native plugins, wires a starter API client,
# theme color, and adds the mobile platforms. Optionally brings the backend up and installs Laravel.
#
# Usage:
#   .\create-app.ps1 -Name myapp -PrimaryColor "#E8521A" -Platforms android,ios `
#                     -Features camera,geolocation,push,haptics,share -Up
# Flags:
#   -Name          (required) app name
#   -PrimaryColor  hex, default #4F46E5
#   -BundleId      default com.<app>.app
#   -Platforms     subset of android,ios (default android)
#   -Features      subset of camera,geolocation,push,filesystem,haptics,share,network,device,scanner
#   -Up            bring Docker up and install Laravel + Sanctum + migrate
#   -NoFrontend    skip the frontend scaffold (Docker only)
param(
  [Parameter(Mandatory=$true)][string]$Name,
  [string]$PrimaryColor = "#4F46E5",
  [string]$BundleId = "",
  [string[]]$Platforms = @("android"),
  [string[]]$Features = @("camera","geolocation"),
  [switch]$Up,
  [switch]$NoFrontend
)
$ErrorActionPreference = "Stop"
function Need($cmd) { if (-not (Get-Command $cmd -ErrorAction SilentlyContinue)) { throw "'$cmd' introuvable dans le PATH." } }
$app = ($Name -replace '[^a-zA-Z0-9]', '').ToLower()
if (-not $app) { throw "Name must contain letters/digits" }
if (-not $BundleId) { $BundleId = "com.$app.app" }
$isMac = [System.Runtime.InteropServices.RuntimeInformation]::IsOSPlatform([System.Runtime.InteropServices.OSPlatform]::OSX)

Write-Host "🌳 Baobab — création de '$app'  couleur=$PrimaryColor  bundle=$BundleId  plateformes=$($Platforms -join ',')" -ForegroundColor Cyan

# --- 1) Docker stack via bootstrap.ps1 (same folder) ---
& (Join-Path $PSScriptRoot "bootstrap.ps1") -Name $Name -PrimaryColor $PrimaryColor -BundleId $BundleId | Out-Null
Write-Host "✔ Docker stack écrite (compose + Dockerfile + nginx + adminer)." -ForegroundColor Green

# --- 2) Backend Laravel (optionnel: -Up) ---
if ($Up) {
  Need docker
  Write-Host "▶ docker compose up -d --build" -ForegroundColor Yellow
  docker compose up -d --build
  Write-Host "▶ Installation de Laravel + Sanctum dans le conteneur app…" -ForegroundColor Yellow
  docker compose exec -T app sh -lc "test -f artisan || composer create-project laravel/laravel . '^11.0'; composer require laravel/sanctum"
  docker compose exec -T app sh -lc "php artisan migrate --force || true"
  Write-Host "✔ Backend prêt — API http://localhost:8090 · Adminer http://localhost:8080 (server=db user=$app pass=secret)" -ForegroundColor Green
}

if ($NoFrontend) { Write-Host "Terminé (backend seulement)." -ForegroundColor Green; return }

# --- 3) Frontend React + Vite ---
Need npm
Write-Host "▶ Création de l'app Vite (react-ts)…" -ForegroundColor Yellow
npm create vite@latest app -- --template react-ts
Push-Location app
try {
  npm install
  npm install -D tailwindcss postcss autoprefixer
  npm install framer-motion zustand axios react-router-dom @capacitor/core @capacitor/cli @capacitor/preferences

  # native plugins from -Features
  $map = @{
    camera="@capacitor/camera"; geolocation="@capacitor/geolocation"; push="@capacitor/push-notifications";
    filesystem="@capacitor/filesystem"; haptics="@capacitor/haptics"; share="@capacitor/share";
    network="@capacitor/network"; device="@capacitor/device"; scanner="@capacitor-mlkit/barcode-scanning"
  }
  $pkgs = @()
  foreach ($f in $Features) { if ($map.ContainsKey($f)) { $pkgs += $map[$f] } else { Write-Host "  (feature inconnue ignorée: $f)" -ForegroundColor DarkYellow } }
  if ($pkgs.Count) { Write-Host "▶ Plugins natifs : $($pkgs -join ', ')" -ForegroundColor Yellow; npm install @pkgs }

  # Tailwind
  npx tailwindcss init -p
  $tw = @'
/** @type {import('tailwindcss').Config} */
export default {
  content: ["./index.html", "./src/**/*.{ts,tsx}"],
  theme: { extend: { colors: { primary: "__PRIMARY__" } } },
  plugins: [],
}
'@
  ($tw -replace '__PRIMARY__', $PrimaryColor) | Set-Content -Path "tailwind.config.js" -Encoding utf8

  $css = @'
@tailwind base;
@tailwind components;
@tailwind utilities;

:root { color-scheme: light; }
body { margin: 0; font-family: Inter, system-ui, sans-serif; -webkit-tap-highlight-color: transparent; }
.inp { width: 100%; border: 1px solid #e5e7eb; border-radius: .75rem; padding: .625rem .75rem; outline: none; }
.inp:focus { border-color: __PRIMARY__; }
'@
  ($css -replace '__PRIMARY__', $PrimaryColor) | Set-Content -Path "src/index.css" -Encoding utf8

  # .env (real API domain to fill before an APK/IPA build)
  $envf = @'
VITE_API_URL=http://localhost:8090/api/v1
# For a device build, set this to your real HTTPS API domain, e.g.:
# VITE_API_URL=https://api.__APP__.example/api/v1
'@
  ($envf -replace '__APP__', $app) | Set-Content -Path ".env" -Encoding utf8

  # Starter typed API client (literal here-string with template literals kept intact)
  New-Item -ItemType Directory -Force -Path "src/lib" | Out-Null
  $dbts = @'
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
'@
  Set-Content -Path "src/lib/db.ts" -Value $dbts -Encoding utf8

  # Capacitor
  Write-Host "▶ Initialisation de Capacitor…" -ForegroundColor Yellow
  npx cap init "$Name" "$BundleId" --web-dir=dist
  npm run build
  if ($Platforms -contains "android") { npx cap add android; Write-Host "✔ Android ajouté." -ForegroundColor Green }
  if ($Platforms -contains "ios") {
    if ($isMac) {
      npx cap add ios; Write-Host "✔ iOS ajouté." -ForegroundColor Green
    } else {
      Write-Host "⚠ iOS demandé mais on n'est pas sur macOS. Le code est prêt ; build l'IPA sur un Mac ou en CI macOS (voir references/capacitor-ios.md)." -ForegroundColor DarkYellow
    }
  }
  npx cap sync
}
finally { Pop-Location }

Write-Host "`n🌳 Baobab a terminé." -ForegroundColor Cyan
Write-Host "  Frontend: cd app; npm run dev     API: http://localhost:8090     Adminer: http://localhost:8080" -ForegroundColor Green
Write-Host "  Avant un build device: mets VITE_API_URL sur ton domaine HTTPS réel, puis npm run build; npx cap sync." -ForegroundColor Green
