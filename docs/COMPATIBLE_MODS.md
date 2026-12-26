# Guía de Mods Compatibles — Watch Dogs 2 Extended (Español) + DedSec Trainer Pro

Esta guía reúne los mejores mods verificados que funcionan junto a **DedSec Trainer Pro** y **Watch Dogs 2 Launcher Pro** en modo **Solitario (`-eac_launcher`)**.

> **Nota legal:** Este repositorio no redistribuye archivos de terceros. Descarga siempre cada mod desde su enlace oficial en Nexus Mods o Nomad Group.

---

## 1. Mods Imprescindibles (Base Recomendada)

| Mod | Qué aporta | Enlace oficial | Cómo instalarlo con Launcher Pro |
|---|---|---|---|
| **Nomad ScriptHook r185** | Motor Lua + consola `F1` + menú `F4` | Nomad Group (Watch Dogs 2 ScriptHook) | Extraer `dinput8.dll` y `ScriptHook\` en `WATCH_DOGS2\bin\` |
| **WATCH_DOGS 2 Extended (WD2E)** | Primera persona, Modo Focus (WD1), Reputación, emboscadas, ctOS Chaos, tiendas extra, cheats nativos `Globals.FREEROAM` | [Nexus Mods — WD2 Extended](https://www.nexusmods.com/watchdogs2/mods/) | Copiar `patch3.dat` + `patch3.fat` en `data_win64\mods\wd2_extended\` y elegir opción `[2]` en el Launcher |
| **SlimeSpanish (Traducción ES para WD2E)** | Traduce al español los textos de WD2 Extended sin romper el juego base | [Nexus Mods #258 — SlimeSpanish](https://www.nexusmods.com/watchdogs2/mods/258) | Colocar `main_spanish.loc` en `bin\ScriptHook\data\vfs\languages\` (el instalador lo importa automáticamente) |

---

## 2. Cómo usar múltiples mods `patch3` sin conflictos

Watch Dogs 2 solo carga **un par `patch3.dat` / `patch3.fat`** a la vez en `data_win64\`.
Para cambiar entre distintos mods (por ejemplo, *WD2 Extended*, un *mod gráfico/clima*, o un *mod de físicas/coches*) sin sobrescribir nada:

1. Abre **`Watch_Dogs_2_Launcher.bat`** y pulsa **`[9] Abrir carpeta de Mods`**.
2. Crea una subcarpeta con el nombre de cada mod dentro de `WATCH_DOGS2\data_win64\mods\`, por ejemplo:
   - `data_win64\mods\wd2_extended\` (`patch3.dat` + `patch3.fat`)
   - `data_win64\mods\grafico_sanfran\` (`patch3.dat` + `patch3.fat`)
   - `data_win64\mods\vehiculos_custom\` (`patch3.dat` + `patch3.fat`)
3. En el Launcher, pulsa **`[3] Elegir Cualquier Mod patch3`** y selecciona el que quieras jugar. El Launcher guarda automáticamente tu `patch3` anterior y activa el elegido junto con **DedSec Trainer Pro (`F4`)**.
4. Para jugar Online sin riesgo, pulsa **`[1] Modo NORMAL`**: desactiva `dinput8.dll` y restaura el estado vanilla limpio.

---

## 3. Mods Gráficos y de Inmersión (Compatibles con WD2E + Trainer)

- **ReShade (Presets cinematográficos / E3):** funciona en paralelo a ScriptHook si se instala como `dxgi.dll` (NO como `dinput8.dll`, para no pisar a ScriptHook).
- **Mods de Overhaul gráfico (`patch3`):** colócalos en su propia subcarpeta dentro de `data_win64\mods\` para alternarlos desde el Launcher, o combínalos con WD2E únicamente si el autor ofrece versión *merged*.

---

## 4. Solución rápida de conflictos

Si el juego se cierra al iniciar o no aparece `F4`:
1. Abre **`Watch_Dogs_2_Launcher.bat`** y ejecuta **`[8] Diagnóstico "Doctor"`**.
2. Verifica que el **Overlay de Ubisoft Connect** esté desactivado (el Doctor lo corrige en 1 clic).
3. Asegúrate de lanzar siempre en modo Solitario (`[2]`, `[3]` o `[4]`, que añaden `-eac_launcher`).
