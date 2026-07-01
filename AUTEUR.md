# 🌳 Baobab

**Skill Claude Code — Usine à applications full-stack mobiles (100% réelles, sans mock).**

- **Auteur** : Prince BILOGO
- **Contact** : +226 73 80 38 73
- **Version** : 1.1.0
- **Licence** : MIT

## Ce que fait Baobab
Génère une application complète et réelle :
- **Backend** Laravel 11 + Sanctum + **MySQL + Redis + Adminer** en **Docker**.
- **Frontend** React + TypeScript + Vite + Tailwind + Framer Motion + Zustand.
- **Mobile natif** via Capacitor pour **Android ET iOS** : caméra, GPS, push, fichiers, haptique…
- **Contenu anti-IA**, **marketing** (CRO/copywriting), **animations** soignées, **fluidité**.

## Deux niveaux d'automatisation
- `scripts/bootstrap.ps1` / `.sh` — écrit la stack Docker et l'arborescence (démarrage simple).
- `scripts/create-app.ps1` / `.sh` — **va plus loin** : crée l'app Vite, installe toutes les
  dépendances, Tailwind + le thème couleur, un client API, Capacitor + les plugins natifs, et
  ajoute Android/iOS. Option `-Up` pour lever le backend et installer Laravel.

## Installation en tant que skill actif
Copier ce dossier `baobab/` dans `~/.claude/skills/` (Windows : `C:\Users\<user>\.claude\skills\`).
Claude Code le détecte automatiquement. Déclencheurs : « crée une app », « nouvelle app mobile »,
« app iOS et Android », « React + Laravel + Docker »…

---
*© Prince BILOGO — MIT.*
