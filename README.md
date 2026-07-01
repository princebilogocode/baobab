<div align="center">

# 🌳 Baobab

### L'usine à applications full-stack mobiles pour Claude Code

**Une commande. Une app réelle.** React + Capacitor (Android **&** iOS) · Laravel · MySQL · Redis · Adminer — le tout en Docker. Zéro mock, du 100 % réel.

[![Skill Claude Code](https://img.shields.io/badge/Claude_Code-Skill-8A63FF)](https://github.com/princebilogocode/baobab)
[![Licence MIT](https://img.shields.io/badge/Licence-MIT-16a34a)](LICENSE)
[![Par ICONEDOR](https://img.shields.io/badge/Par-ICONEDOR_SARL-E8521A)](https://iconedor.com)

**[⬇️ Installer le skill](#-installation) · [🚀 Démarrage](#-démarrage-rapide) · [🌍 iconedor.com](https://iconedor.com)**

</div>

---

## Pourquoi Baobab

La plupart des générateurs s'arrêtent à une démo avec des données bidon. **Baobab construit du réel** : chaque écran lit et écrit une vraie base MySQL, les fonctions natives du téléphone marchent vraiment, et l'app est pensée pour être vendue, pas seulement livrée.

- 🗄️ **Backend en Docker** — Laravel 11 + Sanctum + **MySQL + Redis + Adminer**, prêt en une commande.
- 📱 **Mobile natif Android & iOS** — caméra, GPS, push, fichiers, haptique via Capacitor (+ fallback web).
- 🚫 **Zéro mock** — aucune fausse donnée, aucun `setTimeout` qui imite le réseau. Tout est branché.
- ✍️ **Contenu anti‑IA** — textes humains (skill `stop-slop`), marketing qui convertit (`cro`, `copywriting`).
- 🎬 **Animations soignées** — Framer Motion dans l'app, GSAP sur la vitrine.
- ⚡ **Hyper‑fluide** — lazy‑load, pas de `backdrop-blur` coûteux, 60 fps.
- 🤖 **CI GitHub Actions** — build **APK + IPA** automatique (runner macOS) : shippe iOS même sans Mac.

## 📦 Installation

Baobab est un **skill Claude Code**. Copie le dossier dans tes skills :

```bash
git clone https://github.com/princebilogocode/baobab.git
# Windows :
#   copie le contenu vers  C:\Users\<toi>\.claude\skills\baobab\
# macOS / Linux :
cp -r baobab ~/.claude/skills/baobab
```

Claude Code détecte le skill automatiquement. Déclenche‑le d'un simple :

> « **Crée‑moi une app mobile de …** » · « build me a full‑stack app » · « app iOS et Android avec caméra »

## 🚀 Démarrage rapide

```powershell
# Scaffolder avancé : app Vite + Tailwind + Capacitor + plugins + Android/iOS + backend
.\scripts\create-app.ps1 -Name monapp -PrimaryColor "#E8521A" `
   -Platforms android,ios -Features camera,geolocation,push -Up
```
```bash
# Équivalent macOS / Linux
bash scripts/create-app.sh --name monapp --color "#E8521A" \
   --platforms android,ios --features camera,geolocation,push --up
```

Puis : API sur `http://localhost:8090`, **Adminer** sur `http://localhost:8080`, front `cd app && npm run dev`.

## 🗂️ Contenu

| | |
|---|---|
| `SKILL.md` | Orchestrateur : principes + workflow en 7 étapes |
| `references/` | Docker, Laravel, React, Capacitor **Android** + **iOS**, marketing, perf, déploiement |
| `scripts/` | `bootstrap` (simple) et `create-app` (avancé) — PowerShell **et** Bash |
| `templates/ci/build-mobile.yml` | GitHub Actions : APK + IPA |

## 🌍 Fait par ICONEDOR

<div align="center">

### **ICONEDOR SARL** — *« L'aube digitale de votre entreprise »*
Studio digital à **Ouagadougou, Burkina Faso** 🇧🇫 — transformation numérique, web & applications mobiles.

**👉 [Découvrez notre travail sur iconedor.com](https://iconedor.com)**

</div>

Baobab est né d'applications réelles livrées par ICONEDOR. Besoin d'une app, d'un site ou d'un accompagnement digital pour votre entreprise ? **[Parlons‑en → iconedor.com](https://iconedor.com)**

## 👤 Auteur

**Prince BILOGO** — ICONEDOR SARL
📞 +226 73 80 38 73 · 🌐 [iconedor.com](https://iconedor.com)

## 📄 Licence

[MIT](LICENSE) © Prince BILOGO — ICONEDOR SARL. Utilisez‑le, forkez‑le, construisez de belles choses.

<div align="center">

⭐ **Si Baobab t'aide, laisse une étoile** — et fais un tour sur **[iconedor.com](https://iconedor.com)**.

</div>
