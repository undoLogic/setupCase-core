# Desktop app (Python)

SetupCase by undoLogic.

> **NOT TESTED / UNDER DEVELOPMENT.** Early experiment, not ready for project use.
> The template moved here from `template_localApp/` on 2026-12-14. The setup script was updated for the new location but has not been run since.

Creates a local app that can be compiled into an application for Windows, Mac or Linux.

## Folder structure

```
init-desktopApp/
  README.md                 this file
  setup-new-desktopApp.sh   copies template/ into <project root>/desktopApp_NEW and runs poetry install
  template/                 boilerplate (runtime/python, managed with Poetry)
```

## Usage

1. From any folder, create the app from the template (needs Poetry):

```bash
./init-desktopApp/setup-new-desktopApp.sh
```

The script stops if `desktopApp_NEW/` already exists, so it never overwrites work.

2. Start the app:

```bash
cd desktopApp_NEW/runtime/python
poetry run python -m app.main
```

Run it as a module (`-m app.main`), not as `python app/main.py`: the file imports `app.version`, which only resolves when started from `runtime/python` as a module.

## Still to do

- [ ] Run the setup script end to end with Poetry.
- [ ] Choose and document how the app is compiled for Windows, Mac and Linux.
