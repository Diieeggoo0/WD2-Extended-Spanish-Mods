# Guía de Contribución

¡Gracias por tu interés en mejorar **WATCH_DOGS 2 Extended (Español) + DedSec Trainer Pro**!

## Reglas básicas

1. **Solo código abierto y sin binarios:** Nunca subas archivos `.dll`, `.exe`, `.dat`, `.fat`, `.loc` ni contenido protegido por derechos de autor de Ubisoft o de terceros.
2. **Solo modo Solitario (Offline):** No se aceptarán Pull Requests orientadas a multijugador, evasión de Easy Anti-Cheat o funciones abusivas.
3. **Compatibilidad con `UI.SimpleMenu`:**
   - Usa caracteres ASCII limpios en los títulos y textos del menú Lua para evitar símbolos corruptos (`??`) en el renderizador nativo de ScriptHook.
   - Añade siempre el botón `<< Volver` al inicio de cualquier submenú nuevo (`AddBackButton`) para mantener la compatibilidad con teclados 60 %.
   - Mantén las descripciones cortas para que no se recorten en el pie del menú.

## Flujo de trabajo

1. Haz un **Fork** del repositorio.
2. Crea una rama descriptiva (`feat/nueva-funcion` o `fix/correccion-menu`).
3. Prueba tus cambios dentro del juego en modo Solitario (`-eac_launcher`) usando `reloadall` en la consola `F1`.
4. Envía un **Pull Request** usando Conventional Commits (`feat:`, `fix:`, `docs:`, `refactor:`).
