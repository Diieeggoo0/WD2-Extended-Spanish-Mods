# Guía de Uso — DedSec Trainer Pro v6.8

Manual completo para sacar el máximo partido a **DedSec Trainer Pro v6.8** y al **Launcher Pro v6.4** dentro de Watch Dogs 2.

---

## 1. Controles (Teclado completo y Teclado 60 %)

| Tecla | Función |
| :--- | :--- |
| **`F4`** | Abrir / cerrar el menú **DEDSEC TRAINER PRO** |
| **`Flecha Arriba` / `Flecha Abajo`** | Mover el cursor por las opciones |
| **`Enter`** | Activar opción o entrar en un submenú |
| **`<< Volver`** *(primera opción de cada submenú)* | Retroceder al menú anterior con `Enter` — **ideal para teclados 60 %** |
| **`Supr` (`Delete`)** o **`Numpad 0`** | Atajo rápido para retroceder al menú anterior |
| **`Tab`** *(en cualquier submenú)* | Abre la búsqueda rápida visual para filtrar opciones (pulsa `Backspace` para limpiar el filtro) |
| **`Backspace` (Borrar)** | Borra el texto en la barra de búsqueda |
| **`F1`** | Abre / cierra la consola de comandos de ScriptHook |

---

## 2. Guía de las 9 categorías

### 1. Acciones Rápidas
- **Modo Dios (Invencibilidad):** Activa/desactiva inmunidad al daño.
- **Munición Infinita:** Evita gastar balas al disparar.
- **Volar (Noclip):** Desplázate libremente por el mapa atravesando obstáculos.
- **Quitar Policía al Instante:** Cancela persecuciones y búsquedas policiales de forma segura (corregido sobre `Fractions["Police"]` sin crasheos).
- **Dinero y Seguidores:** Añade `+$100.000`, `+$1.000.000` o seguidores instantáneos con contador actualizado.

### 2. Desbloqueos y Progreso
- **Desbloquear 84 Vehículos (Coche a la Carta):** Desbloquea y compra directamente todos los vehículos compatibles en la app del móvil (`UnlockAndBuyCarOnDemand`).
- **Habilidades (Skill Tree) y Subir Nivel (Research Points):** Otorga seguidores suficientes para subir de nivel y recibir `+10/11` puntos de investigación automáticamente.
- **Cosméticos y Ropa:** Desbloquea pinturas de vehículos, skins de armas/RC, ropa de todas las tiendas, coleccionables, recompensas y emotes.

### 3. Misiones y Juego
- **Completar Misión Actual (`SucceedMission_v2`):** Marca la misión activa como completada.
- **Completar Carreras / Interacción:** Útil para actividades secundarias o pruebas atascadas.
- **Cargar Último Checkpoint / Abortar Misión / Game Over:** Control rápido del estado de misión.

### 4. Teletransporte (50+)
- **TP a donde apuntas (Mira):** Apunta con la cámara o arma hacia un edificio, calle o tejado y pulsa esta opción para teletransportarte al punto exacto (`GetReticleHitLocation`).
- **Guardar / Cargar Posición:** Guarda tus coordenadas actuales y vuelve a ellas cuando quieras.
- **Interiores Secretos (30+):** Carga automáticamente la capa LMA del interior (Oficinas Nudle, Blume, HQ DedSec, bunker, etc.) antes de moverte para que el suelo no desaparezca.
- **San Francisco (20+):** Puntos emblemáticos con buscador instantáneo.

### 5. Garaje DedSec
- **Generar Vehículo (Spawner):** Busca cualquier coche, moto, camión o barco por nombre.
- **DedSec Customs:** Repara el vehículo actual, activa coche indestructible, personaliza la matrícula, controla motor/sirena/luces/alarma, aplica freno en seco o hazlo explotar.

### 6. Armería DedSec
- Recarga completa, acceso rápido a armas especiales, silenciadas y DLC (*SpecOps*, *Biometric*, *Cyberpunk*, *Doradas*, *Taser*) y buscador completo por categorías.

### 7. Packs de Ropa y Modelos (61)
- **61 Packs en 7 Categorías + Buscador Global:** Equipa en 1 clic a Wrench (3 variantes), Sitara, Josh, Horatio, T-Bone, Jordi Chin, Dusan, Jimmy Siska, Policía SFPD, Bombero, BlackOps, Aiden Pearce WD1, Shuffler, Neon y más.
- **Outfit Saver (5 Slots):** Guarda tu modelo actual con nombre personalizado y cárgalo al instante.
- **Model Tools y Armario:** Aplica modelos por string directo, `HumanConfig`, resetea a Marcus, abre el armario donde estés y desbloquea toda la ropa sin restricciones.

### 8. Mundo y Clima
- Cambia la hora del día (con reloj en vivo en el título), ajusta la velocidad del tiempo (`0.25x` cámara lenta hasta `2.0x`), cambia el clima con buscador, manipula todos los semáforos o activa/desactiva el sistema policial.

### 9. Personaje, Gadgets y Cámara
- **Cámara Libre (FreeCam)**, **Ocultar/Mostrar HUD** (ideal para capturas de pantalla), cambiar modelo por NPCs del juego, ajustar facciones y gestionar Dron / Jumper RC.

---

## 3. Cómo guardar tu partida en Watch Dogs 2

Watch Dogs 2 utiliza **guardado automático (autosave)**; no existe un botón manual de "Guardar". Para forzar un guardado inmediato tras desbloquear coches, dinero o ropa:
1. Abre el teléfono (`Tab` / `Botón central`) → **Mapa** → realiza un **Viaje Rápido** a cualquier tienda o Hackerspace, **o**
2. Entra en un armario y cambia cualquier prenda.
3. Espera a que termine de girar el icono de guardado en la esquina de la pantalla antes de cerrar el juego.

---

## 4. Comandos útiles de la Consola (`F1`)

Pulsa `F1` dentro del juego para escribir comandos directamente:
- `save` — Guarda la partida al instante (`SaveTheGame`).
- `blackout` — Lanza un apagón total en San Francisco.
- `clearpolice` — Quita la policía y el nivel de búsqueda al instante.
- `ammo` — Rellena munición, batería BotNet y explosivos al 100 %.
- `tag` — Marca a todos los enemigos cercanos a través de paredes.
- `tpme` — Teletransporta al punto exacto donde apuntas con la mira.
- `outfit <nombre>` — Equipa un pack de ropa en 1 segundo (ej: `outfit policia`, `outfit aiden`, `outfit neon`).
- `tp <lugar>` — Teletransporte inteligente por nombre entre concesionarios, lugares de SF e interiores (ej. `tp alcatraz`, `tp auto`, `tp golden`, `tp nudle`).
- `camreset` — Restaura la cámara detrás de Marcus tras usar una Cámara Cinematográfica.
- `photomode` — Activa/desactiva Modo Foto Pro (FreeCam + Sin HUD + Minimapa OFF + SlowMo 0.05x + Calles Mojadas).
- `cloneveh` — Clona delante de ti el vehículo exacto al que apuntas con la mira.
- `cleanmission` — Limpia enemigos y policía de la zona de misión actual.
- `blackoutmax` / `glitch` — Lanza BlackoutV2 + Global Power Glitch o solo Glitch Eléctrico Global.
- `clearents` / `killdrones` — Ejecuta Entity GC total o destruye Drones, Jumper y RC activos.
- `slowmo` / `normaltime` — Activa Extreme Slow-Mo (`0.15x`) o restaura tiempo normal (`1.0x`).
- `tagall` / `vanish` / `clearheat` — Marca enemigos, desvanece escuadrones o elimina toda búsqueda policial.
- `realgod` / `ungod` — *(Admin)* Activa o desactiva invencibilidad real persistente.
- `dumpfuncs` — *(Dev)* Vuelca todas las funciones Lua disponibles en `ScriptHook/data/wd2_functions_dump.txt`.
- `dumpall` — *(Dev)* Genera 5 archivos completos con funciones, variables globales, `Globals.FREEROAM`, armas, vehículos, objetos/items y mundo.
- `inspect <tabla>` — *(Dev)* Inspecciona en vivo cualquier tabla o variable global (ej. `inspect Globals.FREEROAM`, `inspect WeaponIDs`).
- `qs <1-3>` / `ql <1-3>` — Guarda o carga tu posición rápida en los slots 1 a 3 (`qs 1`, `ql 1`).
- `resetplayer` — Restaura al jugador a estado normal en 1 clic (estados, cámara, HUD, policía y velocidad).
- `gc` — Ejecuta el Garbage Collector de entidades spawneadas (+FPS).
- `god <on/off>` — Activa o desactiva Modo Dios persistente.
- `repair` — Repara tu vehículo actual al 100 %.
- `battery` — Intenta recargar batería BotNet.
- `clearpeds` — Elimina peatones cercanos en un radio de 80 m.
- `wanted <0-5>` — Ajusta el nivel de policía (`0` limpia Policía, Seguridad y Bandas).
- `boom` — Explota el vehículo al que apuntas con la mira.
- `enter` — Te sube a distancia al vehículo al que apuntas con la mira.
- `cleanvehs` — Elimina todos los vehículos spawneados por el trainer (+FPS).
- `traffic` — Activa/desactiva tráfico y peatones (modo Ciudad Vacía).
- `minimap <on/off>` — Oculta o muestra solo el minimapa.
- `timelapse <on/off>` — Activa o detiene el ciclo día/noche acelerado.
- `status` — Muestra en consola `F1` un resumen completo de estados, posición y hora.
- `reloadall` — Recarga todos los scripts Lua sin reiniciar el juego.
- `god on` / `god off` — Activa o desactiva Modo Dios.
- `cash 500000` — Añade dinero al bolsillo.
- `spawn <nombre>` — Genera un vehículo.
- `time <hora> <minuto>` — Cambia la hora del mundo.
- `timescale 0.5` — Activa cámara lenta (`1.0` para normal).
- `hud off` / `hud on` — Oculta o muestra el HUD.
- `help` — Muestra la lista completa de comandos disponibles.

---

## 5. Cambiar entre Solitario (Mods) y Online (Normal)

1. **Cierra siempre Watch Dogs 2** antes de cambiar de modo.
2. Abre **`Watch_Dogs_2_Launcher.bat`** en tu Escritorio.
3. Elige **`[1] Modo NORMAL`** cuando vayas a jugar Online (desactiva ScriptHook y retira los `patch3` de mods).
4. Elige **`[2]`**, **`[3]`** o **`[4]`** cuando quieras jugar en **Solitario** con mods (`-eac_launcher`).
