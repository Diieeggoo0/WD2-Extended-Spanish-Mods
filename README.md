# WATCH_DOGS 2 Extended (Español) + Mods & DedSec Trainer Pro v7.6 — by Syntex Labs

[![Syntex Labs](https://img.shields.io/badge/Made%20by-Syntex%20Labs-00D98E?style=flat&logo=github&logoColor=white)](https://github.com/Diieeggoo0)
[![Release](https://img.shields.io/github/v/release/Diieeggoo0/WD2-Extended-Spanish-Mods?label=Descargar%20Release&color=00D98E)](https://github.com/Diieeggoo0/WD2-Extended-Spanish-Mods/releases/latest)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Platform](https://img.shields.io/badge/Platform-Windows%20PC-lightgrey.svg)](docs/INSTALL_GUIDE.md)
[![Mode](https://img.shields.io/badge/Mode-Offline%20Single--Player%20Only-green.svg)](LEGAL_AND_POLICY.md)
[![ScriptHook](https://img.shields.io/badge/Requires-Nomad%20ScriptHook%20r185-orange.svg)](docs/INSTALL_GUIDE.md)
[![Author](https://img.shields.io/badge/Author-Diieeggoo0-black.svg?logo=github)](https://github.com/Diieeggoo0)

Pack completo de instalación, launcher seguro con diagnóstico y **DedSec Trainer Pro v7.6** desarrollado por **Syntex Labs** para jugar a **Watch Dogs 2 (PC)** con **WATCH_DOGS 2 Extended (WD2E) en Español + Mods (`patch3`)** en modo **Solitario (Offline)**, sin romper los archivos originales del juego y con soporte total para **teclados 60 %**.

> **Aviso importante de uso legítimo:** Este proyecto es un **mod de comunidad sin ánimo de lucro diseñado exclusivamente para jugar en solitario (offline)** utilizando el parámetro oficial `-eac_launcher`. **No** es un exploit, crack, vulneración ni truco para el modo online, y **no redistribuye archivos con derechos de autor ni binarios de terceros**. Consulta la política completa en [LEGAL_AND_POLICY.md](LEGAL_AND_POLICY.md).

---

## Documentación rápida

| Documento | Contenido |
| :--- | :--- |
| **[Guía de Instalación Completa](docs/INSTALL_GUIDE.md)** | Instalación paso a paso de ScriptHook r185, WD2 Extended, Traducción al Español (VFS), Trainer Pro, Launcher y solución de errores comunes. |
| **[Guía de Uso en Juego](docs/USAGE_GUIDE.md)** | Controles (incluyendo teclados 60 %), explicación de las 11 categorías, consola `F1`, packs de ropa, teletransportes y cambio seguro a Online. |
| **[Mods Compatibles](docs/COMPATIBLE_MODS.md)** | Lista de mods verificados (WD2 Extended, SlimeSpanish, ReShade, `patch3` múltiples) y cómo combinarlos con Launcher Pro. |
| **[Política Legal y de Mods](LEGAL_AND_POLICY.md)** | Declaración de uso justo (*Fair Use*), no afiliación con Ubisoft, política anti-cheat (EAC) y exención de responsabilidad. |
| **[Registro de Cambios](CHANGELOG.md)** | Historial de versiones y mejoras de DedSec Trainer Pro. |
| **[Seguridad](SECURITY.md)** y **[Contribuir](CONTRIBUTING.md)** | Política de reportes de errores, transparencia de scripts y guía para colaborar. |

---

## ¿Qué incluye este repositorio?

1. **Instalador interactivo paso a paso (`Install_DedSec_Trainer.bat`)**
   - Detecta automáticamente tu instalación de Watch Dogs 2 (Ubisoft Connect, Steam, Epic Games o ruta manual).
   - Comprueba que el juego esté cerrado y valida Nomad ScriptHook r185.
   - Crea copia de seguridad automática de tu trainer original (`trainer_backup`) y evita menús duplicados (`teleporter_backup`).
   - Optimiza `config.json` (`enableAutoRefresh: false`) para evitar cierres inesperados.
   - Permite importar en un paso el ZIP de traducción al español (**SlimeSpanish** vía VFS) y el ZIP de **WATCH_DOGS 2 Extended** (`patch3.dat` / `patch3.fat`).
2. **Launcher Pro v7.0 (`launcher/Watch_Dogs_2_Launcher.bat`)**
   - Se instala en tu Escritorio para gestionar todo en 1 clic sin corromper archivos:
     - `[1]` **Modo Normal (Online / Vanilla / Sin Mods)** — desactiva `dinput8.dll` y retira los `patch3` de mods de forma atómica.
     - `[2]` **Modo Solitario: WATCH_DOGS 2 Extended (Español) + DedSec Trainer Pro (`F4`)**.
     - `[3]` **Gestor Dinámico de Mods (`data_win64\mods\*`)**: alterna entre múltiples mods `patch3` sin pisarlos.
     - `[4]` **Modo Solitario: Solo ScriptHook + DedSec Trainer Pro (sin `patch3`)**.
     - `[5]` **Backups y Restauración en 1 Clic** (`2688` + `dedsec_settings.lua` + `WD2E_Config.txt` con snapshot automático previo), `[6]` **Auto-Updater de GitHub**, `[7]` **Editor Visual de `WD2E_Config.txt`** y `[8]` **Diagnóstico "Doctor"** (optimiza `ScriptHook\config.json` y desactiva el Overlay de Ubisoft Connect en 1 clic).
3. **DedSec Trainer Pro v7.6 by Syntex Labs (`trainer/`)**
   - **Interfaz Red Engine × DedSec Pro (`trainer/ui/`):** panel moderno de 2 columnas con **4 temas persistentes**, **escala ajustable (`85% / 100% / 115%`)**, **Búsqueda Global Multi-Categoría con `Tab`** desde la raíz, **Mini HUD de Telemetría opcional** (hora, `km/h`, coordenadas y badges activos al cerrar el menú), toasts y modal de confirmación.
   - **Compatible con teclados 60 %:** navegación fluida con `Flechas`, `Enter`, `Backspace` (`Back`), `Tab` (buscar) y `F4`.

---

## Vista previa (Launcher Pro v6.4)

![Watch Dogs 2 Launcher Pro v6.4](docs/images/launcher_pro.png)

---

## Las 13 categorías organizadas de DedSec Trainer Pro v7.6

| # | Categoría | Funciones destacadas |
| :-: | :--- | :--- |
| 0 | **[0] Favoritos y Perfiles** | **Favoritos editables en vivo**, **Perfiles Guardados (3 Slots nombrables)** y **Ajustes de Interfaz (UI Pro)** con selector de tema persistente en disco y modo clásico. |
| 1 | **[1] Acciones Rápidas** | **Presets en 1 clic**, **BotNet (Batería) Infinita REAL**, **Sin Retroceso (No Recoil)**, **Dron Sin Cooldown**, **Limpiar Toda Búsqueda** (Poli/Seg/Bandas), **Tregua Total**, Modo Dios, Munición, Noclip, Guardar Partida, Resetear, Dinero y Seguidores. |
| 2 | **[2] Poderes DedSec y Caos** | **WD2 Extended En Vivo** (*ctOS Chaos*, *PaintShops*, *Emboscada*, *Taser RC 1s*, *Focus*, *1ra Persona*), **Mira Explosiva**, **Pantallas de la Ciudad (32 Broadcasts)**, **Retos Sandbox**, **Reality Bender** y **AI Overlord**. |
| 3 | **[3] Desbloqueos y Progreso** | **Centro de XP, Reputación WD2E y Divisas** (`AddReputationPoints`, Seguidores/Rango Recluta, `+10/50/100 RP`, XP Bonus/Vigilante, Dinero `$100K-$10M`), **41 Ventajas / Perks WD2E** (forzar Always ON), `41 Key Data`, armas, coches, ropa y **`DESBLOQUEAR TODO (100%)`**. |
| 4 | **[4] Misiones y Juego** | **Asistente Real de Misiones** (Modo Pasar Misión Rápido, Limpiar Enemigos de Zona, Hackear/Abrir Puertas en Mira), **Modo Carrera Fácil (Oro Garantizado sin tráfico)**, Guardar Partida y Checkpoint. |
| 5 | **[5] Teletransporte (130+)** | Coordenadas en vivo, TP a la mira, **Mis Lugares Favoritos (12 en disco)**, **Historial Reciente (8 últimos)**, **80+ Barrios y Monumentos del Mapa**, Concesionarios/Bases, 3 Slots y 30+ interiores (LMA). |
| 6 | **[6] Garaje DedSec** | **Showroom 3D en tu mira**, **Vehículos Favoritos persistentes en disco**, **Clonar Coche en Mira**, Coche Autónomo IA y **DedSec Customs** 100 % estable (Reparar, 75+ pinturas oficiales, Matrícula, Indestructible, Auto-Reparación, Voltear, Motor, Sirena y Luces). |
| 7 | **[7] Armería DedSec** | Recargar Munición + BotNet + Granadas, armas especiales/silenciadas/DLC (*SpecOps*, *Biometric*, *Cyberpunk*, *Doradas*, *Taser*) y 6 categorías con buscador. |
| 8 | **[8] Packs de Ropa (61)** | **61 packs y personajes reales en 7 categorías** (Wrench, Sitara, Josh, Dusan, Jordi Chin, Policía SFPD, Aiden WD1, Shuffler, Neon...), **Outfit Saver (5 slots nombrables)**, **Model Tools** y **Armario sin restricciones**. |
| 9 | **[9] Mundo y Clima** | Hora en vivo + **Timelapse**, cámara lenta (`0.25x–2x`), clima + **Tormenta de Arena**, Calles Mojadas, **Ciudad Vacía (Tráfico/Peatones)**, **Motion Blur**, semáforos y policía. |
| 10 | **[10] Personaje, Gadgets y Cámara** | **Modo Foto Pro (1 Clic)**, **Estudio Foto Pro** (5 presets de atmósfera/luz, congelar escena `0.01x`, DoF, reflejos), **Cámaras Cinematográficas (13 vistas)**, FreeCam, ocultar HUD/Minimapa, NPCs, facciones, Dron y Jumper RC. |
| 11 | **[11] Combate, IA y Facciones** | **TagAll**, limpiar enemigos, desvanecer escuadrones, destruir drones/RC, todas las facciones **Aliadas / Tregua / Guerra Total**, escolta invencible en mira y **AI Overlord**. |
| 12 | **[12] Entity Master** | **Spawn Rápido en 1 clic** (SFPD, SWAT, Coche IA, Helicóptero, Ambulancia, Bomberos), spawn inteligente por **Hash o Nombre**, congelar/descongelar en mira, lista dinámica y **Entity GC** (máx. 25). |

> **¿Buscas jugar como Policía (LSPDFR para Watch Dogs 2)?** Instala nuestro mod hermano independiente y 100 % compatible: **[Watch-Dogs-2-Police-Mod-SFPDFR](https://github.com/Diieeggoo0/Watch-Dogs-2-Police-Mod-SFPDFR)** (`[E]` en Comisarías SFPD, `[F5]` Radio Policial, 5 rangos y 5 tipos de avisos).

---

## Instalación rápida (Resumen)

> Para la guía detallada con solución de problemas, lee **[docs/INSTALL_GUIDE.md](docs/INSTALL_GUIDE.md)**.

1. Descarga los requisitos externos oficiales (no incluidos en este repo por derechos de autor):
   - **Nomad ScriptHook r185** para Watch Dogs 2 → extrae `dinput8.dll` y `ScriptHook\` en `WATCH_DOGS2\bin\`.
   - *(Opcional)* **WATCH_DOGS 2 Extended (WD2E)** en Nexus Mods.
   - *(Opcional)* **SlimeSpanish (Traducción Español WD2E)** en Nexus Mods.
2. Descarga la última versión lista para usar desde **[Releases](https://github.com/Diieeggoo0/WD2-Extended-Spanish-Mods/releases/latest)** *(recomendado)* o clona este repositorio:
   ```bash
   git clone https://github.com/Diieeggoo0/WD2-Extended-Spanish-Mods.git
   ```
3. Ejecuta **`Install_DedSec_Trainer.bat`** y sigue los 5 pasos guiados en pantalla.
4. Abre **`Watch_Dogs_2_Launcher.bat`** desde tu Escritorio y elige la opción **`[2]`** (Solitario).
5. Dentro de la partida, pulsa **`F4`** para abrir **DEDSEC TRAINER PRO**.

---

## Controles principales

| Tecla | Acción |
| :--- | :--- |
| **`F4`** | Abrir / cerrar el menú **DEDSEC TRAINER PRO** |
| **`Flechas Arriba / Abajo`** | Desplazarse por las opciones |
| **`Enter`** | Seleccionar / activar (y usar **`<< Volver`** en teclados 60 %) |
| **`Supr` (`Delete`)** / **`Numpad 0`** | Retroceder al menú anterior |
| **`F1`** | Consola de comandos (`reloadall`, `tp <lugar>`, `camreset`, `god`, `wanted 0`, `photomode`, `cloneveh`, `cleanmission`, `blackoutmax`, `slowmo`, `qs`/`ql`, `outfit`, `dumpall`, `status`, `help`) |

---

## Preguntas frecuentes (FAQ)

- **¿Me pueden banear por usar este mod?** No, siempre que juegues en modo **Solitario** desde el Launcher (`-eac_launcher`). Para jugar Online usa siempre la opción **`[1] Modo NORMAL`**.
- **¿Por qué algunos coches de WD2 Extended salen con candado en el teléfono?** Porque son coches añadidos por WD2E con IDs propios. Date dinero con el Trainer, haz **TP a Auto Elite / Total Motors** en `[5] Teletransporte` y cómpralos en 10 segundos.
- **¿Se guardan mis Outfits y QuickSaves al cerrar el juego?** Sí, desde **v6.2** se guardan automáticamente en disco (`ScriptHook/data/dedsec_settings.lua`).
- **¿Cómo actualizo a la última versión?** Abre **`Watch_Dogs_2_Launcher.bat`** y elige **`[6] Buscar y Actualizar DedSec Trainer Pro desde GitHub`**.

---

## Créditos — Syntex Labs

- **Desarrollo, diseño UI, instalador y launcher:** **Syntex Labs** ([Diieeggoo0](https://github.com/Diieeggoo0))
- **Mod hermano oficial de Policía (LSPDFR):** [Watch-Dogs-2-Police-Mod-SFPDFR](https://github.com/Diieeggoo0/Watch-Dogs-2-Police-Mod-SFPDFR) by Syntex Labs
- **Motor ScriptHook:** Nomad Group (Watch Dogs 2 ScriptHook)
- **Datos de interiores LMA:** Teleporter by Nickwasused
- **Mods externos compatibles (descarga aparte):** WATCH_DOGS 2 Extended (HeyItsMeSlick y equipo) y Traducción al Español (SlimeSpanish)

---

## Licencia

Distribuido bajo la licencia **MIT**. Consulta [LICENSE](LICENSE) y [LEGAL_AND_POLICY.md](LEGAL_AND_POLICY.md) para más detalles.
