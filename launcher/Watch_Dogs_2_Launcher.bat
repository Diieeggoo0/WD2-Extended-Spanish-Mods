@echo off
chcp 65001 >nul
title Watch Dogs 2 - Launcher Selector (Normal / WD2 Extended Español + Mods)
setlocal EnableDelayedExpansion

rem ============================================================================
rem  Watch Dogs 2 - Selector de Modo Seguro (Online / WD2E Español + Mods)
rem  Repositorio: https://github.com/Diieeggoo0/watch-dogs-2-extended-spanish-trainer-mods
rem  Licencia: MIT (Solo uso offline en modo Solitario con -eac_launcher)
rem ============================================================================

set "GAME_DIR=__GAME_DIR__"
set "GAME_BIN=%GAME_DIR%\bin"
set "DATA_DIR=%GAME_DIR%\data_win64"
set "MODS_DIR=%DATA_DIR%\mods"
set "ACTIVE_MARKER=%DATA_DIR%\.active_mod"

if not exist "%GAME_BIN%\WatchDogs2.exe" (
    echo [ERROR] No se encontro WatchDogs2.exe en:
    echo %GAME_BIN%
    echo Vuelve a ejecutar Install_DedSec_Trainer.bat para regenerar este launcher.
    pause
    exit /b 1
)

:MENU
cls
if exist "%GAME_BIN%\dinput8.dll" (set "SH_STATE=ACTIVO") else (set "SH_STATE=DESACTIVADO")
if exist "%GAME_BIN%\ScriptHook\data\vfs\languages\main_spanish.loc" (set "ES_STATE=INSTALADO") else (set "ES_STATE=NO DETECTADO")
if exist "%MODS_DIR%\wd2_extended\patch3.dat" (set "WD2E_AVAIL=OK") else (set "WD2E_AVAIL=Falta patch3")
if exist "%ACTIVE_MARKER%" (
    set /p "CUR_MOD="<"%ACTIVE_MARKER%"
    if /I "!CUR_MOD!"=="wd2_extended" set "WD2E_AVAIL=ACTIVO"
) else (
    set "CUR_MOD=Ninguno (Vanilla)"
)

echo ====================================================================
echo         WATCH DOGS 2 - LAUNCHER SELECTOR (WD2E ESPANOL + MODS)
echo ====================================================================
echo  ScriptHook (DedSec Trainer F4) : !SH_STATE!
echo  Traduccion Espanol (VFS)       : !ES_STATE!
echo  Mod patch3 activo              : !CUR_MOD!
echo ====================================================================
echo.
echo   [1] Modo NORMAL (Online / Vanilla / Sin Mods ni ScriptHook)
echo   [2] Modo SOLITARIO: WATCH_DOGS 2 Extended (Espanol) + Trainer [!WD2E_AVAIL!]
echo   [3] Modo SOLITARIO: Mod Extra (data_win64\mods\extra_mod) + Trainer
echo   [4] Modo SOLITARIO: Solo ScriptHook + DedSec Trainer Pro (Sin patch3)
echo   [5] Abrir carpeta de Mods (data_win64\mods)
echo   [6] Salir
echo.
set /p "OP=Elige una opcion (1-6): "

if "%OP%"=="1" goto MODE_NORMAL
if "%OP%"=="2" goto MODE_WD2E
if "%OP%"=="3" goto MODE_EXTRA
if "%OP%"=="4" goto MODE_SH_ONLY
if "%OP%"=="5" goto OPEN_MODS
if "%OP%"=="6" exit /b 0
goto MENU

:CHECK_RUNNING
tasklist /FI "IMAGENAME eq WatchDogs2.exe" 2>nul | find /I "WatchDogs2.exe" >nul
if not errorlevel 1 (
    echo.
    echo [AVISO] WatchDogs2.exe esta abierto ahora mismo.
    echo Cierra el juego completamente antes de cambiar de modo o mods.
    echo.
    pause
    exit /b 1
)
exit /b 0

:UNLOAD_ACTIVE_MOD
if not exist "%ACTIVE_MARKER%" exit /b 0
set /p "OLD_MOD="<"%ACTIVE_MARKER%"
if not defined OLD_MOD (
    del /f /q "%ACTIVE_MARKER%" >nul 2>&1
    exit /b 0
)
if not exist "%MODS_DIR%\%OLD_MOD%" mkdir "%MODS_DIR%\%OLD_MOD%" >nul 2>&1
if exist "%DATA_DIR%\patch3.dat" move /Y "%DATA_DIR%\patch3.dat" "%MODS_DIR%\%OLD_MOD%\patch3.dat" >nul
if exist "%DATA_DIR%\patch3.fat" move /Y "%DATA_DIR%\patch3.fat" "%MODS_DIR%\%OLD_MOD%\patch3.fat" >nul
del /f /q "%ACTIVE_MARKER%" >nul 2>&1
exit /b 0

:LOAD_MOD
set "TARGET_MOD=%~1"
if not exist "%MODS_DIR%\%TARGET_MOD%\patch3.dat" (
    echo.
    echo [ERROR] No se encontro patch3.dat en:
    echo %MODS_DIR%\%TARGET_MOD%\
    echo Copia ahi los archivos patch3.dat y patch3.fat del mod y reintenta.
    echo.
    pause
    exit /b 1
)
if exist "%DATA_DIR%\patch3.dat" (
    if not exist "%MODS_DIR%\vanilla_backup" mkdir "%MODS_DIR%\vanilla_backup" >nul 2>&1
    move /Y "%DATA_DIR%\patch3.dat" "%MODS_DIR%\vanilla_backup\patch3.dat" >nul
    if exist "%DATA_DIR%\patch3.fat" move /Y "%DATA_DIR%\patch3.fat" "%MODS_DIR%\vanilla_backup\patch3.fat" >nul
)
move /Y "%MODS_DIR%\%TARGET_MOD%\patch3.dat" "%DATA_DIR%\patch3.dat" >nul
if exist "%MODS_DIR%\%TARGET_MOD%\patch3.fat" move /Y "%MODS_DIR%\%TARGET_MOD%\patch3.fat" "%DATA_DIR%\patch3.fat" >nul
echo %TARGET_MOD%> "%ACTIVE_MARKER%"
exit /b 0

:ENABLE_SH
if exist "%GAME_BIN%\dinput8.dll.off" (
    ren "%GAME_BIN%\dinput8.dll.off" "dinput8.dll" >nul 2>&1
)
exit /b 0

:DISABLE_SH
if exist "%GAME_BIN%\dinput8.dll" (
    ren "%GAME_BIN%\dinput8.dll" "dinput8.dll.off" >nul 2>&1
)
exit /b 0

:MODE_NORMAL
call :CHECK_RUNNING
if errorlevel 1 goto MENU
call :UNLOAD_ACTIVE_MOD
call :DISABLE_SH
if exist "%MODS_DIR%\vanilla_backup\patch3.dat" (
    move /Y "%MODS_DIR%\vanilla_backup\patch3.dat" "%DATA_DIR%\patch3.dat" >nul
    if exist "%MODS_DIR%\vanilla_backup\patch3.fat" move /Y "%MODS_DIR%\vanilla_backup\patch3.fat" "%DATA_DIR%\patch3.fat" >nul
)
echo.
echo [OK] Modo Normal (Online / Sin Mods) listo. Iniciando Watch Dogs 2...
start "" /D "%GAME_BIN%" "%GAME_BIN%\WatchDogs2.exe"
timeout /t 2 >nul
exit /b 0

:MODE_WD2E
call :CHECK_RUNNING
if errorlevel 1 goto MENU
if /I not "%CUR_MOD%"=="wd2_extended" (
    call :UNLOAD_ACTIVE_MOD
    call :LOAD_MOD "wd2_extended"
    if errorlevel 1 goto MENU
)
call :ENABLE_SH
echo.
echo [OK] Iniciando Watch Dogs 2 Extended (Espanol) + DedSec Trainer Pro (F4)...
start "" /D "%GAME_BIN%" "%GAME_BIN%\WatchDogs2.exe" -eac_launcher
timeout /t 2 >nul
exit /b 0

:MODE_EXTRA
call :CHECK_RUNNING
if errorlevel 1 goto MENU
if /I not "%CUR_MOD%"=="extra_mod" (
    call :UNLOAD_ACTIVE_MOD
    call :LOAD_MOD "extra_mod"
    if errorlevel 1 goto MENU
)
call :ENABLE_SH
echo.
echo [OK] Iniciando Mod Extra + DedSec Trainer Pro (F4)...
start "" /D "%GAME_BIN%" "%GAME_BIN%\WatchDogs2.exe" -eac_launcher
timeout /t 2 >nul
exit /b 0

:MODE_SH_ONLY
call :CHECK_RUNNING
if errorlevel 1 goto MENU
call :UNLOAD_ACTIVE_MOD
call :ENABLE_SH
echo.
echo [OK] Iniciando Solo ScriptHook + DedSec Trainer Pro (F4)...
start "" /D "%GAME_BIN%" "%GAME_BIN%\WatchDogs2.exe" -eac_launcher
timeout /t 2 >nul
exit /b 0

:OPEN_MODS
if not exist "%MODS_DIR%\wd2_extended" mkdir "%MODS_DIR%\wd2_extended" >nul 2>&1
if not exist "%MODS_DIR%\extra_mod" mkdir "%MODS_DIR%\extra_mod" >nul 2>&1
explorer "%MODS_DIR%"
goto MENU
