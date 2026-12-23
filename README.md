# WATCH_DOGS 2 Extended (Español) + Mods & DedSec Trainer Pro v4.2

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Platform](https://img.shields.io/badge/Platform-Windows%20PC-lightgrey.svg)](docs/INSTALL_GUIDE.md)
[![Mode](https://img.shields.io/badge/Mode-Offline%20Single--Player%20Only-green.svg)](LEGAL_AND_POLICY.md)
[![ScriptHook](https://img.shields.io/badge/Requires-Nomad%20ScriptHook%20r185-orange.svg)](docs/INSTALL_GUIDE.md)
[![Author](https://img.shields.io/badge/Author-Diieeggoo0-black.svg?logo=github)](https://github.com/Diieeggoo0)

Pack completo de instalación, launcher seguro y **DedSec Trainer Pro v4.2** en español para jugar a **Watch Dogs 2 (PC)** con **WATCH_DOGS 2 Extended (WD2E) en Español + Mods (`patch3`)** en modo **Solitario (Offline)**, sin romper los archivos originales del juego y con soporte total para **teclados 60 %**.

> **Aviso importante de uso legítimo:** Este proyecto es un **mod de comunidad sin ánimo de lucro diseñado exclusivamente para jugar en solitario (offline)** utilizando el parámetro oficial `-eac_launcher`. **No** es un exploit, crack, vulneración ni truco para el modo online, y **no redistribuye archivos con derechos de autor ni binarios de terceros**. Consulta la política completa en [LEGAL_AND_POLICY.md](LEGAL_AND_POLICY.md).

---

## Documentación rápida

| Documento | Contenido |
| :--- | :--- |
| **[Guía de Instalación Completa](docs/INSTALL_GUIDE.md)** | Instalación paso a paso de ScriptHook r185, WD2 Extended, Traducción al Español (VFS), Trainer Pro, Launcher y solución de errores comunes. |
| **[Guía de Uso en Juego](docs/USAGE_GUIDE.md)** | Controles (incluyendo teclados 60 %), explicación de las 9 categorías, consola `F1`, packs de ropa, teletransportes y cambio seguro a Online. |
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
2. **Launcher Selector Seguro (`launcher/Watch_Dogs_2_Launcher.bat`)**
   - Se instala como acceso directo en tu Escritorio para alternar en 1 clic sin corromper archivos:
     - `[1]` **Modo Normal (Online / Vanilla / Sin Mods)** — desactiva `dinput8.dll` y retira los `patch3` de mods de forma atómica.
     - `[2]` **Modo Solitario: WATCH_DOGS 2 Extended (Español) + DedSec Trainer Pro (`F4`)**.
     - `[3]` **Modo Solitario: Mod Extra (`data_win64\mods\extra_mod`) + DedSec Trainer Pro (`F4`)**.
     - `[4]` **Modo Solitario: Solo ScriptHook + DedSec Trainer Pro (sin `patch3`)**.
3. **DedSec Trainer Pro v4.2 (`trainer/`)**
   - Menú nativo (`UI.SimpleMenu` en `F4`), sin caída de FPS, sin textos corruptos y 100 % en español.
   - **Compatible con teclados 60 %:** cada submenú incluye `<< Volver` en la primera fila para navegar solo con `Flechas` + `Enter`.

---

## Las 9 categorías de DedSec Trainer Pro v4.2

| # | Categoría | Funciones destacadas |
| :-: | :--- | :--- |
| 1 | **Acciones Rápidas** | Modo Dios, Munición Infinita, Volar (Noclip), Quitar Policía al instante (sin crasheo), Dinero (`+$100k` / `+$1M`) y Seguidores en vivo. |
| 2 | **Desbloqueos y Progreso** | 84 vehículos en *Coche a la Carta* (`UnlockAndBuyCarOnDemand`), Skill Tree, Subir Nivel (+10/11 Research Points), pinturas, skins de armas/RC, ropa de tiendas/DLC/recompensas y emotes. |
| 3 | **Misiones y Juego** | Completar misión actual (`SucceedMission_v2`), completar carreras, forzar interacción, cargar último checkpoint, abortar misión y Game Over. |
| 4 | **Teletransporte (50+)** | TP a donde apuntas con la mira (`GetReticleHitLocation`), guardar/cargar posición, 30+ interiores secretos con carga automática de capas LMA y 20 ubicaciones de San Francisco con buscador. |
| 5 | **Garaje DedSec** | Spawner de vehículos con buscador + **DedSec Customs** (reparar, coche indestructible, matrícula personalizada, motor, sirena, luces, freno en seco, alarma y explotar). |
| 6 | **Armería DedSec** | Recarga/munición, armas especiales/silenciadas/DLC (*SpecOps*, *Biometric*, *Cyberpunk*, *Doradas*, *Taser*) y 6 categorías con buscador. |
| 7 | **Packs de Ropa (1 Clic)** | **42 conjuntos completos instantáneos** para Marcus (Policía SFPD, Bombero, Paramédico, BlackOps, Aiden Pearce WD1, T-Bone, Defalt, Shuffler, Neon, etc.) + abrir armario en cualquier lugar. |
| 8 | **Mundo y Clima** | Hora con reloj en vivo, cámara lenta (`0.25x` a `2.0x`), clima con buscador, semáforos globales y activar/desactivar policía. |
| 9 | **Personaje, Gadgets y Cámara** | Cámara libre (FreeCam), ocultar/mostrar HUD, modelos NPC, facciones, Dron y Jumper RC. |

---

## Instalación rápida (Resumen)

> Para la guía detallada con solución de problemas, lee **[docs/INSTALL_GUIDE.md](docs/INSTALL_GUIDE.md)**.

1. Descarga los requisitos externos oficiales (no incluidos en este repo por derechos de autor):
   - **Nomad ScriptHook r185** para Watch Dogs 2 → extrae `dinput8.dll` y `ScriptHook\` en `WATCH_DOGS2\bin\`.
   - *(Opcional)* **WATCH_DOGS 2 Extended (WD2E)** en Nexus Mods.
   - *(Opcional)* **SlimeSpanish (Traducción Español WD2E)** en Nexus Mods.
2. Descarga o clona este repositorio:
   ```bash
   git clone https://github.com/Diieeggoo0/watch-dogs-2-extended-spanish-trainer-mods.git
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
| **`F1`** | Consola de comandos (`reloadall`, `help`, `god`, `cash`, `spawn`, etc.) |

---

## Créditos

- **Mantenimiento, rediseño, instalador y launcher:** [Diieeggoo0](https://github.com/Diieeggoo0)
- **Motor ScriptHook:** Nomad Group (Watch Dogs 2 ScriptHook)
- **Datos de interiores LMA:** Teleporter by Nickwasused
- **Mods externos compatibles (descarga aparte):** WATCH_DOGS 2 Extended (HeyItsMeSlick y equipo) y Traducción al Español (SlimeSpanish)

---

## Licencia

Distribuido bajo la licencia **MIT**. Consulta [LICENSE](LICENSE) y [LEGAL_AND_POLICY.md](LEGAL_AND_POLICY.md) para más detalles.
