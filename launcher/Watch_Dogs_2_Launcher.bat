@echo off
chcp 65001 >nul
title Watch Dogs 2 - Launcher Pro v6.4 (Normal / WD2E Espanol / Mods / Doctor / Update)
setlocal EnableDelayedExpansion

rem ============================================================================
rem  Watch Dogs 2 - Launcher Pro v6.4 (Online / WD2E Espanol + Mods + Doctor)
rem  Repositorio: https://github.com/Diieeggoo0/WD2-Extended-Spanish-Mods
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
echo       WATCH DOGS 2 - LAUNCHER PRO v6.4 (WD2E ESPANOL + MODS)
echo ====================================================================
echo  ScriptHook (DedSec Trainer F4) : !SH_STATE!
echo  Traduccion Espanol (VFS)       : !ES_STATE!
echo  Mod patch3 activo              : !CUR_MOD!
echo ====================================================================
echo.
echo   [1] Modo NORMAL (Online / Vanilla / Sin Mods ni ScriptHook)
echo   [2] Modo SOLITARIO: WATCH_DOGS 2 Extended (Espanol) + Trainer [!WD2E_AVAIL!]
echo   [3] Modo SOLITARIO: Elegir Cualquier Mod patch3 (data_win64\mods)
echo   [4] Modo SOLITARIO: Solo ScriptHook + DedSec Trainer Pro (Sin patch3)
echo   [5] Hacer Backup de Partida Guardada (Mis Documentos\WD2_Save_Backups)
echo   [6] Actualizar DedSec Trainer Pro desde GitHub (Con Backup Auto)
echo   [7] Editor Visual de WD2E_Config.txt (1ra Persona, Focus, Reputacion...)
echo   [8] Diagnostico "Doctor" (Verificar Salud + Arreglar Overlay Ubisoft)
echo   [9] Abrir carpeta de Mods (data_win64\mods)
echo   [0] Salir
echo.
set /p "OP=Elige una opcion (0-9): "

if "%OP%"=="1" goto MODE_NORMAL
if "%OP%"=="2" goto MODE_WD2E
if "%OP%"=="3" goto MODE_PICK_MOD
if "%OP%"=="4" goto MODE_SH_ONLY
if "%OP%"=="5" goto BACKUP_SAVES
if "%OP%"=="6" goto AUTO_UPDATE
if "%OP%"=="7" goto WD2E_EDITOR
if "%OP%"=="8" goto HEALTH_DOCTOR
if "%OP%"=="9" goto OPEN_MODS
if "%OP%"=="0" exit /b 0
goto MENU

:CHECK_RUNNING
tasklist /FI "IMAGENAME eq WatchDogs2.exe" 2>nul | find /I "WatchDogs2.exe" >nul
if not errorlevel 1 (
    echo.
    echo [AVISO] WatchDogs2.exe esta abierto ahora mismo.
    echo Cierra el juego completamente antes de cambiar de modo o actualizar.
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
if exist "%GAME_BIN%\dinput8.dll.off" ren "%GAME_BIN%\dinput8.dll.off" "dinput8.dll" >nul 2>&1
exit /b 0

:DISABLE_SH
if exist "%GAME_BIN%\dinput8.dll" ren "%GAME_BIN%\dinput8.dll" "dinput8.dll.off" >nul 2>&1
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
echo [OK] Iniciando Watch Dogs 2 Extended (Espanol) + DedSec Trainer Pro (F4)...
start "" /D "%GAME_BIN%" "%GAME_BIN%\WatchDogs2.exe" -eac_launcher
timeout /t 2 >nul
exit /b 0

:MODE_PICK_MOD
call :CHECK_RUNNING
if errorlevel 1 goto MENU
cls
echo ====================================================================
echo         GESTOR DINAMICO DE MODS patch3 (data_win64\mods)
echo ====================================================================
set "IDX=0"
for /D %%D in ("%MODS_DIR%\*") do (
    if /I not "%%~nxD"=="vanilla_backup" (
        set /a IDX+=1
        set "MOD_!IDX!=%%~nxD"
        echo   [!IDX!] %%~nxD
    )
)
if "!IDX!"=="0" (
    echo No hay carpetas de mods en %MODS_DIR%
    pause
    goto MENU
)
echo   [0] Volver
echo.
set /p "MSEL=Elige numero de mod: "
if "%MSEL%"=="0" goto MENU
set "CHOSEN=!MOD_%MSEL%!"
if not defined CHOSEN goto MODE_PICK_MOD
if /I not "%CUR_MOD%"=="%CHOSEN%" (
    call :UNLOAD_ACTIVE_MOD
    call :LOAD_MOD "%CHOSEN%"
    if errorlevel 1 goto MENU
)
call :ENABLE_SH
echo [OK] Iniciando %CHOSEN% + DedSec Trainer Pro (F4)...
start "" /D "%GAME_BIN%" "%GAME_BIN%\WatchDogs2.exe" -eac_launcher
timeout /t 2 >nul
exit /b 0

:MODE_SH_ONLY
call :CHECK_RUNNING
if errorlevel 1 goto MENU
call :UNLOAD_ACTIVE_MOD
call :ENABLE_SH
echo [OK] Iniciando Solo ScriptHook + DedSec Trainer Pro (F4)...
start "" /D "%GAME_BIN%" "%GAME_BIN%\WatchDogs2.exe" -eac_launcher
timeout /t 2 >nul
exit /b 0

:BACKUP_SAVES
echo.
echo Buscando partidas guardadas de Watch Dogs 2 (Ubisoft ID 2688)...
powershell -NoProfile -Command "$src = 'C:\Program Files (x86)\Ubisoft\Ubisoft Game Launcher\savegames'; $docs = [Environment]::GetFolderPath('MyDocuments'); $stamp = Get-Date -Format 'yyyyMMdd_HHmm'; $dst = Join-Path $docs ('WD2_Save_Backups\backup_' + $stamp); $found = Get-ChildItem -Path $src -Directory -Recurse -Filter '2688' -ErrorAction SilentlyContinue; if (-not $found) { Write-Host '[AVISO] No se encontro carpeta 2688 en Ubisoft savegames.' } else { New-Item -ItemType Directory -Path $dst -Force | Out-Null; foreach ($f in $found) { Copy-Item -LiteralPath $f.FullName -Destination $dst -Recurse -Force }; Write-Host ('[OK] Backup guardado en: ' + $dst) }"
echo.
pause
goto MENU

:AUTO_UPDATE
call :CHECK_RUNNING
if errorlevel 1 goto MENU
echo.
echo [1/2] Creando backup automatico de configuracion y partidas antes de actualizar...
powershell -NoProfile -Command "$docs = [Environment]::GetFolderPath('MyDocuments'); $stamp = Get-Date -Format 'yyyyMMdd_HHmm'; $bk = Join-Path $docs ('WD2_Save_Backups\pre_update_' + $stamp); New-Item -ItemType Directory -Path $bk -Force | Out-Null; $cfg = '%GAME_BIN%\ScriptHook\data\dedsec_settings.lua'; if (Test-Path -LiteralPath $cfg) { Copy-Item -LiteralPath $cfg -Destination $bk -Force; Write-Host '[OK] Backup dedsec_settings.lua guardado.' }; $src = 'C:\Program Files (x86)\Ubisoft\Ubisoft Game Launcher\savegames'; $found = Get-ChildItem -Path $src -Directory -Recurse -Filter '2688' -ErrorAction SilentlyContinue; foreach ($f in $found) { Copy-Item -LiteralPath $f.FullName -Destination $bk -Recurse -Force }; Write-Host ('[OK] Carpeta backup: ' + $bk)"
echo [2/2] Consultando ultima Release en GitHub (Diieeggoo0/WD2-Extended-Spanish-Mods)...
powershell -NoProfile -Command "$ErrorActionPreference='Stop'; [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; $rel = Invoke-RestMethod 'https://api.github.com/repos/Diieeggoo0/WD2-Extended-Spanish-Mods/releases/latest'; $asset = $rel.assets | Where-Object { $_.name -like '*.zip' } | Select-Object -First 1; if (-not $asset) { throw 'No se encontro ZIP en la ultima release.' }; Write-Host ('Descargando ' + $rel.tag_name + '...'); $tmp = Join-Path $env:TEMP ('wd2_upd_' + [guid]::NewGuid().ToString('N')); New-Item -ItemType Directory -Path $tmp | Out-Null; $zip = Join-Path $tmp $asset.name; Invoke-WebRequest -Uri $asset.browser_download_url -OutFile $zip; Expand-Archive -Path $zip -DestinationPath $tmp -Force; $tr = Get-ChildItem -Path $tmp -Directory -Recurse -Filter 'trainer' | Select-Object -First 1; if (-not $tr) { throw 'No se encontro carpeta trainer en el ZIP.' }; Copy-Item -LiteralPath $tr.FullName -Destination '%GAME_BIN%\ScriptHook\data\scripts' -Recurse -Force; Remove-Item -Path $tmp -Recurse -Force; Write-Host ('[OK] DedSec Trainer Pro actualizado a ' + $rel.tag_name + '! Tus perfiles y favoritos se conservaron.')"
echo.
pause
goto MENU

:WD2E_EDITOR
set "WD2E_CFG=%GAME_DIR%\WD2E_Config.txt"
if not exist "%WD2E_CFG%" (
    echo.
    echo [AVISO] No se encontro WD2E_Config.txt en: %GAME_DIR%
    pause
    goto MENU
)
powershell -NoProfile -Command "$p='%WD2E_CFG%'; $keys=@(@('First_Person_Enabled','Primera Persona'),@('Focus_Enabled','Modo Focus (WD1)'),@('Reputation_Enabled','Sistema de Reputacion'),@('Ambush_Enabled','Emboscadas'),@('RC_Taser_Enabled','Taser Jumper RC'),@('TattooShops_Enabled','Tiendas de Tatuajes'),@('WastedBusted_Enabled','Penalizacion Muerte/Arresto'),@('Disable_ctOSMasking','Perfil ctOS Marcus (0=Err 1=Real 2=Oculto)')); while ($true) { Clear-Host; $txt=[System.IO.File]::ReadAllText($p); Write-Host '===================================================================='; Write-Host '          EDITOR VISUAL DE WD2E_Config.txt (1 CLIC)'; Write-Host '===================================================================='; for ($i=0; $i -lt $keys.Count; $i++) { $k=$keys[$i][0]; $lbl=$keys[$i][1]; $m=[regex]::Match($txt, 'Globals\.FREEROAM\.'+$k+'\s*=\s*(\d+)'); $v=if($m.Success){$m.Groups[1].Value}else{'?'}; Write-Host ('  ['+($i+1)+'] '+$lbl.PadRight(44)+' : '+$v) }; Write-Host '  [0] Guardar y Volver al Launcher'; Write-Host ''; $c=Read-Host 'Elige numero a cambiar (0-8)'; if ($c -eq '0') { break }; $idx=[int]$c - 1; if ($idx -ge 0 -and $idx -lt $keys.Count) { $k=$keys[$idx][0]; $m=[regex]::Match($txt, 'Globals\.FREEROAM\.'+$k+'\s*=\s*(\d+)'); if ($m.Success) { $cur=[int]$m.Groups[1].Value; $nv=if($k -eq 'Disable_ctOSMasking'){($cur+1)%3}else{if($cur -eq 0){1}else{0}}; $txt=[regex]::Replace($txt, '(Globals\.FREEROAM\.'+$k+'\s*=\s*)\d+', ('${1}'+$nv)); [System.IO.File]::WriteAllText($p, $txt, (New-Object System.Text.UTF8Encoding $false)) } } }"
goto MENU

:HEALTH_DOCTOR
cls
echo ====================================================================
echo         DIAGNOSTICO "DOCTOR" - WATCH DOGS 2 + DEDSEC TRAINER
echo ====================================================================
powershell -NoProfile -Command "$bin='%GAME_BIN%'; $data='%DATA_DIR%'; $mods='%MODS_DIR%'; Write-Host ''; if (Test-Path -LiteralPath (Join-Path $bin 'WatchDogs2.exe')) { Write-Host '[OK] WatchDogs2.exe encontrado.' } else { Write-Host '[ERROR] Falta WatchDogs2.exe' }; if (Test-Path -LiteralPath (Join-Path $bin 'dinput8.dll')) { Write-Host '[OK] Nomad ScriptHook (dinput8.dll) ACTIVO.' } elseif (Test-Path -LiteralPath (Join-Path $bin 'dinput8.dll.off')) { Write-Host '[INFO] ScriptHook instalado pero en pausa (Modo Normal).' } else { Write-Host '[ERROR] Falta dinput8.dll (instala Nomad ScriptHook r185).' }; $mf = Join-Path $bin 'ScriptHook\data\scripts\trainer\manifest.json'; if (Test-Path -LiteralPath $mf) { $v = ((Get-Content -LiteralPath $mf -Raw) | Select-String '\"version\"\s*:\s*\"([^\"]+)\"').Matches.Groups[1].Value; Write-Host ('[OK] DedSec Trainer Pro instalado -> v' + $v) } else { Write-Host '[ERROR] No se encontro trainer/manifest.json' }; $st = Join-Path $bin 'ScriptHook\data\dedsec_settings.lua'; if (Test-Path -LiteralPath $st) { Write-Host '[OK] Configuracion persistente (dedsec_settings.lua) presente.' } else { Write-Host '[INFO] dedsec_settings.lua se creara al guardar tu primer perfil/favorito.' }; $es = Join-Path $bin 'ScriptHook\data\vfs\languages\main_spanish.loc'; if (Test-Path -LiteralPath $es) { Write-Host '[OK] Traduccion Espanol VFS (SlimeSpanish) instalada.' } else { Write-Host '[AVISO] No se detecto main_spanish.loc en ScriptHook\data\vfs\languages.' }; $wd2e = Join-Path $mods 'wd2_extended\patch3.dat'; $p3 = Join-Path $data 'patch3.dat'; if ((Test-Path -LiteralPath $wd2e) -or (Test-Path -LiteralPath $p3)) { Write-Host '[OK] Mod patch3 detectado.' } else { Write-Host '[AVISO] No hay patch3 instalado (solo modo Trainer puro).' }; $ubi = Join-Path $env:LOCALAPPDATA 'Ubisoft Game Launcher\settings.yaml'; if (Test-Path -LiteralPath $ubi) { $raw = Get-Content -LiteralPath $ubi -Raw; if ($raw -match 'overlay_enabled:\s*true') { Write-Host '[AVISO] Overlay de Ubisoft Connect esta ACTIVO (puede causar crashes con ScriptHook).' -ForegroundColor Yellow; $ans = Read-Host 'Desactivar Overlay de Ubisoft Connect ahora? (S/N)'; if ($ans -match '^[sSyY]') { $raw = $raw -replace 'overlay_enabled:\s*true','overlay_enabled: false'; [System.IO.File]::WriteAllText($ubi, $raw); Write-Host '[OK] Overlay de Ubisoft Connect desactivado correctamente.' -ForegroundColor Green } } else { Write-Host '[OK] Overlay de Ubisoft Connect desactivado.' } } else { Write-Host '[INFO] settings.yaml de Ubisoft Connect no encontrado en LocalAppData.' }"
echo.
pause
goto MENU

:OPEN_MODS
if not exist "%MODS_DIR%\wd2_extended" mkdir "%MODS_DIR%\wd2_extended" >nul 2>&1
if not exist "%MODS_DIR%\extra_mod" mkdir "%MODS_DIR%\extra_mod" >nul 2>&1
explorer "%MODS_DIR%"
goto MENU
