# Guía de Instalación Paso a Paso

Esta guía explica cómo instalar **Nomad ScriptHook r185 + WATCH_DOGS 2 Extended (WD2E) + Traducción al Español (VFS) + Mods (`patch3`) + DedSec Trainer Pro v4.2** de forma limpia, reversible y sin dañar los archivos originales de Watch Dogs 2.

---

## 1. Requisitos previos

Asegúrate de tener:
1. Una copia legítima de **Watch Dogs 2 para PC** (Ubisoft Connect, Steam o Epic Games) instalada y abierta al menos una vez.
2. **Nomad ScriptHook r185** para Watch Dogs 2 (descarga externa desde su repositorio/comunidad oficial).
3. *(Opcional, recomendado)* **WATCH_DOGS 2 Extended (WD2E 2.5.0.0 o superior)** descargado desde Nexus Mods (`WD2E*.zip`).
4. *(Opcional, recomendado)* **Traducción al Español para WD2E (SlimeSpanish)** descargada desde Nexus Mods (`SlimeSpanish*.zip`).

> **Nota legal:** Este repositorio contiene únicamente código Lua de código abierto y scripts `.bat` transparentes. No redistribuimos binarios de Ubisoft ni archivos de terceros.

---

## 2. Instalar Nomad ScriptHook r185

1. Localiza la carpeta `bin` dentro de tu instalación de Watch Dogs 2. Ejemplos habituales:
   - Ubisoft Connect: `C:\Program Files (x86)\Ubisoft\Ubisoft Game Launcher\games\WATCH_DOGS2\bin\`
   - Steam: `C:\Program Files (x86)\Steam\steamapps\common\WATCH_DOGS2\bin\`
   - Epic Games: `C:\Program Files\Epic Games\WATCH_DOGS2\bin\`
2. Extrae el archivo de **Nomad ScriptHook r185** dentro de esa carpeta `bin\`.
3. Comprueba que queden exactamente así:
   ```text
   WATCH_DOGS2\
   └── bin\
       ├── WatchDogs2.exe
       ├── dinput8.dll
       └── ScriptHook\
           ├── core.dll
           └── data\
   ```

---

## 3. Ejecutar el Instalador Paso a Paso

1. Cierra completamente **Watch Dogs 2** si estuviera abierto.
2. Haz doble clic en **`Install_DedSec_Trainer.bat`** en la raíz de este repositorio.
3. Sigue los **5 pasos guiados**:
   - **Paso 1/5 — Detección del juego:** Encuentra `WATCH_DOGS2` automáticamente (si lo tienes en otra unidad, arrastra la carpeta a la ventana y pulsa `Enter`).
   - **Paso 2/5 — Validación de ScriptHook:** Verifica que `bin\ScriptHook\core.dll` exista.
   - **Paso 3/5 — Instalación de DedSec Trainer Pro v4.2:**
     - Crea una copia de seguridad automática en `ScriptHook\data\trainer_backup`.
     - Mueve cualquier `scripts\teleporter` antiguo a `teleporter_backup` para evitar menús duplicados.
     - Configura `"enableAutoRefresh": false` en `config.json` para máxima estabilidad.
   - **Paso 4/5 — WATCH_DOGS 2 Extended + Español (VFS):**
     - Crea automáticamente `data_win64\mods\wd2_extended\`, `data_win64\mods\extra_mod\` y `bin\ScriptHook\data\vfs\languages\`.
     - Si tienes el ZIP de **SlimeSpanish**, responde `S` y arrastra el `.zip`: el instalador extrae los `.loc` al VFS y crea la copia `main_english.loc` para forzar los textos en español sin necesidad de reempaquetar `patch3.dat`.
     - Si tienes el ZIP de **WD2E**, responde `S` y arrastra el `.zip`: el instalador coloca `patch3.dat` / `patch3.fat` en `data_win64\mods\wd2_extended\` y los archivos `WD2E_*.txt` en la raíz del juego.
   - **Paso 5/5 — Launcher en el Escritorio:** Responde `S` para crear `Watch_Dogs_2_Launcher.bat` en tu Escritorio.

---

## 4. Cómo añadir otros mods `patch3` (ej. Ragdoll Deaths)

Si quieres alternar con otro mod basado en `patch3.dat` / `patch3.fat`:
1. Abre **`Watch_Dogs_2_Launcher.bat`** y elige **`[5] Abrir carpeta de Mods`**.
2. Copia el `patch3.dat` y `patch3.fat` de tu otro mod dentro de `data_win64\mods\extra_mod\`.
3. En el Launcher, elige **`[3] Modo Solitario: Mod Extra + Trainer`**.

> El Launcher utiliza un marcador seguro `.active_mod` y mueve los archivos de forma atómica, evitando mezclar o sobrescribir archivos originales.

---

## 5. Solución de problemas frecuentes (Troubleshooting)

### El juego se cierra nada más abrirse (crash al inicio)
- **Ubisoft Connect Overlay:** En muchos equipos Windows 10/11, el overlay de Ubisoft Connect entra en conflicto con los hooks de DirectX/ScriptHook.
  - **Solución:** Abre **Ubisoft Connect** → **Configuración** → desactiva **"Habilitar superposición en el juego para los juegos compatibles"** (o edita `%LOCALAPPDATA%\Ubisoft Game Launcher\settings.yaml` cambiando `overlay.enabled: false`).
- **Otros overlays:** Desactiva temporalmente NVIDIA App / GeForce Experience Overlay, MSI Afterburner / RivaTuner o Discord Overlay si persiste el cierre.
- **Easy Anti-Cheat activo:** Nunca inicies con ScriptHook desde el botón normal de Ubisoft/Steam sin `-eac_launcher`. Usa siempre `Watch_Dogs_2_Launcher.bat`.

### El juego sigue en inglés tras instalar SlimeSpanish
- Asegúrate de haber **reiniciado el juego por completo** después de copiar los `.loc` (el VFS de idiomas se lee al arrancar, no con `reloadall`).
- Verifica que existan `main_spanish.loc` y `main_english.loc` dentro de:
  `WATCH_DOGS2\bin\ScriptHook\data\vfs\languages\`

### Al pulsar `F4` no se abre el menú
- Verifica que iniciaste con la opción **`[2]`**, **`[3]`** o **`[4]`** del Launcher (`-eac_launcher`).
- Comprueba que `dinput8.dll` no tenga la extensión `.off` en `WATCH_DOGS2\bin\`.
- Pulsa `F1` para abrir la consola de ScriptHook y escribe `reloadall`. Si no abre la consola `F1`, ScriptHook no está cargando (revisa el Paso 2).

### Cómo desinstalar o volver a 100 % Vanilla (Online)
- **Temporal (para jugar Online):** Cierra el juego, abre `Watch_Dogs_2_Launcher.bat` y elige **`[1] Modo NORMAL (Online / Vanilla)`**. Esto desactiva `dinput8.dll` (`dinput8.dll.off`) y retira el `patch3` del mod.
- **Desinstalación completa:** Ejecuta la opción `[1]` del Launcher para restaurar el estado vanilla y borra manualmente `bin\dinput8.dll.off`, la carpeta `bin\ScriptHook\` y `data_win64\mods\`.
