@echo off
chcp 65001 >nul
title Syntex Labs - Watch Dogs 2 Launcher Pro v7.2 (WD2E / Trainer / SFPDFR / Doctor)
setlocal EnableDelayedExpansion

rem ============================================================================
rem  Syntex Labs | Watch Dogs 2 - Launcher Pro v7.2
rem  Trainer Pro + SFPDFR Police Mod + WD2E Espanol + Backups + Auto-Updater
rem  Repositorios:
rem    https://github.com/Diieeggoo0/WD2-Extended-Spanish-Mods
rem    https://github.com/Diieeggoo0/Watch-Dogs-2-Police-Mod-SFPDFR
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
if exist "%GAME_BIN%\ScriptHook\data\scripts\sfpd-first-response\manifest.json" (set "SFPD_STATE=INSTALADO") else (set "SFPD_STATE=NO INSTALADO")
if exist "%GAME_BIN%\ScriptHook\data\vfs\languages\main_spanish.loc" (set "ES_STATE=INSTALADO") else (set "ES_STATE=NO DETECTADO")
if exist "%MODS_DIR%\wd2_extended\patch3.dat" (set "WD2E_AVAIL=OK") else (set "WD2E_AVAIL=Falta patch3")
if exist "%ACTIVE_MARKER%" (
    set /p "CUR_MOD="<"%ACTIVE_MARKER%"
    if /I "!CUR_MOD!"=="wd2_extended" set "WD2E_AVAIL=ACTIVO"
) else (
    set "CUR_MOD=Ninguno (Vanilla)"
)

echo ====================================================================
echo     SYNTEX LABS ^| WATCH DOGS 2 - LAUNCHER PRO v7.2 (WD2E + MODS)
echo ====================================================================
echo  ScriptHook (DedSec Trainer F4) : !SH_STATE!
echo  SFPDFR Police Mod (LSPDFR F5)  : !SFPD_STATE!
echo  Traduccion Espanol (VFS)       : !ES_STATE!
echo  Mod patch3 activo              : !CUR_MOD!
echo ====================================================================
echo.
echo   [1] Modo NORMAL (Online / Vanilla / Sin Mods ni ScriptHook)
echo   [2] Modo SOLITARIO: WATCH_DOGS 2 Extended (Espanol) + Mods [!WD2E_AVAIL!]
echo   [3] Modo SOLITARIO: Elegir Cualquier Mod patch3 (data_win64\mods)
echo   [4] Modo SOLITARIO: Solo ScriptHook + Trainer F4 + SFPDFR F5
echo   [5] Backups y Restauracion 1 Clic (2688 + Trainer + SFPDFR + WD2E)
echo   [6] Actualizar Mods desde GitHub (Trainer Pro / SFPDFR Police Mod)
echo   [7] Editor Visual de WD2E_Config.txt (1ra Persona, Focus, Reputacion)
echo   [8] Diagnostico "Doctor" (Salud Trainer/SFPDFR + Overlay Ubisoft)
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
echo [OK] Iniciando WD2 Extended (Espanol) + Trainer (F4) + SFPDFR (F5)...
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
echo [OK] Iniciando %CHOSEN% + DedSec Trainer Pro (F4) + SFPDFR (F5)...
start "" /D "%GAME_BIN%" "%GAME_BIN%\WatchDogs2.exe" -eac_launcher
timeout /t 2 >nul
exit /b 0

:MODE_SH_ONLY
call :CHECK_RUNNING
if errorlevel 1 goto MENU
call :UNLOAD_ACTIVE_MOD
call :ENABLE_SH
echo [OK] Iniciando Solo ScriptHook + DedSec Trainer Pro (F4) + SFPDFR (F5)...
start "" /D "%GAME_BIN%" "%GAME_BIN%\WatchDogs2.exe" -eac_launcher
timeout /t 2 >nul
exit /b 0

:BACKUP_SAVES
cls
echo ====================================================================
echo   GESTOR DE BACKUPS Y RESTAURACION (2688 + TRAINER + SFPDFR + WD2E)
echo ====================================================================
echo.
echo   [1] Crear Backup Completo ahora (Partidas + Trainer + SFPDFR + WD2E)
echo   [2] Restaurar un Backup existente en 1 Clic (con copia de seguridad)
echo   [3] Abrir carpeta de Backups (Mis Documentos\WD2_Save_Backups)
echo   [0] Volver al Menu Principal
echo.
set /p "BOP=Elige una opcion (0-3): "
if "%BOP%"=="0" goto MENU
if "%BOP%"=="3" (
    powershell -NoProfile -Command "$d = Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'WD2_Save_Backups'; if (-not (Test-Path -LiteralPath $d)) { New-Item -ItemType Directory -Path $d -Force | Out-Null }; Start-Process explorer.exe $d"
    goto BACKUP_SAVES
)
if "%BOP%"=="2" goto RESTORE_SAVES
if not "%BOP%"=="1" goto BACKUP_SAVES
echo.
echo Creando backup completo (2688 + dedsec_settings.lua + sfpd_career.lua + WD2E_Config.txt)...
powershell -NoProfile -Command "$src = 'C:\Program Files (x86)\Ubisoft\Ubisoft Game Launcher\savegames'; $docs = [Environment]::GetFolderPath('MyDocuments'); $stamp = Get-Date -Format 'yyyyMMdd_HHmm'; $dst = Join-Path $docs ('WD2_Save_Backups\backup_' + $stamp); New-Item -ItemType Directory -Path $dst -Force | Out-Null; $found = Get-ChildItem -Path $src -Directory -Recurse -Filter '2688' -ErrorAction SilentlyContinue; if (-not $found) { Write-Host '[AVISO] No se encontro carpeta 2688 en Ubisoft savegames.' } else { foreach ($f in $found) { Copy-Item -LiteralPath $f.FullName -Destination $dst -Recurse -Force }; Write-Host '[OK] Partidas Ubisoft (2688) copiadas.' }; $cfg = '%GAME_BIN%\ScriptHook\data\dedsec_settings.lua'; if (Test-Path -LiteralPath $cfg) { Copy-Item -LiteralPath $cfg -Destination $dst -Force; Write-Host '[OK] dedsec_settings.lua copiado.' }; $sfpd = '%GAME_BIN%\ScriptHook\data\sfpd_career.lua'; if (Test-Path -LiteralPath $sfpd) { Copy-Item -LiteralPath $sfpd -Destination $dst -Force; Write-Host '[OK] sfpd_career.lua (Carrera Policial) copiado.' }; $wd2e = '%GAME_DIR%\WD2E_Config.txt'; if (Test-Path -LiteralPath $wd2e) { Copy-Item -LiteralPath $wd2e -Destination $dst -Force; Write-Host '[OK] WD2E_Config.txt copiado.' }; Write-Host ('[OK] Backup completo en: ' + $dst)"
echo.
pause
goto BACKUP_SAVES

:RESTORE_SAVES
call :CHECK_RUNNING
if errorlevel 1 goto BACKUP_SAVES
echo.
powershell -NoProfile -Command "$docs = [Environment]::GetFolderPath('MyDocuments'); $root = Join-Path $docs 'WD2_Save_Backups'; if (-not (Test-Path -LiteralPath $root)) { Write-Host '[AVISO] No existe carpeta WD2_Save_Backups todavia.'; exit 0 }; $dirs = @(Get-ChildItem -LiteralPath $root -Directory | Sort-Object LastWriteTime -Descending); if ($dirs.Count -eq 0) { Write-Host '[AVISO] No hay backups disponibles.'; exit 0 }; Write-Host 'Backups disponibles:'; for ($i=0; $i -lt $dirs.Count; $i++) { Write-Host ('  [' + ($i+1) + '] ' + $dirs[$i].Name) }; Write-Host '  [0] Cancelar'; Write-Host ''; $c = Read-Host 'Elige numero de backup a restaurar'; if ($c -eq '0' -or -not ($c -match '^\d+$')) { exit 0 }; $idx = [int]$c - 1; if ($idx -lt 0 -or $idx -ge $dirs.Count) { Write-Host '[ERROR] Seleccion invalida.'; exit 0 }; $pick = $dirs[$idx].FullName; $stamp = Get-Date -Format 'yyyyMMdd_HHmm'; $safety = Join-Path $root ('pre_restore_' + $stamp); New-Item -ItemType Directory -Path $safety -Force | Out-Null; $ubiRoot = 'C:\Program Files (x86)\Ubisoft\Ubisoft Game Launcher\savegames'; $cur2688 = Get-ChildItem -Path $ubiRoot -Directory -Recurse -Filter '2688' -ErrorAction SilentlyContinue | Select-Object -First 1; $src2688 = Join-Path $pick '2688'; if ((Test-Path -LiteralPath $src2688) -and $cur2688) { Copy-Item -LiteralPath $cur2688.FullName -Destination $safety -Recurse -Force; Copy-Item -Path (Join-Path $src2688 '*') -Destination $cur2688.FullName -Recurse -Force; Write-Host '[OK] Partidas Ubisoft (2688) restauradas.' }; $srcCfg = Join-Path $pick 'dedsec_settings.lua'; $dstCfg = '%GAME_BIN%\ScriptHook\data\dedsec_settings.lua'; if (Test-Path -LiteralPath $srcCfg) { if (Test-Path -LiteralPath $dstCfg) { Copy-Item -LiteralPath $dstCfg -Destination $safety -Force }; Copy-Item -LiteralPath $srcCfg -Destination $dstCfg -Force; Write-Host '[OK] dedsec_settings.lua restaurado.' }; $srcSf = Join-Path $pick 'sfpd_career.lua'; $dstSf = '%GAME_BIN%\ScriptHook\data\sfpd_career.lua'; if (Test-Path -LiteralPath $srcSf) { if (Test-Path -LiteralPath $dstSf) { Copy-Item -LiteralPath $dstSf -Destination $safety -Force }; Copy-Item -LiteralPath $srcSf -Destination $dstSf -Force; Write-Host '[OK] sfpd_career.lua restaurado.' }; $srcWd = Join-Path $pick 'WD2E_Config.txt'; $dstWd = '%GAME_DIR%\WD2E_Config.txt'; if (Test-Path -LiteralPath $srcWd) { if (Test-Path -LiteralPath $dstWd) { Copy-Item -LiteralPath $dstWd -Destination $safety -Force }; Copy-Item -LiteralPath $srcWd -Destination $dstWd -Force; Write-Host '[OK] WD2E_Config.txt restaurado.' }; Write-Host ('[OK] Copia de seguridad previa guardada en: ' + $safety)"
echo.
pause
goto BACKUP_SAVES

:AUTO_UPDATE
call :CHECK_RUNNING
if errorlevel 1 goto MENU
cls
echo ====================================================================
echo      SYNTEX LABS | AUTO-UPDATER DESDE GITHUB (CON BACKUP AUTO)
echo ====================================================================
echo.
echo   [1] Actualizar DedSec Trainer Pro (F4)
echo   [2] Instalar / Actualizar SFPDFR Police Mod (LSPDFR F5)
echo   [3] Actualizar AMBOS Mods en 1 Clic (Trainer Pro + SFPDFR)
echo   [0] Volver al Menu Principal
echo.
set /p "UOP=Elige una opcion (0-3): "
if "%UOP%"=="0" goto MENU
if not "%UOP%"=="1" if not "%UOP%"=="2" if not "%UOP%"=="3" goto AUTO_UPDATE

echo.
echo [Backup] Guardando configuracion, carrera SFPD y partidas antes de actualizar...
powershell -NoProfile -Command "$docs = [Environment]::GetFolderPath('MyDocuments'); $stamp = Get-Date -Format 'yyyyMMdd_HHmm'; $bk = Join-Path $docs ('WD2_Save_Backups\pre_update_' + $stamp); New-Item -ItemType Directory -Path $bk -Force | Out-Null; foreach ($f in @('%GAME_BIN%\ScriptHook\data\dedsec_settings.lua','%GAME_BIN%\ScriptHook\data\sfpd_career.lua')) { if (Test-Path -LiteralPath $f) { Copy-Item -LiteralPath $f -Destination $bk -Force } }; $src = 'C:\Program Files (x86)\Ubisoft\Ubisoft Game Launcher\savegames'; $found = Get-ChildItem -Path $src -Directory -Recurse -Filter '2688' -ErrorAction SilentlyContinue; foreach ($f in $found) { Copy-Item -LiteralPath $f.FullName -Destination $bk -Recurse -Force }; Write-Host ('[OK] Backup guardado en: ' + $bk)"

if "%UOP%"=="1" call :UPD_TRAINER
if "%UOP%"=="2" call :UPD_SFPDFR
if "%UOP%"=="3" (
    call :UPD_TRAINER
    call :UPD_SFPDFR
)
echo.
pause
goto MENU

:UPD_TRAINER
echo.
echo [Trainer Pro] Consultando ultima Release en GitHub (Diieeggoo0/WD2-Extended-Spanish-Mods)...
powershell -NoProfile -Command "$ErrorActionPreference='Stop'; [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; $rel = Invoke-RestMethod 'https://api.github.com/repos/Diieeggoo0/WD2-Extended-Spanish-Mods/releases/latest'; $asset = $rel.assets | Where-Object { $_.name -like '*.zip' } | Select-Object -First 1; if (-not $asset) { throw 'No se encontro ZIP en la ultima release.' }; Write-Host ('Descargando DedSec Trainer Pro ' + $rel.tag_name + '...'); $tmp = Join-Path $env:TEMP ('wd2_upd_' + [guid]::NewGuid().ToString('N')); New-Item -ItemType Directory -Path $tmp | Out-Null; $zip = Join-Path $tmp $asset.name; Invoke-WebRequest -Uri $asset.browser_download_url -OutFile $zip; Expand-Archive -Path $zip -DestinationPath $tmp -Force; $tr = Get-ChildItem -Path $tmp -Directory -Recurse -Filter 'trainer' | Select-Object -First 1; if (-not $tr) { throw 'No se encontro carpeta trainer en el ZIP.' }; Copy-Item -LiteralPath $tr.FullName -Destination '%GAME_BIN%\ScriptHook\data\scripts' -Recurse -Force; Remove-Item -Path $tmp -Recurse -Force; Write-Host ('[OK] DedSec Trainer Pro actualizado a ' + $rel.tag_name + '!')"
exit /b 0

:UPD_SFPDFR
echo.
echo [SFPDFR Police Mod] Consultando ultima Release en GitHub (Diieeggoo0/Watch-Dogs-2-Police-Mod-SFPDFR)...
powershell -NoProfile -Command "$ErrorActionPreference='Stop'; [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; $rel = Invoke-RestMethod 'https://api.github.com/repos/Diieeggoo0/Watch-Dogs-2-Police-Mod-SFPDFR/releases/latest'; $asset = $rel.assets | Where-Object { $_.name -like '*.zip' } | Select-Object -First 1; if (-not $asset) { throw 'No se encontro ZIP en la ultima release de SFPDFR.' }; Write-Host ('Descargando SFPDFR ' + $rel.tag_name + '...'); $tmp = Join-Path $env:TEMP ('sfpd_upd_' + [guid]::NewGuid().ToString('N')); New-Item -ItemType Directory -Path $tmp | Out-Null; $zip = Join-Path $tmp $asset.name; Invoke-WebRequest -Uri $asset.browser_download_url -OutFile $zip; Expand-Archive -Path $zip -DestinationPath $tmp -Force; $sf = Get-ChildItem -Path $tmp -Directory -Recurse -Filter 'sfpd-first-response' | Select-Object -First 1; if (-not $sf) { throw 'No se encontro carpeta sfpd-first-response en el ZIP.' }; Copy-Item -LiteralPath $sf.FullName -Destination '%GAME_BIN%\ScriptHook\data\scripts' -Recurse -Force; Remove-Item -Path $tmp -Recurse -Force; Write-Host ('[OK] SFPDFR Police Mod actualizado a ' + $rel.tag_name + '! Tu carrera policial se conservo.')"
exit /b 0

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
echo      DIAGNOSTICO "DOCTOR" - SYNTEX LABS (TRAINER + SFPDFR + WD2E)
echo ====================================================================
echo.
if exist "%GAME_BIN%\WatchDogs2.exe" (
    echo   [OK]    WatchDogs2.exe encontrado.
) else (
    echo   [ERROR] Falta WatchDogs2.exe en %GAME_BIN%
)
if exist "%GAME_BIN%\dinput8.dll" (
    echo   [OK]    Nomad ScriptHook ^(dinput8.dll^) ACTIVO.
) else if exist "%GAME_BIN%\dinput8.dll.off" (
    echo   [INFO]  ScriptHook instalado pero en pausa ^(Modo Normal^).
) else (
    echo   [ERROR] Falta dinput8.dll ^(instala Nomad ScriptHook r185^).
)
if exist "%GAME_BIN%\ScriptHook\data\scripts\trainer\manifest.json" (
    for /f "usebackq delims=" %%V in (`powershell -NoProfile -Command "(Get-Content -LiteralPath '%GAME_BIN%\ScriptHook\data\scripts\trainer\manifest.json' -Raw | ConvertFrom-Json).version"`) do (
        echo   [OK]    DedSec Trainer Pro instalado: v%%V
    )
) else (
    echo   [ERROR] No se encontro trainer\manifest.json
)
if exist "%GAME_BIN%\ScriptHook\data\scripts\sfpd-first-response\manifest.json" (
    for /f "usebackq delims=" %%V in (`powershell -NoProfile -Command "(Get-Content -LiteralPath '%GAME_BIN%\ScriptHook\data\scripts\sfpd-first-response\manifest.json' -Raw | ConvertFrom-Json).version"`) do (
        echo   [OK]    SFPDFR Police Mod instalado: v%%V
    )
) else (
    echo   [INFO]  SFPDFR Police Mod no instalado ^(puedes instalarlo en opcion [6]^).
)
if exist "%GAME_BIN%\ScriptHook\data\dedsec_settings.lua" (
    echo   [OK]    Configuracion Trainer ^(dedsec_settings.lua^) presente.
) else (
    echo   [INFO]  dedsec_settings.lua se creara al guardar tu primer perfil.
)
if exist "%GAME_BIN%\ScriptHook\data\sfpd_career.lua" (
    echo   [OK]    Carrera Policial SFPD ^(sfpd_career.lua^) presente.
) else (
    echo   [INFO]  sfpd_career.lua se creara al entrar de servicio en SFPDFR.
)
if exist "%GAME_BIN%\ScriptHook\data\vfs\languages\main_spanish.loc" (
    echo   [OK]    Traduccion Espanol VFS ^(SlimeSpanish^) instalada.
) else (
    echo   [AVISO] No se detecto main_spanish.loc en ScriptHook\data\vfs\languages
)
if exist "%MODS_DIR%\wd2_extended\patch3.dat" (
    echo   [OK]    Mod WD2 Extended ^(patch3.dat^) disponible.
) else if exist "%DATA_DIR%\patch3.dat" (
    echo   [OK]    Mod patch3.dat activo en data_win64.
) else (
    echo   [AVISO] No hay patch3 instalado ^(solo modo Trainer puro^).
)
powershell -NoProfile -Command "$cfg = '%GAME_BIN%\ScriptHook\config.json'; if (Test-Path -LiteralPath $cfg) { $raw = Get-Content -LiteralPath $cfg -Raw; if ($raw -match 'enableAutoRefresh\W+true') { Write-Host '  [AVISO] ScriptHook enableAutoRefresh esta en true (puede causar crashes).' -ForegroundColor Yellow; $ans = Read-Host '  Cambiar enableAutoRefresh a false ahora? (S/N)'; if ($ans -match '^[sSyY]') { $raw = $raw -replace '(enableAutoRefresh\W+)true','${1}false'; [System.IO.File]::WriteAllText($cfg, $raw); Write-Host '  [OK]    ScriptHook config.json optimizado (enableAutoRefresh: false).' -ForegroundColor Green } } else { Write-Host '  [OK]    ScriptHook config.json optimizado (enableAutoRefresh: false).' -ForegroundColor Green } }"
powershell -NoProfile -Command "$ubi = Join-Path $env:LOCALAPPDATA 'Ubisoft Game Launcher\settings.yaml'; if (Test-Path -LiteralPath $ubi) { $raw = Get-Content -LiteralPath $ubi -Raw; if ($raw -match 'overlay_enabled:\s*true') { Write-Host '  [AVISO] Overlay de Ubisoft Connect ACTIVO (puede causar crashes).' -ForegroundColor Yellow; $ans = Read-Host '  Desactivar Overlay de Ubisoft Connect ahora? (S/N)'; if ($ans -match '^[sSyY]') { $raw = $raw -replace 'overlay_enabled:\s*true','overlay_enabled: false'; [System.IO.File]::WriteAllText($ubi, $raw); Write-Host '  [OK]    Overlay de Ubisoft Connect desactivado.' -ForegroundColor Green } } else { Write-Host '  [OK]    Overlay de Ubisoft Connect desactivado.' -ForegroundColor Green } } else { Write-Host '  [INFO]  settings.yaml de Ubisoft Connect no encontrado.' }"
echo.
pause
goto MENU

:OPEN_MODS
if not exist "%MODS_DIR%\wd2_extended" mkdir "%MODS_DIR%\wd2_extended" >nul 2>&1
if not exist "%MODS_DIR%\extra_mod" mkdir "%MODS_DIR%\extra_mod" >nul 2>&1
explorer "%MODS_DIR%"
goto MENU
