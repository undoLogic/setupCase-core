# init-android.sh: link docs and AGENTS.md into the app folder

## Description

Have `init-mobile/android/level3/init-android.sh` create the `docs` and `AGENTS.md` links in the new app folder, so nobody has to do it by hand.

## Notes

- Requested 2026-12-15, after using the links in updateCaseBeta (`sourceFilesAndroidDigiDisplay/`).
- The manual commands are in `init-mobile/android/level3/README.md`, section 2, step 5. Once the script does it, change that step to say so.
- Keep the links relative (`../docs`, `../AGENTS.md`), and skip one if its target does not exist in the project root.
