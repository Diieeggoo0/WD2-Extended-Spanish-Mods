# Changelog

Todos los cambios relevantes de este proyecto se documentan en este archivo.

## [4.2.0] - 2026-12-23

### Añadido
- **Instalador paso a paso (`Install_DedSec_Trainer.bat`)** con soporte completo para **WATCH_DOGS 2 Extended (WD2E) + Traducción al Español (SlimeSpanish VFS) + Mods (`patch3`)**.
- **Launcher Selector seguro (`launcher/Watch_Dogs_2_Launcher.bat`)** con intercambio atómico mediante `.active_mod` y comprobación de proceso `WatchDogs2.exe`.
- **42 Packs de Ropa completos en 1 clic (`Packs.lua`)** usando presets oficiales `_W2CH_MOD_AVATARPRESETS_DONOTUSE.*`.
- **Teletransporte a la mira (`GetReticleHitLocation`)** y 50+ ubicaciones (30+ interiores con carga LMA + 20 puntos de San Francisco).
- **Documentación completa para GitHub:** `docs/INSTALL_GUIDE.md`, `docs/USAGE_GUIDE.md`, `LEGAL_AND_POLICY.md`, `SECURITY.md` y `CONTRIBUTING.md`.

### Corregido
- Solucionado el crasheo de **Quitar Policía al Instante** limitando la llamada a `Fractions["Police"]`.
- Corregido el alternador de HUD en `Character.lua` usando `SendShowOrHideAllUIEvent`.
- Añadido `<< Volver` en todos los submenús para navegación fluida en **teclados 60 %**.
- Eliminado el menú duplicado de `teleporter` y desactivado `enableAutoRefresh` por defecto en `config.json`.
