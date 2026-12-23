# Project Guidelines — Watch Dogs 2 Extended Spanish + DedSec Trainer Pro

## Release Policy (Mandatory on Every Update/Fix)
Every time the trainer, installer, or launcher is updated or fixed:
1. Sync changes between live game (`D:\[Juegos]\WATCH_DOGS2\bin\ScriptHook\data\scripts\trainer\`) and this repository (`trainer/`).
2. Bump semantic version (`MAJOR.MINOR.PATCH`) in:
   - `trainer/manifest.json`
   - `trainer/menu/menu.lua`
   - `Install_DedSec_Trainer.bat`
   - `README.md`
   - `CHANGELOG.md`
3. Verify zero forbidden binaries (`.dll`, `.exe`, `.dat`, `.fat`, `.loc`, `.zip`, `.rar`, `.7z`) are staged.
4. Commit using Conventional Commits (`feat:`, `fix:`, `docs:`, `refactor:`).
5. Tag with `git tag -a vX.Y.Z -m "Release vX.Y.Z"` and push `git push origin main --follow-tags` so `.github/workflows/release.yml` automatically builds the `.zip` and publishes a new GitHub Release.
