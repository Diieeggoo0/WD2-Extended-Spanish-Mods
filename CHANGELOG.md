# Changelog

Todos los cambios relevantes de este proyecto se documentan en este archivo.

## [7.7.0] - 2026-12-31

### Añadido
- **Táctica de Objetivos y Rendición No Letal en `[11] Combate, IA y Facciones` (`trainer/menu/CombatAI.lua`):**
  - **Señalar / Fijar Objetivo en Mira:** marca al NPC con `SetTargetTagEntity` + GPS 3D y detecta automáticamente si es `HOSTIL` o `CIVIL` (`IsPawnEnemy`).
  - **Hacer Rendirse (No Letal / Vivo):** desarma, frena la huida, protege al NPC de morir (`SetPawnImmuneToDeath`) y lo inmoviliza vivo sin eliminarlo.
  - **Ordenar Escoltas Atacar Objetivo:** registra automáticamente cada escolta reclutado y les ordena abrir fuego sobre el objetivo señalado (`SendAICmdSetCombatTarget` + `SendAICommand_ShootAt`).
  - **Desmarcar Objetivo Actual:** limpia el resaltado y el GPS 3D al instante.

- **Launcher Pro `v7.2` (`launcher/Watch_Dogs_2_Launcher.bat`):**
  - Detección en vivo de **SFPDFR Police Mod (`F5`)** en la cabecera y en el Diagnóstico **Doctor** (versión y `sfpd_career.lua`).
  - **Auto-Updater GitHub ampliado (opción `[6]`):** actualiza **DedSec Trainer Pro**, instala/actualiza **SFPDFR Police Mod**, o actualiza **ambos en 1 clic** con backup previo automático.
  - **Backup y Restauración (opción `[5]`):** ahora también guarda y restaura **`sfpd_career.lua`** (rango, XP, arrestos y controles policiales) junto a partidas `2688`, `dedsec_settings.lua` y `WD2E_Config.txt`.

## [7.6.1] - 2026-12-26

### Arreglado
- **Puntos de Investigación (RP) funcionales en el Árbol de Investigación (`trainer/menu/Unlocks.lua`):** ahora otorga la moneda real de Watch Dogs 2 (`ItemComponents["GenericComponents.BotnetComponent"]` = `A4C3212502000080`), los 6 `GenericComponents` requeridos por nodos bloqueados, `SetProgression(1 & 2, pts)` y `SkillPointReward.Skillpoint` en bucle.
- **Dinero y Seguidores verificados en vivo (`Unlocks.lua`, `QuickActions.lua`):**
  - `GiveCashAmount` comprueba `GetCash()` antes/después con fallback automático a `ForceSetCash` + `ItemCash["Cash.Million"]`.
  - `GiveFollowersAmount` aplica `SetProgression(3, pts)` + `GenericComponents.FollowersComponent` (`3C014EAD02000080`) + fallback `ExecuteReward_V3` + `RefreshFollowersWall()`, mostrando el delta real.
- **Reputación WD2E (`DedSecAddReputation`):** activa `EnableReputation(1)` + `AddReputationPoints(pts)` + `AddReputationIncident` + `DisplayReputationBar()` + `ReputationBarFunc()` con trazado real en consola `F1`.
- **Comando `testprog` en `F1` (`dev_dumper.lua`):** diagnostica al instante `GetCash()`, `GetFollowers()`, `GetCurrentReputationState()` y componentes reales.

## [7.6.0] - 2026-12-26

### Añadido (Identidad Oficial Syntex Labs)
- **Branding oficial de Syntex Labs en la UI Pro (`trainer/ui/Theme.lua`, `Menu.lua`, `Favorites.lua`):**
  - Nuevo tema predeterminado oficial **`Syntex Labs`** (Obsidiana Carbón `#0B0E10` + Verde Esmeralda Neón `#00D98E`, fiel a la identidad visual de la comunidad).
  - **Logo vectorial oficial de Syntex Labs** dibujado en vivo (`M.drawSyntexLogo`: hexágono carbón con borde esmeralda y `S` origami blanco/plata/esmeralda) en la cabecera junto a **`SYNTEX LABS`** + **`DEDSEC TRAINER PRO`**.
  - Firma **`by Syntex Labs`** en el pie del menú y nueva sección **`Creditos / Acerca de → Syntex Labs - Creditos Oficiales`** en `Ajustes de Interfaz (UI Pro)`.
- **Branding Syntex Labs** en `manifest.json`, `main.lua`, `Install_DedSec_Trainer.bat`, **Launcher Pro v7.1** y `README.md`.

## [7.5.0] - 2026-12-26

### Añadido y Rediseñado
- **Rediseño visual RedEngine Rounded UI (`trainer/ui/Theme.lua`, `Menu.lua`):**
  - **Esquinas redondeadas reales (`M.roundRect`):** ventana principal (`12 px`), contenedor interior (`8 px`), botones/pills (`6 px`), interruptores tipo píldora RedEngine (`9 px`), toasts y modal de confirmación con curvatura real y borde curvo `1 px`.
  - **Eliminado el fondo gris que sobresalía:** retirada la sombra desplazada y migrada la paleta a **obsidiana mate profunda** (`#0B0D12` / `#0C0C0F`) con mayor contraste y limpieza visual.
  - **Nuevo diseño de estructura:** pill `"Tab: Buscar global..."` integrada en la sidebar izquierda, indicadores geométricos por categoría, contenedor interior redondeado para las opciones (sin cajas recargadas en filas no seleccionadas; solo la fila activa brilla con borde curvo luminoso) y barra inferior integrada.
- **`[4] Misiones y Juego` 100 % real y pulido (`trainer/menu/Game.lua`):**
  - `Limpiar Zona` ahora neutraliza también drones/RC enemigos, `Tregua Total` activa perks sigilo WD2E, `Hackear / Abrir Puerta` añade fallback a entidad más cercana, nuevo botón `Recarga Total + Quitar Busqueda`, y `Modo Carrera Facil` repara e invencibiliza tu vehículo al instante. Retirado el botón engañoso de saltar misión que el motor Disrupt no expone a ScriptHook.

## [7.4.0] - 2026-12-26

### Añadido y Mejorado
- **Fuente Gruesa de Alta Legibilidad (`trainer/ui/Menu.lua`, `Theme.lua`, `Storage.lua`, `Favorites.lua`):**
  - Nuevo renderizado de trazo grueso (`minW = 2 px` + sombra nítida) activado por defecto para leer todo el menú sin esfuerzo en 1080p/1440p/4K (alternable en `Ajustes de Interfaz (UI Pro)` → `Fuente Gruesa`).
- **Todas las Categorías Ordenadas con Secciones + Nueva Categoría `[11] Combate, IA y Facciones`:**
  - Separadores limpios (`AddSection`) en las **13 categorías** (*Garaje*, *Teletransporte*, *Armería*, *Packs*, *Mundo*, *Personaje*, *Poderes*, *Entity Master* y la nueva **`[11] Combate, IA y Facciones`** con TagAll, Tregua/Aliados/Guerra Total, Escolta y AI Overlord).
- **Garaje DedSec Reorganizado y Arreglado (`trainer/menu/Vehicle.lua`):**
  - Ordenado en *Showroom y Favoritos*, *Mi Vehículo Actual (Customs)*, *Acciones en Mira e IA* y *Mantenimiento*.
  - `DedSec Customs` siempre accesible (incluso a pie para activar Indestructible/Auto-Reparar/75+ Pinturas) y `Invocar Coche Autónomo` corregido con `VehicleArchetype["Muscle.02.02_Bratva"]`.
- **Entity Master 100 % Funcional (`trainer/entity/EntityManager.lua`, `EntityBrowser.lua`):**
  - `SpawnByHash` inteligente: resuelve nombres de `VehicleArchetype` (ej. `Police.02`), hashes numéricos y strings.
  - Nuevo submenú **`Spawn Rápido (Policia/SWAT/Heli)`**, filtro mejorado en `GetTargetOrNearest()` (ignora jugador, tu coche actual y `MapIcon.*`) y añadido **`Mira: Descongelar Fisicas`**.
- **6 Presets Pro Reales y Completos (`trainer/menu/QuickActions.lua`):**
  - *DedSec God Total*, *Sigilo Fantasma (Stealth Pro con armas silenciadas + perks sigilo)*, *Caos Total (ctOS + Blackout + Guerra)*, *Piloto / Carrera Pro*, *Cine / Fotógrafo Pro* y *Modo Normal (Limpiar Todo)*.

## [7.3.2] - 2026-12-26

### Arreglado
- **`UI.SimpleTextInput` (`trainer/ui/Menu.lua`):** eliminado el reenvío de varargs extra (`...`) hacia `M.nativeUI.SimpleTextInput` de Nomad ScriptHook r185 (que solo acepta 2 argumentos `title, callback`), corrigiendo el error `bad argument #2` en `EntityBrowser`, `Vehicle` (matrícula), `Favorites` (renombrar perfil) y `Packs` (Outfit Saver / Model Tools).

## [7.3.1] - 2026-12-26

### Cambiado
- **Extracción de SFPDFR a mod independiente:** El modo Policía **SFPD First Response (LSPDFR)** pasa a su propio repositorio independiente y 100 % compatible ([Watch-Dogs-2-Police-Mod-SFPDFR](https://github.com/Diieeggoo0/Watch-Dogs-2-Police-Mod-SFPDFR)) con comisarías interactivas (`[E]`), menú propio (`[F5]`) y cero conflictos con `F4`.
- **Diagnóstico mejorado en `trainer/ui/Menu.lua`:** `M.run` usa `xpcall` + `debug.traceback` para informar menú, botón y línea exacta ante cualquier error de ejecución.

## [7.3.0] - 2026-12-26

### Añadido
- **NUEVA CATEGORÍA `[12] Policía SFPD (LSPDFR para Watch Dogs 2)` (`trainer/police/SFPDMod.lua`, `trainer/menu/Police.lua`):**
  - **Servicio Policial Real (On/Off Duty):** te viste con el uniforme de tu rango, equipa tu armamento reglamentario (incluyendo Taser no letal), despliega tu patrulla oficial, hace aliada a la policía (`RelationShips["Friend"]` + `FelonySystemEnable(false)`) y marca a las bandas criminales como hostiles.
  - **Carrera Policial de 5 Rangos Persistente en Disco (`Storage.Data.PoliceCareer`):** *Cadete SFPD* (0 XP) → *Oficial de Patrulla* (150 XP) → *Sargento Interceptor* (400 XP) → *Detective / FBI* (800 XP) → *Comandante SWAT* (1400 XP), desbloqueando progresivamente uniformes, armas y **11 vehículos oficiales** (Patrullas SFPD/Oakland, Interceptores, SUV/Furgón FBI, Blindado SWAT, Lancha SFPD, Ambulancia y Bomberos).
  - **Central de Radio y 5 Tipos de Avisos Reales (Callouts + Auto-Dispatch):** `[10-80]` Robo de Vehículo / Persecución IA, `[10-71]` Asalto / Tiroteo de Bandas, `[10-32]` Vehículo Sospechoso / Contrabando, `[10-54]` Fuga a Alta Velocidad y `[10-66]` Apoyo a Unidad / Emboscada, todos con **GPS 3D (`SetGPS3DTarget`)**, seguimiento en vivo y recompensas de **XP SFPD + Dinero + Reputación WD2E**.
  - **Banner de Radio SFPD en Vivo (`trainer/ui/Menu.lua`):** barra superior central con baliza azul/roja pulsante durante alertas activas mostrando código, zona, distancia en metros y rango.
  - **Acciones Tácticas:** **Dar el Alto (`10-11 Traffic Stop`)**, **Arrestar Sospechoso en Mira**, **Código 3 (Sirena + Balizas + Foco)** y **Pedir Refuerzos SFPD (Patrulla IA)**.
  - **Nuevos comandos `F1`:** `duty`, `call`, `stop`, `arrest`, `backup`, `code3`.

## [7.2.0] - 2026-12-26

### Añadido
- **Auto-Guardado y Auto-Restauración Instantánea de Todos los Ajustes (`Storage.lua`, `StateWatcher.lua`, `Favorites.lua`):**
  - Cada vez que activas o desactivas cualquier permiso/cheat (*Modo Dios*, *Munición Infinita*, *BotNet Infinita*, *No Recoil*, *Dron Sin Cooldown*, *Nunca Buscado*, *Vehículo Indestructible*, *Auto-Reparación*, *Noclip*, *Ciudad Vacía*, toggles en vivo de WD2E y las *41 Ventajas WD2E*), el estado completo se guarda automáticamente en `ScriptHook/data/dedsec_settings.lua` (`LastSessionStates`).
  - Al reiniciar el juego o ejecutar `reloadall` en `F1`, el Trainer restaura automáticamente todos los permisos que tenías activos la última vez (controlable desde `Ajustes de Interfaz (UI Pro)` → `Auto-Guardar Ultimos Ajustes`, activado por defecto).
- **Puntos de Rango en la Clasificación (`Recluta -> Maestro`) en `[3] Desbloqueos y Progreso` → `XP, Reputacion, Recluta y Divisas` (`trainer/menu/Unlocks.lua`):**
  - `+Puntos Operaciones Coop. (x1 / x10)` (`CoopStories.Coop.Elite/Insane/Hard` + `Coop_Optional_objectives`).
  - `+Puntos Invasiones Hackeo (x10)` (`OnlineHacking.*`), `+Puntos Cazarrecompensas (x10)` (`BountyMissionReward.*`) y `+Puntos Showd0wn (x10)` (`Showd0wn.Winner_Followers`).
  - `Premios Clasificacion y Temporadas 1-12` (`Leaderboard_Bundle` + ropa `OnlineSeason01..12` + `OnlineBounty` + `OnlineHacker`).
- **Nuevos comandos en Consola `F1` (`trainer/commands/dedsec_pro.lua`):** `cooprank <veces>` y `rankall`.

## [7.1.0] - 2026-12-26

### Añadido
- **Centro de XP, Reputación WD2E, Recluta y Divisas (`trainer/menu/Unlocks.lua`):**
  - **Reputación WD2 Extended en vivo** (la barra/notificaciones de arriba a la derecha): `+100 / +500 / -100 / -500` puntos (`AddReputationPoints`), `Ver Barra / Estado de Reputación` (`DisplayReputationBar` + `GetCurrentReputationState`), toggle `Sistema de Reputación WD2E` y toggle `Sin Penalización al Robar Coches` (`Reputation_Vehicle = 0`).
  - **Seguidores / Rango de Recluta DedSec:** `+50K / +250K / +1M / +5M` seguidores (`SetProgression(3, ...)` + `RefreshFollowersWall`) + **Recompensas de Eventos DedSec / Coop / Bounty / Paramédico** (`ItemFollowers` & `Items`).
  - **Puntos de Investigación (RP) y XP Bonus:** `+10 / +50 / +100 RP` reales + `+5.000 / +25.000 XP Bonus` (`Bonus.XP_5000`, `SideMissionXP`, `Vigilante.LethalXP/NonLethalXP` + `SetProgression(2, ...)`).
  - **Dinero:** `+$100K / +$1M / +$10M`.
- **Gestor de las 41 Ventajas / Perks de WD2 Extended (`trainer/menu/Unlocks.lua`):**
  - Control directo en vivo de los 41 `Globals.FREEROAM.Skill_*` de `WD2E_SkillConfig.txt`: **Forzar Todas Always ON (Modo 2)**, activar por categoría (*Combate 17*, *Parkour/Sigilo/Dron 7*, *Conducción 8*, *Botín/Dinero/Eventos 9*), restaurar a Normal (Modo 1), desactivar (Modo 0) y activar los **Cheat Perks nativos** (`EngineOverride` + `EnvironmentRCs`).
- **Nuevos comandos en Consola `F1` (`trainer/commands/dedsec_pro.lua`):**
  - `rep <puntos>` (ej. `rep 500`, `rep -250`), `repbar`, `rp <puntos>`, `followers <cantidad>` y `perks <on|normal|off>`.

## [7.0.0] - 2026-12-26

### Añadido
- **Búsqueda Global Multi-Categoría desde la Raíz (`trainer/ui/Menu.lua`):**
  - Pulsar `Tab` en el menú principal abre la búsqueda global en las 11 categorías (incluyendo submenús cacheados como *Estudio Foto Pro*, *Showroom 3D*, *WD2 Extended En Vivo* y *DedSec Customs*) y permite ejecutar o abrir cualquier resultado en 1 clic.
- **Mini HUD / Barra de Telemetría Opcional (`trainer/ui/Menu.lua`, `Storage.lua`, `Favorites.lua`):**
  - Barra compacta opcional en la esquina superior izquierda cuando el menú está cerrado (se oculta automáticamente en Modo Foto y al ocultar el HUD): muestra hora en vivo (`HH:MM`), velocímetro real (`km/h` en vehículo), coordenadas `(X, Y, Z)` y badges de estados activos (`DIOS`, `BOTNET`, `NO RECOIL`, `SIN POLI`, `VEH GOD`, `VOLAR`).
  - Toggle persistente en `Ajustes de Interfaz (UI Pro)` y comando `hudbar` en consola `F1`.
- **Escala de Interfaz Persistente (`UIScale`: `85%` / `100%` / `115%`):**
  - Ajusta el tamaño de la UI Pro y la barra de telemetría en vivo desde `Ajustes de Interfaz (UI Pro)` o con `uiscale <valor>` en `F1`.
- **TP a Mi Último Vehículo (`StateWatcher.lua`, `Vehicle.lua`, `dedsec_pro.lua`):**
  - Rastrea automáticamente el último vehículo conducido (`LastVehicleId`) para volver a él en 1 clic desde `[6] Garaje DedSec` o con el comando `mycar` en `F1`.
- **Launcher Pro v7.0 (`launcher/Watch_Dogs_2_Launcher.bat`):**
  - Opción `[5]` ampliada a **Gestor de Backups y Restauración en 1 Clic**: crea backups completos (`2688` + `dedsec_settings.lua` + `WD2E_Config.txt`), lista todos los backups en `Mis Documentos\WD2_Save_Backups`, crea un snapshot de seguridad `pre_restore_` antes de sobrescribir y restaura todo automáticamente.

## [6.9.0] - 2026-12-26

### Arreglado (Auditoría profunda)
- **`ApplyPreset()` (`trainer/menu/utils.lua`):** ahora sincroniza correctamente las claves WD2E (`infiniteBattery`, `noRecoil`, `droneNoCooldown`, `unlimitedAmmo`) con `Globals.FREEROAM.Trainer_*`, corrigiendo el favorito `Preset DedSec God Mode (1 Clic)`.
- **`ResetPlayerSafe()` (`trainer/menu/utils.lua`):** ahora restaura también todos los flags WD2E (`Trainer_InfiniteBattery`, `NoRecoil`, `DroneCooldown`, `InfiniteAmmo`), el estado interno de `PhotoModeActive`, `StopAfterRain`, `PopEnvironmentWeatherOverride`, `EnableCameraDoF(0)`, `EnableMotionBlur(1)` y reactiva el tráfico (`WorldSpawner`) si estaba pausado.
- **`RenameProfileSlot()` (`trainer/menu/Favorites.lua`):** corregida la firma de `UI.SimpleTextInput` para Nomad ScriptHook r185 (callback `function(ok, text)`).
- **`OutfitManager:RenameSlot()` (`trainer/player/OutfitManager.lua`):** ahora guarda el nuevo nombre en disco (`Storage:Save()`).
- **`SavedSlotsMenu()` (`trainer/menu/Teleport.lua`):** unificado con `QuickSave(1-3)` / `QuickLoad(1-3)` para que los 3 slots persistan en disco y muestren sus coordenadas guardadas.
- **`clearpeds` (`trainer/commands/dedsec_pro.lua`):** corregida la firma de `UnspawnAllPedestriansInRadius(plyId, 80.0)` y eliminados restos de mensajes de contraseña Admin en modo Solitario.
- **`BuildStatusString()` (`trainer/player/StateWatcher.lua`):** versión dinámica sincronizada con `DedSecTheme.version` + indicador `NR` (No Recoil).

### Añadido
- **Auto-Carga de Perfil al Iniciar (`Storage.lua`, `StateWatcher.lua`, `Favorites.lua`):** elige un slot (`OFF`, `Slot 1`, `2` o `3`) en `Perfiles Guardados` para aplicar automáticamente tus poderes y outfit nada más entrar a partida.
- **Indicadores en vivo ampliados en UI Pro (`trainer/ui/Menu.lua`):** nuevas píldoras `NO RECOIL` y `FOTO` en cabecera + puntos verdes de estado activo en la sidebar para `[2] Poderes`, `[9] Mundo` y `[10] Personaje`.
- **Consola `F1` ampliada (`trainer/commands/dedsec_pro.lua`):**
  - `tp <lugar>` ahora busca primero en tus **Lugares Favoritos guardados** y registra cada destino en el **Historial Reciente**.
  - Nuevos comandos: `profile <1-3>`, `favveh <nombre>` y `photo <sunset|neon|fog|noon|storm|reset>`.
- **Launcher Pro v6.5 (`launcher/Watch_Dogs_2_Launcher.bat`):**
  - Backup completo (`[5]`) ahora incluye `dedsec_settings.lua` y `WD2E_Config.txt` además de las partidas Ubisoft (`2688`).
  - Diagnóstico "Doctor" (`[8]`) ahora verifica y optimiza automáticamente `ScriptHook\config.json` (`enableAutoRefresh: false`) para evitar cierres inesperados.

## [6.8.0] - 2026-12-26

### Añadido
- **Ajustes de Interfaz (UI Pro) con persistencia en disco (`Storage.lua`, `Theme.lua`, `Favorites.lua`):**
  - Nuevo submenú `Ajustes de Interfaz (UI Pro)` dentro de `[0] Favoritos y Perfiles` para cambiar en vivo entre los 4 temas (*DedSec Cyan*, *Red Engine*, *DedSec Violet*, *Terminal Green*), alternar *Modo Clásico (`UI.SimpleMenu`)*, probar notificaciones toast y restaurar valores por defecto.
  - Persistencia automática en `ScriptHook/data/dedsec_settings.lua` (`UITheme`, `UIClassicMode`) cargada al iniciar `main.lua` y sincronizada con el comando `theme` de `F1`.
- **Búsqueda rápida global con `Tab` en cualquier submenú (`trainer/ui/Menu.lua`):**
  - Pulsar `Tab` ahora filtra opciones en cualquier submenú (incluso sin buscador dedicado), mostrando una píldora visual `Filtro: <texto>` en la cabecera derecha y estado vacío claro (`Back` limpia el filtro).
  - Corregido el reenvío de `Activate()` y argumentos extra en el wrapper `UI.SimpleTextInput` de `Menu.lua` (soluciona renombrar perfiles y matrícula personalizada en UI Pro).
- **Vehículos Favoritos persistentes (`trainer/menu/Vehicle.lua` + `Storage.lua`):**
  - Nuevo submenú `Mis Vehiculos Favoritos (Disco)` en `[6] Garaje DedSec` para guardar el coche actual (por hash con nombre) o el último coche previsualizado del Showroom 3D, spawnearlos en 1 clic y eliminarlos cuando quieras.
- **Teletransporte con Favoritos e Historial Reciente (`trainer/menu/Teleport.lua` + `Storage.lua`):**
  - `Mis Lugares Favoritos (Disco)`: guarda hasta 12 ubicaciones personalizadas con nombre y elimínalas desde el menú.
  - `Historial Reciente (Ultimos 8)`: registra automáticamente los últimos 8 destinos visitados para volver en 1 clic.
- **Estudio Foto Pro (`trainer/menu/Character.lua`):**
  - Nuevo submenú `Estudio Foto Pro (Atmosfera)` con 5 presets de iluminación/clima (*Atardecer Dorado*, *Noche Neón + Lluvia*, *Niebla San Francisco*, *Mediodía Limpio*, *Tormenta Dramática*), congelación de escena (`0.01x` / `0.05x` / `0.25x` / `1.0x`), DoF y reflejos de calles mojadas.
- **Validador Pre-Release ampliado (`scripts/validate_release.ps1`):**
  - Verifica consistencia de versión semántica en los 6 archivos obligatorios de la Release Policy + `Theme.lua`, resuelve todos los `include("...")` de `main.lua` y `menu/menu.lua`, y valida sintaxis con `luac` si está instalado.

## [6.7.0] - 2026-12-26

### Añadido
- **Rediseño completo de interfaz Red Engine × DedSec Pro (`trainer/ui/Theme.lua`, `Menu.lua`, `Font.lua`):**
  - Layout de 2 columnas (Sidebar de categorías con vista previa en vivo + Panel de opciones con tarjetas, bordes de `1 px`, separadores por categoría y scrollbar fino).
  - Paleta oscura DedSec (`#0B0F17`, `#111827`, `#00E5FF`, `#22C55E`, `#EF4444`) + 4 temas intercambiables en vivo desde `F1` (`theme dedsec|redengine|violet|matrix`) y modo fallback clásico (`DedSecTheme.classic = true`).
  - Escalado automático 1080p / 1440p / 4K sin pisar el minimapa, contador entero limpio (`X / Y`), etiquetas dinámicas de estados activos (`DIOS`, `MUNICIÓN`, `BOTNET`, `SIN POLI`, `VOLAR`, `VEH GOD`), descripción de 2 líneas, cápsulas de teclas 60 %, toasts apilables y modal de confirmación para acciones irreversibles.
  - Arquitectura *single-table* (`local M = {}`) compatible con el límite de upvalues de la VM Lua 5.1 del motor Disrupt.
- **`[3] Desbloqueos y Progreso` (`menu/Unlocks.lua`) ampliado al 100 %:**
  - **`+100 Puntos de Investigación (RP)`** reales (`SkillPointReward.Skillpoint` + `SetProgression(1, 100)`), funcional incluso en Nivel 45+.
  - **`Todos los Datos Clave (41 Key Data)`** (`ItemComponents` + `ItemAccessCodes` + `ItemAccessCodesCoop`) para quitar el candado de todos los nodos finales del árbol de investigación.
  - **`Todas las Armas WD2 (Impresora 3D/DLC)`** y **`Todas las Armas (Incl. WD1/Especiales)`**.
  - **`Toda la Ropa (13 colecciones)`** (incluyendo `ItemClothingDefaultSkin`) + **`Abrir Armario Aquí`**.
  - **`DESBLOQUEAR TODO EL JUEGO (100%)`** en 1 clic con guardado automático.
- **`[4] Misiones y Juego` (`menu/Game.lua`) clasificado por categorías:**
  - Asistente de Misión (*Modo Pasar Misión Rápido*, *Limpiar Zona*, *Tregua Total*, *Hackear/Abrir Puerta en Mira*, *Completar Interacción/Hackeo*, *Dar por Cumplida Misión/Objetivo*), Carreras y Control de Partida.

## [6.6.1] - 2026-12-26

### Arreglado
- **Launcher Pro v6.4 (`[8] Diagnóstico "Doctor"`):** corregido error de comillas escapadas (`\"`) en `cmd.exe` que dejaba la pantalla en blanco; migrado a comprobaciones nativas instantáneas + lectura JSON de versión + comprobación limpia del Overlay de Ubisoft Connect.
- **README.md:** añadida captura oficial del **Launcher Pro v6.4** (`docs/images/launcher_pro.png`).

## [6.6.0] - 2026-12-26

### Añadido
- **Perfiles Guardados (3 Slots persistentes en disco)** en `[0] Favoritos y Perfiles`: guarda, renombra y carga en 1 clic tu combinación de poderes (`God`, `Munición`, `BotNet`, `No Recoil`, `Dron`, `NeverWanted`, `VehicleGod`, `AutoRepair`) + el outfit actual de Marcus en `dedsec_settings.lua`.
- **Favoritos Editables en Vivo (`Personalizar Favoritos`)**: añade o quita cualquiera de las 16 acciones rápidas sin tocar código, guardado automáticamente en disco.
- **Launcher Pro v6.4**:
  - **Diagnóstico "Doctor" (`[8]`)**: verifica en 1 clic `WatchDogs2.exe`, `dinput8.dll`, versión del Trainer, `dedsec_settings.lua`, traducción `SlimeSpanish`, `patch3` y detecta/desactiva el Overlay de Ubisoft Connect.
  - **Backup automático pre-actualización (`[6]`)**: guarda `dedsec_settings.lua` y partidas `2688` antes de descargar e instalar una nueva Release de GitHub.
- **Calidad y Comunidad**:
  - Validador automático pre-release (`scripts/validate_release.ps1`) + verificación automática en GitHub Actions (`release.yml`: 0 binarios prohibidos, 100 % ASCII Lua, sin `d3d.DrawText`, `manifest.json` válido).
  - Nueva guía de mods verificados: `docs/COMPATIBLE_MODS.md`.

## [6.5.1] - 2026-12-25

### Arreglado y Mejorado
- **`[4] Misiones y Juego` (`menu/Game.lua`):** eliminados los botones sin efecto real del motor (`SucceedMission_v2(1)` y `CompletedOne*Race()`, ya que Disrupt exige un `CDominoBoxInstance` interno para completar misiones y no expone API para escribir medallas en el mapa).
- **Añadido `Modo Carrera Facil (Oro Garantizado)` y `Restaurar Trafico Normal`:** desactiva el tráfico/peatones (`ToggleWorldSpawner` + limpieza de zona) y activa `VehicleGod` + `AutoRepair` + `ClearAllSearch` para ganar cualquier carrera de Motocross, eKart o Dron y registrar medallas de Oro reales en el mapa.
- **Corregido `DedSecClearMissionEnemies()` y `Modo Pasar Mision Rapido`:** ahora llaman a `StateWatcher:ClearAllSearch()` (policía + seguridad + bandas).
- **Comando dev `scanmissions`** añadido en `commands/dev_dumper.lua`.

## [6.5.0] - 2026-12-25

### Añadido
- **80+ Barrios y Monumentos del Mapa en vivo (`MapIcon.AreaOfInterest.*`):** nuevo submenú con buscador en `[5] Teletransporte (130+)` cubriendo todo San Francisco, Oakland, Marin y Silicon Valley.
- **Comando `tp <lugar>` ampliado:** ahora busca también en los 80+ barrios y monumentos del mapa (ej. `tp chinatown`, `tp castro`, `tp twinpeaks`, `tp paloalto`, `tp union`).
- **Comando dev `scanmarker`** en `commands/dev_dumper.lua`.

## [6.4.0] - 2026-12-25 (Integración Nativa en Vivo con WD2 Extended)

### Añadido
- **Cheats nativos reales de `Globals.FREEROAM` en `[1] Acciones Rápidas`:**
  - **BotNet (Batería) Infinita REAL** (`Trainer_InfiniteBattery`).
  - **Sin Retroceso / No Recoil** (`Trainer_NoRecoil`).
  - **Dron Sin Cooldown** (`Trainer_DroneCooldown`).
  - **Munición Infinita nativa** (`Trainer_InfiniteAmmo`) integrada con el preset *DedSec God Mode*.
- **Submenú `WD2 Extended En Vivo (Sin Reiniciar)` en `[2] Poderes DedSec y Caos`:**
  - **ctOS Chaos** (`ctOSChaos_Toggle`), **Lanzar Emboscada Ahora** (`TriggerAmbushNow`), **Talleres de Pintura en Mapa** (`PaintShops_Enabled`), **Casco Automático en Moto**, **Taser Jumper RC (Cooldown 1s)**, **Primera Persona**, **Modo Focus WD1**, **Reputación** y **Modo Developer WD2E** — todo activable en vivo sin reiniciar el juego.

## [6.3.0] - 2026-12-25

### Añadido
- **Editor visual de `WD2E_Config.txt` en `Watch_Dogs_2_Launcher.bat` (opción `[7]`):** activa/desactiva en 1 clic *Primera Persona*, *Modo Focus (WD1)*, *Reputación*, *Emboscadas*, *Taser del Jumper RC*, *Tiendas de Tatuajes*, *Penalización por Muerte/Arresto* y *Perfil ctOS de Marcus*.
- **Cámaras Cinematográficas (`CameraSpots` + `EnableCameraDoF` + `camreset`)** en `[10] Personaje, Gadgets y Cámara` (13 ángulos de película + Depth of Field).
- **Teletransporte por nombre en consola `F1` (`tp <lugar>`):** busca instantáneamente entre Concesionarios/Bases, 20 lugares de San Francisco y 30+ interiores secretos (ej. `tp alcatraz`, `tp auto`, `tp golden`, `tp nudle`).
- **Coche Autónomo IA en Calle** en `[6] Garaje DedSec` y **Guía de Supervivencia + Datos Narrativos** en `[3] Desbloqueos y Progreso`.

## [6.2.0] - 2026-12-25

### Añadido
- **Persistencia en disco (`player/Storage.lua`):** guarda automáticamente entre partidas tus **5 Slots de Outfit Saver**, **3 Slots de QuickSave**, *Showroom 3D* y *Entrar al Spawnear* en `ScriptHook/data/dedsec_settings.lua`.
- **Pantallas de la Ciudad (32 Broadcasts)** (`ScriptHook.PlayBroadcast`) y **Retos Sandbox** (*Supervivencia Nivel 5 + Guerra de Bandas* y *Sigilo Cinematográfico*) integrados en el menú compacto **`[2] Poderes DedSec y Caos`** (11 categorías totales).
- **Concesionarios y Bases Clave** en `[5] Teletransporte` (*Auto Elite*, *Total Motors*, *Yacht Club*, *Hackerspace SF*, *Oakland* y *Alcatraz*).
- **Instalador y Launcher Pro v6.2:** detector automático de **Ubisoft Connect Overlay** en `Install_DedSec_Trainer.bat`, **Backup de Partidas Guardadas en 1 clic**, **Gestor dinámico de cualquier mod `patch3`** y **Auto-Actualizador desde GitHub Releases** en `Watch_Dogs_2_Launcher.bat`.
- **Plantillas de Issues (`.github/ISSUE_TEMPLATE/`)** y **FAQ** en `README.md`.

## [6.1.0] - 2026-12-25 (Estabilidad y Funciones 100 % Reales)

### Corregido
- **Eliminado el crasheo de `Taller de Partes` en `Vehicle.lua`:** retirada la manipulación de nodos `SetVehiclePartPosition/Rotation` inestable en Nomad ScriptHook; `DedSec Customs` mantiene únicamente funciones 100 % estables y probadas.
- **Showroom 3D ahora aparece exactamente donde apuntas con la cámara** (`GetReticleHitLocation()` con recorte automático a `8 m` si apuntas lejos), en lugar de la dirección del torso de Marcus.
- **Limpiar Toda Búsqueda (`ClearAllSearch`) + Tregua Total:** limpia sin crasheo búsquedas de **Policía, Seguridad (AFI/Umeni), Tezcas (`T_13`), Bratva, Auntie Shu (`Boys`), 580s (`Ridaz`), Prime_Eight y Sons of Ragnarok (`Wolves`)**.
- **Guerra de Bandas corregida:** usa `RelationShips["Threat"]` (`4`), el valor real de `RelationShips.lua`.
- **Eliminadas opciones decorativas o bloqueos artificiales:** retirado el bloqueo de contraseña Admin en modo Solitario y sustituido el toggle no funcional de batería por **Desbloquear BotNet Máxima (`BatteryStartPack` + `BatteryUp1-3Pack`)**.

## [6.0.0] - 2026-12-25

### Añadido
- **`[0] Favoritos (Acceso Rápido 1 Clic)` (`menu/Favorites.lua`):** Guardar Partida, Quitar Policía, TP a la Mira, Reparar Coche, Limpiar Enemigos de Misión, Modo Foto Pro y Resetear Jugador arriba del todo.
- **Showroom 3D (Vista Previa en Vivo) + Clonador + Taller de Partes (`menu/Vehicle.lua`):**
  - **Vista Previa 3D antes de Spawnear:** muestra el coche real en 3D delante de Marcus antes de confirmar y subirte (categorizado en Deportivos, Muscle, Motos/Offroad, Policía, Barcos y Todos).
  - **Clonar Vehículo al que Apuntas (`cloneveh`):** copia exacta del coche en tu mira (`GetArchetypeHashByEntityId` + `SpawnEntityFromArchetypeHash`).
  - **Taller de Partes (`GetVehiclePartCount` / `SetVehiclePartPosition` / `SetVehiclePartRotation`):** elevar, bajar, adelantar, inclinar/abrir o desmontar partes individuales del chasis + botón de desbloquear 75+ pinturas oficiales + checkbox **Piloto Autónomo IA (ON/OFF)**.
- **Asistente de Misiones Infalible (`menu/Game.lua`):** secuencia completa en *Completar Misión Actual*, **Limpiar Zona de Misión (`cleanmission`)**, **Hackear / Abrir Puerta en Mira** y **Modo Pasar Misión Rápido (1 clic)**.
- **Modo Foto Pro en 1 Clic (`photomode`)** en `Character.lua`, **Escolta Invencible en Mira** en `EntityBrowser.lua` y **Guerra de Bandas** en `RealityBender.lua`.

## [5.6.0] - 2026-12-23

### Añadido
- **`player/OutfitManager.lua`:** Outfit Saver de 5 slots nombrables (`SaveSlot`, `LoadSlot`, `RenameSlot`), Model Tools avanzados (`ApplyModel`, `ApplyHumanConfig`, `ResetMarcus`, `GetCurrentModel`) y herramientas de Armario (`OpenWardrobeSafe`, `UnlockWardrobeAndRestrictions`).
- **Rediseño completo de `[8] Packs de Ropa (61)` (`menu/Packs.lua`):**
  - **61 packs y personajes reales verificados** organizados en **7 categorías** (*DedSec*, *Policia / Emergencias*, *Criminales*, *Celebrities*, *Especiales*, *DLC*, *Custom*) + buscador global instantáneo.
  - Incluye modelos reales de **Wrench (3 variantes)**, **Sitara**, **Josh**, **Horatio**, **T-Bone**, **Jordi Chin (WD1)**, **Lenni**, **Dusan Nemec**, **Jimmy Siska** y **Miranda**, además de los 47 Avatar Presets oficiales.

## [5.5.0] - 2026-12-23 (Experimental)

### Añadido
- **Nueva categoría `[11] Entity Master`** (`entity/EntityManager.lua` y `entity/EntityBrowser.lua`):
  - Spawn por Hash / Archetype delante, en la mira o en el jugador (`SpawnEntityFromArchetypeHash`).
  - Lista dinámica de entidades spawneadas con TP a entidad, Invencible ON/OFF, Congelar físicas (`SetPhysicsEnabled`), Vehículo Autónomo IA (`SetIsVehicleAutonomous`), Hacer que NPC te siga (`SendAICommand_FollowTarget`), Explotar y Borrado individual o total.
  - Inspeccionar entidad en la mira (imprime ID, Clase y Hash en consola `F1`).
  - Entity GC agresivo integrado (máx. 25 entidades).
- **Nueva categoría `[12] Reality Bender` + `AI Overlord`** (`powers/RealityBender.lua` y `powers/AIOverlord.lua`):
  - **Blackout Max** (`StartBlackoutV2` + `StartGlobalPowerGlitch`), Global Power Glitch, Restaurar Energía Total (`ForceElectricPowerOn`).
  - **Destruir Drones/Jumper/RC**, Limpiar Peatones en radio de 250 m, **Extreme Slow-Mo (`0.10x` / `0.20x`)** y **Tormenta Extrema + Terremoto**.
  - **AI Overlord:** Tag All Enemies, Force Vanish All Squads (`SquadForceVanishAll` + `FelonyForceVanishAll`), Clear Heat Total y órdenes masivas a enemigos cercanos (`follow`, `goto`, `shoot`, `flee`).
- **Modo Autónomo IA** añadido en `[6] Garaje DedSec -> DedSec Customs` + seguimiento automático de coches en `EntityManager`.
- **11 nuevos comandos `F1` Experimentales:** `clearents`, `glitch`, `blackoutmax`, `killdrones`, `slowmo`, `normaltime`, `tagall`, `vanish`, `clearheat`, `realgod` (Admin) y `ungod`.

## [5.3.1] - 2026-12-23

### Añadido
- **Herramientas Developer en consola `F1` (`commands/dev_dumper.lua`):**
  - `dumpfuncs`: vuelca todas las funciones de `_G`, `ScriptHook`, `UI` y `d3d` en `ScriptHook/data/wd2_functions_dump.txt`.
  - `dumpall`: genera 5 archivos completos con funciones, variables/tablas globales (`Globals.FREEROAM` de WD2E incluido), armas (`WeaponIDs`), vehículos (`VehicleArchetype`, `ItemCarHackingRewards`, `ItemYacht`), todos los `Item*`/objetos/ropa y mundo (`WeatherIDs`, `Fractions`, `Affiliation`, `TeleportSpots`).
  - `inspect <nombre>`: inspecciona cualquier tabla o variable global en vivo en consola (soporta rutas con puntos, ej. `inspect Globals.FREEROAM`).

## [5.3.0] - 2026-12-23

### Añadido
- **Barra de estado dinámica en el título principal (`BuildStatusString()`):** `DedSec v5.3.0 | G:1 A:1 B:1 W:0 V:1 Admin:1` actualizada en vivo.
- **Quick Save / Quick Load de 3 slots (`player/QuickSave.lua`):** funciones `QuickSave(slot)` / `QuickLoad(slot)` y comandos `F1` `qs <1-3>` y `ql <1-3>`.
- **Player Reset en 1 clic (`ResetPlayerSafe()`):** restaura todos los estados activos, cámara, HUD, minimapa, policía y velocidad mediante botón en `[1] Acciones Rápidas` o comando `resetplayer`.
- **Entity Garbage Collector (`CollectEntities` / `RunEntityGC`):** limpieza automática al superar 12 entidades spawneadas + botón en menú y comando `gc`.

## [5.2.0] - 2026-12-23

### Añadido
- **Sistema de Permisos Admin de sesión:** contraseña por defecto `"dedsec"`, `IsAdmin()`, `SetAdmin()`, `TryAdminLogin()`, `RequireAdmin()` y `AdminOnlyButton()`.
- **Utilidades compartidas (`menu/utils.lua`):** `SafeNotify` (máx. 42 chars), `AddBackButton`, `ToggleState`, `ApplyPreset`, `RequireAdmin` y `AdminOnlyButton`.
- **Presets rápidos en `[1] Acciones Rápidas`:** `Stealth Mode` (libre), `[ADMIN] DedSec Mode` y `[ADMIN] Chaos Mode` (DedSec + Blackout + TagAll).
- **Nuevos comandos `F1`:** `admin <password>`, `god <on/off>` (Admin), `repair`, `battery`, `clearpeds` (Admin), `wanted <0-5>` (Admin) y `status` actualizado con estado Admin.

### Mejorado
- **`StateWatcher.lua` optimizado:** throttle de `0.25s`, caché de `PlayerId` y `VehicleId`, detección de respawn, *dirty flags* y API pública (`SetState`, `GetState`, `GetAllStates`, `ToggleStateKey`).

## [5.1.0] - 2026-12-23

### Añadido
- **Poderes sobre el objetivo de la mira (`[2] Poderes DedSec`):** Explotar vehículo al que apuntas (`boom`), Subirse a distancia al vehículo al que apuntas (`enter`) y Reparar vehículo objetivo (`GetReticleHitEntity`).
- **Control de Mundo y Rendimiento (`[9] Mundo y Clima`):** Tráfico y Peatones ON/OFF (**Ciudad Vacía / +FPS**), **Timelapse Día/Noche**, **Tormenta de Arena (100 % / OFF)** y **Motion Blur ON/OFF**.
- **Gestión de Vehículos (`[6] Garaje DedSec`):** Seguimiento automático de vehículos spawneados + **Limpiar Vehículos Spawneados (`cleanvehs`)** y **Enderezar / Voltear Vehículo** en DedSec Customs.
- **Minimapa independiente (`[10] Personaje`):** Toggle **Mostrar Minimapa** (`SetMinimapVisibility`) separado del HUD completo.
- **7 nuevos comandos de consola `F1`:** `boom`, `enter`, `cleanvehs`, `traffic`, `minimap <on/off>`, `timelapse <on/off>` y `status` (14 comandos PRO en total).

## [5.0.0] - 2026-12-23

### Añadido
- **Nueva categoría `[2] Poderes DedSec`:** Apagón total de la ciudad (*Blackout*), Glitch Eléctrico Global, Marcar todos los enemigos cercanos (`TagAllEnemies`), Recargar BotNet + Munición + Granadas, Desvanecer escuadrones enemigos y Limpiar peatones cercanos.
- **Estados persistentes en `StateWatcher.lua`:** Modo Dios persistente tras reaparición, **BotNet (Batería) Infinita**, **Explosivos/Granadas Infinitas**, **Nunca Buscado (Sin Policía automático)**, **Vehículo Indestructible persistente** al cambiar de coche y **Auto-Reparación Continua**.
- **Guardar Partida Ahora (`SaveTheGame`)** directamente en `[1] Acciones Rápidas` y `[4] Misiones y Juego`.
- **3 Slots de Posiciones Guardadas** + coordenadas en vivo en el título de `[5] Teletransporte`.
- **Calles Mojadas (Reflejos After-Rain ON/OFF)** y **Restaurar Clima Dinámico** en `[9] Mundo y Clima`.
- **Desbloqueo de Barcos (Yacht Club), Garajes Raros y Mejoras de Hackeo (`ItemUpgrades`)** en `[3] Desbloqueos y Progreso`.
- **7 nuevos comandos de consola `F1` (`commands/dedsec_pro.lua`):** `save`, `blackout`, `clearpolice`, `ammo`, `tag`, `tpme` y `outfit <nombre>`.

### Mejorado
- Menú principal rediseñado y numerado (`[1]` a `[10]`) con descripciones cortas sin recortes.
- Eliminados 170+ líneas de código muerto en `Character.lua` y 5 módulos heredados sin uso.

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
