@echo off
chcp 65001 >nul
title Syntex Labs - DedSec Trainer Pro v7.7 + WD2 Extended Espanol - Instalador
setlocal EnableDelayedExpansion

rem ============================================================================
rem  Syntex Labs - DedSec Trainer Pro v7.7 + WATCH_DOGS 2 Extended Espanol & Mods
rem  Instalador oficial paso a paso (Solo modo Solitario / -eac_launcher)
rem  Autor: Syntex Labs / Diieeggoo0 (https://github.com/Diieeggoo0)
rem ============================================================================

set "SCRIPT_DIR=%~dp0"
set "TRAINER_SRC=%SCRIPT_DIR%trainer"
set "LAUNCHER_TPL=%SCRIPT_DIR%launcher\Watch_Dogs_2_Launcher.bat"

if not exist "%TRAINER_SRC%\main.lua" (
    echo [ERROR] No se encontro la carpeta "trainer\" junto a este instalador.
    echo Extrae todo el repositorio completo antes de ejecutar este archivo.
    pause
    exit /b 1
)

tasklist /FI "IMAGENAME eq WatchDogs2.exe" 2>nul | find /I "WatchDogs2.exe" >nul
if not errorlevel 1 (
    echo [ERROR] WatchDogs2.exe esta en ejecucion.
    echo Cierra el juego completamente antes de instalar mods.
    pause
    exit /b 1
)

:STEP1_DETECT
cls
echo ====================================================================
echo     SYNTEX LABS - DEDSEC TRAINER PRO v7.6 + WD2 EXTENDED ESPANOL
echo                   INSTALADOR PASO A PASO (PC)
echo ====================================================================
echo.
echo [PASO 1/5] Buscando tu instalacion de Watch Dogs 2...
echo.

set "GAME_DIR="
for %%P in (
    "C:\Program Files (x86)\Ubisoft\Ubisoft Game Launcher\games\WATCH_DOGS2"
    "C:\Program Files (x86)\Steam\steamapps\common\WATCH_DOGS2"
    "C:\Program Files\Epic Games\WATCH_DOGS2"
    "D:\Games\WATCH_DOGS2"
    "D:\Juegos\WATCH_DOGS2"
    "D:\[Juegos]\WATCH_DOGS2"
    "E:\Games\WATCH_DOGS2"
    "E:\Juegos\WATCH_DOGS2"
) do (
    if exist "%%~P\bin\WatchDogs2.exe" (
        set "GAME_DIR=%%~P"
        goto FOUND_GAME
    )
)

:ASK_PATH
echo No se encontro Watch Dogs 2 en las rutas comunes.
echo Escribe o arrastra aqui la carpeta principal de WATCH_DOGS2
echo (Ejemplo: D:\Juegos\WATCH_DOGS2)
echo.
set /p "GAME_DIR=Ruta del juego: "
set "GAME_DIR=%GAME_DIR:"=%"
if not exist "%GAME_DIR%\bin\WatchDogs2.exe" (
    echo.
    echo [ERROR] No se encontro bin\WatchDogs2.exe dentro de:
    echo %GAME_DIR%
    echo.
    pause
    goto ASK_PATH
)

:FOUND_GAME
set "GAME_BIN=%GAME_DIR%\bin"
set "SH_DIR=%GAME_BIN%\ScriptHook"
set "DATA_DIR=%GAME_DIR%\data_win64"
set "MODS_DIR=%DATA_DIR%\mods"
set "VFS_LANG=%SH_DIR%\data\vfs\languages"

echo [OK] Juego detectado en: %GAME_DIR%
echo.
echo ====================================================================
echo [PASO 2/5] Comprobando Nomad ScriptHook r185...
echo ====================================================================
echo.

if not exist "%SH_DIR%\core.dll" (
    echo [AVISO] Nomad ScriptHook r185 NO esta instalado todavia en:
    echo %GAME_BIN%
    echo.
    echo Sigue estos 3 pasos (ver docs\INSTALL_GUIDE.md):
    echo  1. Descarga "Nomad ScriptHook r185" desde su pagina oficial.
    echo  2. Extrae "dinput8.dll" y la carpeta "ScriptHook" dentro de:
    echo     %GAME_BIN%
    echo  3. Vuelve a ejecutar este instalador.
    echo.
    pause
    exit /b 1
)
echo [OK] Nomad ScriptHook detectado correctamente.
echo.

echo ====================================================================
echo [PASO 3/5] Instalando DedSec Trainer Pro v6.5...
echo ====================================================================
echo.

if exist "%SH_DIR%\data\scripts\trainer" (
    if not exist "%SH_DIR%\data\trainer_backup" (
        echo Creando copia de seguridad del trainer original...
        xcopy "%SH_DIR%\data\scripts\trainer" "%SH_DIR%\data\trainer_backup\" /E /I /Y /Q >nul
    )
)

if exist "%SH_DIR%\data\scripts\teleporter" (
    if not exist "%SH_DIR%\data\teleporter_backup" (
        move "%SH_DIR%\data\scripts\teleporter" "%SH_DIR%\data\teleporter_backup" >nul 2>&1
    )
)

echo Copiando scripts de DedSec Trainer Pro v6.5...
xcopy "%TRAINER_SRC%" "%SH_DIR%\data\scripts\trainer\" /E /I /Y /Q >nul
if errorlevel 1 (
    echo [ERROR] No se pudieron copiar los archivos. Ejecuta como Administrador.
    pause
    exit /b 1
)

if exist "%SH_DIR%\data\config.json" (
    powershell -NoProfile -Command "$p='%SH_DIR%\data\config.json'; $t=[System.IO.File]::ReadAllText($p).Replace('\"enableAutoRefresh\": true','\"enableAutoRefresh\": false'); [System.IO.File]::WriteAllText($p,$t,(New-Object System.Text.UTF8Encoding $false))" >nul 2>&1
)
echo [OK] DedSec Trainer Pro v6.5 instalado y optimizado (enableAutoRefresh=false).
rem Comprobar Ubisoft Connect Overlay (causa habitual de crashes con ScriptHook)
set "UBI_CFG=%LOCALAPPDATA%\Ubisoft Game Launcher\settings.yaml"
if exist "%UBI_CFG%" (
    findstr /I /C:"overlay.enabled: true" "%UBI_CFG%" >nul 2>&1
    if not errorlevel 1 (
        echo.
        echo [AVISO] Se detecto Ubisoft Connect Overlay ACTIVADO (puede causar crashes al iniciar).
        set /p "FIX_OV=Quieres desactivar Ubisoft Overlay automaticamente? (S/N): "
        if /I "!FIX_OV!"=="S" (
            powershell -NoProfile -Command "$p='%UBI_CFG%'; $t=[System.IO.File]::ReadAllText($p).Replace('overlay.enabled: true','overlay.enabled: false'); [System.IO.File]::WriteAllText($p,$t,(New-Object System.Text.UTF8Encoding $false))"
            echo [OK] Ubisoft Connect Overlay desactivado correctamente.
        )
    )
)
echo.

echo ====================================================================
echo [PASO 4/5] Configurar WATCH_DOGS 2 Extended (WD2E) + Espanol (VFS)
echo ====================================================================
echo.
if not exist "%MODS_DIR%\wd2_extended" mkdir "%MODS_DIR%\wd2_extended" >nul 2>&1
if not exist "%MODS_DIR%\extra_mod" mkdir "%MODS_DIR%\extra_mod" >nul 2>&1
if not exist "%VFS_LANG%" mkdir "%VFS_LANG%" >nul 2>&1

echo Carpetas preparadas:
echo  - WD2 Extended : %MODS_DIR%\wd2_extended\
echo  - Mod Extra    : %MODS_DIR%\extra_mod\
echo  - Idioma VFS   : %VFS_LANG%\
echo.

set /p "IMP_ES=Tienes el ZIP de traduccion SlimeSpanish descargado? (S/N): "
if /I "%IMP_ES%"=="S" (
    echo Arrastra aqui el archivo SlimeSpanish*.zip y pulsa Enter:
    set /p "ES_ZIP=Archivo ZIP: "
    set "ES_ZIP=!ES_ZIP:"=!"
    if exist "!ES_ZIP!" (
        echo Extrayendo archivos .loc al VFS de ScriptHook...
        powershell -NoProfile -Command "Add-Type -AssemblyName System.IO.Compression.FileSystem; $tmp = Join-Path $env:TEMP ('wd2_es_' + [guid]::NewGuid().ToString('N')); [System.IO.Compression.ZipFile]::ExtractToDirectory('!ES_ZIP!', $tmp); Get-ChildItem -LiteralPath $tmp -Recurse -Filter '*.loc' | ForEach-Object { Copy-Item -LiteralPath $_.FullName -Destination '%VFS_LANG%' -Force }; $es = Join-Path '%VFS_LANG%' 'main_spanish.loc'; if (Test-Path -LiteralPath $es) { Copy-Item -LiteralPath $es -Destination (Join-Path '%VFS_LANG%' 'main_english.loc') -Force }; Remove-Item -LiteralPath $tmp -Recurse -Force"
        if exist "%VFS_LANG%\main_spanish.loc" (
            echo [OK] Traduccion al espanol instalada en VFS (main_spanish.loc + main_english.loc).
        ) else (
            echo [AVISO] No se encontro main_spanish.loc dentro del ZIP. Revisa docs\INSTALL_GUIDE.md.
        )
    ) else (
        echo [AVISO] Archivo no encontrado. Puedes instalarlo luego siguiendo docs\INSTALL_GUIDE.md.
    )
)

echo.
set /p "IMP_WD2E=Tienes el ZIP de WATCH_DOGS 2 Extended (WD2E) descargado? (S/N): "
if /I "%IMP_WD2E%"=="S" (
    echo Arrastra aqui el archivo WD2E*.zip y pulsa Enter:
    set /p "WD2E_ZIP=Archivo ZIP: "
    set "WD2E_ZIP=!WD2E_ZIP:"=!"
    if exist "!WD2E_ZIP!" (
        echo Extrayendo patch3 de WD2E en data_win64\mods\wd2_extended\...
        powershell -NoProfile -Command "Add-Type -AssemblyName System.IO.Compression.FileSystem; $tmp = Join-Path $env:TEMP ('wd2_ext_' + [guid]::NewGuid().ToString('N')); [System.IO.Compression.ZipFile]::ExtractToDirectory('!WD2E_ZIP!', $tmp); Get-ChildItem -LiteralPath $tmp -Recurse -Include 'patch3.dat','patch3.fat' | ForEach-Object { Copy-Item -LiteralPath $_.FullName -Destination '%MODS_DIR%\wd2_extended' -Force }; Get-ChildItem -LiteralPath $tmp -Recurse -Include 'WD2E_*.txt' | ForEach-Object { Copy-Item -LiteralPath $_.FullName -Destination '%GAME_DIR%' -Force }; Remove-Item -LiteralPath $tmp -Recurse -Force"
        if exist "%MODS_DIR%\wd2_extended\patch3.dat" (
            echo [OK] WATCH_DOGS 2 Extended listo en data_win64\mods\wd2_extended\.
        ) else (
            echo [AVISO] No se encontro patch3.dat en el ZIP. Revisa docs\INSTALL_GUIDE.md.
        )
    ) else (
        echo [AVISO] Archivo no encontrado. Puedes copiar patch3.dat y patch3.fat manualmente luego.
    )
)

echo.
echo ====================================================================
echo [PASO 5/5] Crear Launcher Selector en el Escritorio
echo ====================================================================
echo.
set /p "MK_LAUNCHER=Quieres crear Watch_Dogs_2_Launcher.bat en tu Escritorio? (S/N): "
if /I not "%MK_LAUNCHER%"=="S" goto FINISH

for /f "usebackq delims=" %%D in (`powershell -NoProfile -Command "[Environment]::GetFolderPath('Desktop')"`) do set "DESKTOP=%%D"
set "LAUNCHER_FILE=%DESKTOP%\Watch_Dogs_2_Launcher.bat"

if exist "%LAUNCHER_TPL%" (
    powershell -NoProfile -Command "$c = [System.IO.File]::ReadAllText('%LAUNCHER_TPL%'); $c = $c.Replace('__GAME_DIR__', '%GAME_DIR%'); [System.IO.File]::WriteAllText('%LAUNCHER_FILE%', $c, (New-Object System.Text.UTF8Encoding $false))"
    echo [OK] Launcher creado en: %LAUNCHER_FILE%
) else (
    echo [AVISO] No se encontro la plantilla launcher\Watch_Dogs_2_Launcher.bat.
)

:FINISH
echo.
echo ====================================================================
echo  INSTALACION COMPLETADA CON EXITO!
echo ====================================================================
echo  1. Abre Watch_Dogs_2_Launcher.bat desde tu Escritorio.
echo  2. Elige [2] Solitario: WD2 Extended (Espanol) + Trainer.
echo  3. Dentro del juego pulsa F4 para abrir DEDSEC TRAINER PRO.
echo  4. Para jugar Online sin riesgo, usa siempre la opcion [1] Normal.
echo ====================================================================
echo.
pause
exit /b 0
