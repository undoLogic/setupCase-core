# Mobile level 2: Store app (Vue + Capacitor)

SetupCase by undoLogic.

> **NOT TESTED / UNDER DEVELOPMENT.** Early experiment, not ready for project use.
> Moved here from `mobile-template/` on 2026-12-14. The scripts were updated for the new location but have not been run since. Expect to fix things the first time you use it.

## Where this fits

Level 2 of the three app levels (see `../android/level3/README.md`): one shared web-based project packaged for **iOS and Android** with Capacitor. Use it only when a CUSTOMER needs the app in the App Store / Play Store; otherwise use level 1 (web + PWA).

## Purpose

Minimal, opinionated mobile shell:

- Vue 3
- Vue Router
- Pinia
- Bootstrap
- Capacitor
- No frameworks, no SSR, no magic

The `src/` folder holds the CodeBlocks index, view and edit pages in Vue.

## Still to do

- [ ] Run the full usage flow below end to end and fix what breaks.
- [ ] Add the Android and iOS Capacitor platforms (`capacitor.config.ts` is not in the template yet).
- [ ] Align `@capacitor/core` (^8) and `@capacitor/cli` (^7) versions in `package.json`.
- [ ] Decide where the real app lives in a project (currently `mobile-app/` at the project root; level 3 uses `sourceFilesAndroid/`).

## Usage

1. From the project root, create a new Vite Vue TS project:

```bash
npm create vite@latest mobile-app -- --template vue-ts
```

2. Hello world starts automatically, confirming it runs: `http://localhost:5173/`
3. Exit the hello world (Q then Enter).
4. Copy the template into `mobile-app/` (works from any folder):

```bash
./init-mobile/level2/0-copy-to-app.sh
```

5. Start the test project:

```bash
cd mobile-app
npm run dev
```

6. Open the link it prints in your browser.

## Scripts

| Script | What it does |
|---|---|
| `0-copy-to-app.sh` | Copies this template into `<project root>/mobile-app/` and runs `npm install`. |
| `8-Import-changes-from-mobile-app.sh` | Copies `src/` and root config files from `mobile-app/` back into this template. |
| `9-kill-non-stopping-processes.sh` | Kills stuck `npm run dev` / `vite` processes. |

## Requirements

Node 20+.

On Ubuntu the packaged Node is usually old, so upgrade first:

```bash
node -v
# should say: command not found
```

If an older version is installed, remove it first:

```bash
sudo apt remove -y nodejs
sudo apt autoremove -y
```

Install Node 20:

```bash
curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
sudo apt install -y nodejs
```

Reinstall dependencies:

```bash
cd mobile-app
rm -rf node_modules package-lock.json
npm install
```
