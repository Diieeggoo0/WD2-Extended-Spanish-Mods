# Project Memory & Guidelines — Watch Dogs 2 Extended (Español) + DedSec Trainer Pro

## 1. Project Overview & Paths
- **Project:** **WATCH_DOGS 2 Extended (Español) + Mods & DedSec Trainer Pro** (PC, Nomad ScriptHook r185, offline Single-Player with `-eac_launcher`).
- **GitHub Repository:** `https://github.com/Diieeggoo0/WD2-Extended-Spanish-Mods`
- **Local Repo Path:** `C:\Users\PC-D13g0\.gemini\antigravity\scratch\wd2-dedsec-trainer-pro`
- **Live Game Trainer Path:** `D:\[Juegos]\WATCH_DOGS2\bin\ScriptHook\data\scripts\trainer`
- **Desktop Launcher:** `C:\Users\PC-D13g0\Desktop\Watch_Dogs_2_Launcher.bat`
- **Game Root:** `D:\[Juegos]\WATCH_DOGS2`
- **Current Version:** `v7.7.0` (Syntex Labs Official Branding + RedEngine Rounded UI + Bold Font + Tactical Target Marking & Non-Lethal Surrender + Launcher Pro v7.2 with SFPDFR integration; companion standalone mod: `Watch-Dogs-2-Police-Mod-SFPDFR` `v1.1.0`)

## 2. Architecture
- **`trainer/ui/` (`v7.0.0`):** `Theme.lua`, `Menu.lua`, `Font.lua` — 2-column Red Engine × DedSec Pro UI, 4 persistent themes (`UITheme` / `UIClassicMode` / `UIScale` / `ShowTelemetryHUD` in `Storage.lua`), root multi-category global `Tab` search + per-submenu `Tab` filter, optional live Telemetry Mini HUD (`HH:MM`, `km/h`, coords, active pills when menu closed), sidebar active dots across all live categories, 1080p/1440p/4K scaling, single-table (`local M = {}`) to stay under Lua 5.1 upvalue limits.
- **`trainer/manifest.json`:** Keybinds (`F4`, `Up/Down/Left/Right`, `Return`, `Back`, `Delete`, `Tab`).
- **`trainer/player/`:**
  - `Storage.lua`: disk persistence (`ScriptHook/data/dedsec_settings.lua`) for `UITheme`, `UIClassicMode`, `UIScale`, `ShowTelemetryHUD`, `AutoRestoreLastSession`, `LastSessionStates` (all active toggles auto-saved), `AutoLoadProfile` (0-3), 3 Profiles, editable `PinnedFavorites`, 5 Outfit slots, 3 QuickSave slots, `FavoriteVehicles`, `CustomTeleports` (12), `RecentTeleports` (8), `PreviewMode3D`, `WarpIntoSpawnedVehicles`.
  - `StateWatcher.lua`: 0.25s throttled watchdog, persistent God, Ammo, NeverWanted (`ClearAllSearch`), VehicleGod, AutoRepair, `LastVehicleId` tracking (`DedSecTeleportToLastVehicle`), automatic `SaveSessionIfChanged` + startup/`reloadall` `RestoreLastSession` & `AutoLoadProfile`, Entity GC (max 25).
  - `QuickSave.lua`: 3-slot position QuickSave/QuickLoad (`qs <1-3>`, `ql <1-3>`).
  - `OutfitManager.lua`: 5-slot named Outfit Saver + Model Tools + Wardrobe unlock.
- **`trainer/menu/` (11 Categories):**
  - `[0] Favorites.lua` (Editable Favorites + 3 persistent Profiles)
  - `[1] QuickActions.lua` (Presets + real WD2E `Globals.FREEROAM.Trainer_InfiniteBattery`, `Trainer_NoRecoil`, `Trainer_DroneCooldown`, `Trainer_InfiniteAmmo`, `ClearAllSearch`, `Tregua Total`)
  - `[2] DedSecPowers.lua` (`WD2 Extended En Vivo` live toggles, 32 City Broadcasts, Sandbox Challenges, Reality Bender, AI Overlord)
  - `[3] Unlocks.lua` (`XP, Reputacion, Recluta y Divisas`: live WD2E `AddReputationPoints`/`DisplayReputationBar`, `Followers` + DedSec Event rewards, `+10/50/100 RP`, `Bonus.XP_5000`/`Vigilante XP`, Cash; `41 WD2E Skill Perks` force Mode 2 + Cheat Perks; `41 Key Data`, 84 vehicles + Yachts + Rare Cars, all WD2/WD1/DLC weapons, 13 clothing collections, `DESBLOQUEAR TODO EL JUEGO (100%)`)
  - `[4] Game.lua` (Mission Assistant, `Modo Carrera Facil` without traffic, checkpoints, save)
  - `[5] Teleport.lua` (130+ teleports: reticle TP, 80+ dynamic `MapIcon.AreaOfInterest.*`, dealerships, 3 persistent slots, 30+ LMA interiors)
  - `[6] Vehicle.lua` (Showroom 3D preview on reticle, Reticle Cloner, Autonomous street car, crash-free `DedSec Customs` + 75+ paints)
  - `[7] Armory.lua` (Weapons & reloads)
  - `[8] Packs.lua` (61 verified outfits/characters in 7 categories + search + Outfit Saver)
  - `[9] WorldQuick.lua` (Time/Timelapse, SlowMo, Weather/Sandstorm, After-Rain, Traffic/Peds, Motion Blur)
  - `[10] Character.lua` (Photo Mode Pro, 13 Cinematic Cameras + DoF, FreeCam, HUD/Minimap, Drone/Jumper RC)
  - `[11] CombatAI.lua` (Dedicated Combat, AI Overlord, Escort, TagAll, Allied/Truce/Gang War faction controls)
  - `[12] EntityBrowser.lua` & `entity/EntityManager.lua` (Quick Spawn presets, smart Hash/Name spawn, filtered target picker, Freeze/Unfreeze, Entity GC)
- **`trainer/commands/`:** `dedsec_pro.lua` (`tp <lugar>`, `camreset`, `photomode`, `cloneveh`, `cleanmission`, `save`, etc.) and `dev_dumper.lua` (`dumpfuncs`, `dumpall`, `inspect`, `scanmarker`, `scanmissions`).
- **`launcher/Watch_Dogs_2_Launcher.bat` (v7.0):** Normal/Online mode, WD2E Spanish mode, dynamic `patch3` mod picker, Solo ScriptHook mode, 1-Click Backup & Restore Manager (`2688` + `dedsec_settings.lua` + `WD2E_Config.txt` with pre-restore safety snapshot), GitHub Auto-Updater with pre-update backup, Visual `WD2E_Config.txt` Editor, and Health "Doctor" (with `ScriptHook\config.json` `enableAutoRefresh` + Ubisoft Connect Overlay auto-fixers).
- **`docs/`:** `INSTALL_GUIDE.md`, `USAGE_GUIDE.md`, `COMPATIBLE_MODS.md`, `images/launcher_pro.png`.
- **`scripts/validate_release.ps1`:** Automated pre-release integrity validator.

## 3. Verified Disrupt Engine Rules & Known Limitations
- Always wrap native engine calls in `pcall(...)` and validate `GetLocalPlayerEntityId() ~= GetInvalidEntityId()`.
- **Police & Factions:** Only `Fractions["Police"]` (`0`) uses `ClearHeatLevel`; gangs/security use `SquadForceVanishAll()` + `FelonyForceVanishAll()` + `SetSquadRelationship`. Valid `RelationShips` keys: `None=0`, `NotThreat=1`, `PotentialThreat=2`, `Threat=4`, `Friend=8`.
- **Never call `SetVehiclePartPosition/Rotation`:** crashes C++ (WD2 has no GTA V swappable bumper/spoiler meshes).
- **Custom Map Pin (`M`):** lives in C++ UI memory with no Lua API; use dynamic `MapIcon.AreaOfInterest.*` (80+ landmarks) instead.
- **Missions / Races:** `SucceedMission_v2` requires an internal `CDominoBoxInstance` + `MissionList` DbObj (not exposed to ScriptHook), and `CompletedOne*Race()` only increments achievement counters. Never add fake/decorative buttons; use real helpers (`Modo Carrera Facil`, `DedSecClearMissionEnemies`, `ForceCompleteInteraction`).
- **No artificial locks:** No password/Admin Mode lockouts in single-player.

## 4. Release Policy (Mandatory on Every Update/Fix)
1. Sync changes between live game (`D:\[Juegos]\WATCH_DOGS2\bin\ScriptHook\data\scripts\trainer\`), Desktop Launcher (`Watch_Dogs_2_Launcher.bat`), and this repository.
2. Bump semantic version (`MAJOR.MINOR.PATCH`) in:
   - `trainer/manifest.json`
   - `trainer/main.lua`
   - `trainer/player/StateWatcher.lua`
   - `Install_DedSec_Trainer.bat`
   - `README.md`
   - `CHANGELOG.md`
3. Verify zero forbidden binaries (`.dll`, `.exe`, `.dat`, `.fat`, `.loc`, `.zip`, `.rar`, `.7z`) are staged.
4. Commit using Conventional Commits (`feat:`, `fix:`, `docs:`, `refactor:`).
5. Tag with `git tag -a vX.Y.Z -m "DedSec Trainer Pro vX.Y.Z"` and push `git push origin main --follow-tags` so `.github/workflows/release.yml` automatically builds the `.zip` and publishes a new GitHub Release.

## 5. Companion Mod (SFPDFR), Branding & Discord Auto-Sync
- **Official Brand:** **Syntex Labs** (`Diieeggoo0`), palette Carbon Obsidian `#0B0E10` + Emerald `#00D98E`, avatar `https://avatars.githubusercontent.com/Diieeggoo0`.
- **Companion Standalone Police Mod (`SFPDFR`):**
  - Local Repo: `C:\Users\PC-D13g0\.gemini\antigravity\scratch\Watch-Dogs-2-Police-Mod-SFPDFR`
  - GitHub Repo: `https://github.com/Diieeggoo0/Watch-Dogs-2-Police-Mod-SFPDFR` (`v1.1.0`)
  - Live Game Path: `D:\[Juegos]\WATCH_DOGS2\bin\ScriptHook\data\scripts\sfpd-first-response`
  - Validator: `scripts\validate_sfpdfr.ps1` (must pass with `0 errors`).
  - Features: 4 interactive stations (`[E]`), 5 ranks (`sfpd_career.lua`), real Dispatch queue (`[Y]` accept / `[N]` decline), legal/illegal NPC interactions (`idcheck`, `mark`, `surrender` non-lethal, `cuff`, `engage` lethal, `ticket`, `release`, `evac`), 7 backup units, rounded Syntex Labs UI (`[F5]`).
- **Launcher Pro (`v7.2`):** Synced to `C:\Users\PC-D13g0\Desktop\Watch_Dogs_2_Launcher.bat`; detects SFPDFR status, backs up/restores `sfpd_career.lua`, checks SFPDFR in Doctor, and updates DedSec Trainer Pro / SFPDFR / both from GitHub in option `[6]`.
- **GitHub ↔ Discord Auto-Sync (Zero Secrets in Repo):**
  - `#WD2-EXTENDED-ESP` (`1588180602308395192`) ← `WD2-Extended-Spanish-Mods` via GitHub Secret `DISCORD_WEBHOOK_WD2E` (`.github/workflows/release.yml`, `.github/workflows/discord-sync.yml`, `scripts/notify_discord.ps1`).
  - `#MOD-POLICIA-WD2` (`1588180804377509928`) ← `Watch-Dogs-2-Police-Mod-SFPDFR` via GitHub Secret `DISCORD_WEBHOOK_SFPDFR` (`.github/workflows/release.yml`, `.github/workflows/discord-sync.yml`, `scripts/notify_discord.ps1`).
  - Never commit or print real Discord Webhook URLs/tokens; only reference the GitHub Secret names.
