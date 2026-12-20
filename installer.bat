@echo off
chcp 65001 >nul 2>&1
setlocal EnableExtensions EnableDelayedExpansion
title Discord Stereo Fix - Installer v4.1.0

:: ============================================================
::  Discord Stereo Fix - Installer
::  Author of the module: sikimzo (0xp5)
::  This installer: rewritten v4.1.0
:: ============================================================

set "CURRENT_VERSION=4.1.0"
set "MARKER=.sikimzo-stereo"
set "SILENT=0"
set "YES=0"
set "CMD="
set "CHAN="
set "BADARG=0"

:: ============================ COLORS ============================
set "ESC="
for /F "delims=" %%E in ('echo prompt $E^| cmd') do set "ESC=%%E"
set "RESET=%ESC%[0m"
set "RED=%ESC%[91m"
set "GREEN=%ESC%[92m"
set "YELLOW=%ESC%[93m"
set "BLUE=%ESC%[94m"
set "CYAN=%ESC%[96m"
set "WHITE=%ESC%[97m"
set "GRAY=%ESC%[90m"

:: ============================ PATHS ============================
set "ROOT=%~dp0"
if "%ROOT:~-1%"=="\" set "ROOT=%ROOT:~0,-1%"
set "MODSRC=%ROOT%\modules"
set "DATA=%LOCALAPPDATA%\DiscordStereoFix"
set "BKROOT=%DATA%\backups"
set "LOG=%DATA%\installer.log"
set "SYS=%SystemRoot%\System32"

if not exist "%DATA%" md "%DATA%" >nul 2>&1
if not exist "%BKROOT%" md "%BKROOT%" >nul 2>&1

:: ============================ ARGUMENTS ============================
:ARGS
if "%~1"=="" goto ARGSEND
if /I "%~1"=="/y" (
    set "YES=1"
    goto ARGNEXT
)
if /I "%~1"=="-y" (
    set "YES=1"
    goto ARGNEXT
)
if /I "%~1"=="/help" goto HELP
if /I "%~1"=="-h" goto HELP
if /I "%~1"=="--help" goto HELP
if /I "%~1"=="/?" goto HELP
if /I "%~1"=="/version" goto VERSIONONLY
if /I "%~1"=="/selftest" goto SELFTEST
if /I "%~1"=="/install" (
    set "CMD=install"
    goto ARGNEXT
)
if /I "%~1"=="/restore" (
    set "CMD=restore"
    goto ARGNEXT
)
if /I "%~1"=="/uninstall" (
    set "CMD=uninstall"
    goto ARGNEXT
)
if /I "%~1"=="/verify" (
    set "CMD=verify"
    goto ARGNEXT
)
if /I "%~1"=="/backups" (
    set "CMD=backups"
    goto ARGNEXT
)
if /I "%~1"=="discord" (
    set "CHAN=DISCORD"
    goto ARGNEXT
)
if /I "%~1"=="stable" (
    set "CHAN=DISCORD"
    goto ARGNEXT
)
if /I "%~1"=="ptb" (
    set "CHAN=PTB"
    goto ARGNEXT
)
if /I "%~1"=="canary" (
    set "CHAN=CANARY"
    goto ARGNEXT
)
if /I "%~1"=="all" (
    set "CHAN=ALL"
    goto ARGNEXT
)
echo Unknown option: %~1
set "BADARG=1"
goto ARGNEXT

:ARGNEXT
shift
goto ARGS

:ARGSEND
if "!BADARG!"=="1" (
    echo Run "installer.bat /help" to see the options.
    endlocal
    exit /b 1
)
if not defined CMD goto MENU
set "SILENT=1"
if /I "!CMD!"=="install" goto CLI_INSTALL
if /I "!CMD!"=="restore" goto CLI_RESTORE
if /I "!CMD!"=="uninstall" goto CLI_UNINSTALL
if /I "!CMD!"=="verify" goto CLI_VERIFY
if /I "!CMD!"=="backups" goto CLI_BACKUPS
goto MENU

:: ============================================================
::                          MAIN MENU
:: ============================================================
:MENU
set "SILENT=0"
call :HEADER
call :RUNNING_NOTE
echo.
echo   %GRAY%CHANNELS%RESET%
echo.
call :CHANROW DISCORD 1
call :CHANROW PTB 2
call :CHANROW CANARY 3
echo.
echo   %GRAY%ACTIONS%RESET%
echo.
echo    %CYAN%[A]%RESET%  Patch every detected channel
echo    %CYAN%[R]%RESET%  Restore a saved backup
echo    %CYAN%[U]%RESET%  Uninstall  %GRAY%- put the original files back%RESET%
echo    %CYAN%[V]%RESET%  Verify installed files
echo    %CYAN%[O]%RESET%  Open the backup folder
echo    %CYAN%[L]%RESET%  Open the log file
echo    %CYAN%[Q]%RESET%  Quit
echo.
choice /C 123ARUVOLQ /N /M "  Select an option: "
if errorlevel 10 goto QUIT
if errorlevel 9 goto DO_LOG
if errorlevel 8 goto DO_OPENBK
if errorlevel 7 goto MENU_VERIFY
if errorlevel 6 goto MENU_UNINSTALL
if errorlevel 5 goto MENU_RESTORE
if errorlevel 4 goto DO_ALL
if errorlevel 3 goto MENU_CHAN3
if errorlevel 2 goto MENU_CHAN2
if errorlevel 1 goto MENU_CHAN1
goto MENU

:MENU_CHAN1
call :INSTALL_UI DISCORD
goto MENU

:MENU_CHAN2
call :INSTALL_UI PTB
goto MENU

:MENU_CHAN3
call :INSTALL_UI CANARY
goto MENU

:: ============================================================
::                          ACTIONS
:: ============================================================
:DO_ALL
cls
call :HEADER
echo.
echo   %WHITE%Patch every detected channel%RESET%
echo.
set "FOUND=0"
for %%K in (DISCORD PTB CANARY) do (
    call :PREP %%K
    if !TCOUNT! GTR 0 (
        set "FOUND=1"
        echo    %GREEN%+%RESET% !NAME!  %GRAY%!TCOUNT! app folder^(s^)%RESET%
    )
)
echo.
if "!FOUND!"=="0" (
    echo    %YELLOW%No Discord installation was found.%RESET%
    echo.
    call :PAUSE
    goto :eof
)
call :SHOW_MODULE_STATE
if errorlevel 1 (
    call :PAUSE
    goto :eof
)
choice /C YN /N /T 30 /D N /M "  Patch these channels now? [Y/N] "
if errorlevel 2 (
    echo   %GRAY%Cancelled.%RESET%
    timeout /t 1 >nul
    goto :eof
)
cls
call :HEADER
echo.
for %%K in (DISCORD PTB CANARY) do (
    call :PREP %%K
    if !TCOUNT! GTR 0 (
        echo.
        echo   %WHITE%!NAME!%RESET%
        call :INSTALL_RUN %%K
    )
)
echo.
call :PAUSE
goto :eof

:DO_LOG
if not exist "%LOG%" (
    cls
    call :HEADER
    echo.
    echo   %YELLOW%The log file is empty.%RESET%
    echo   %GRAY%%LOG%%RESET%
    echo.
    call :PAUSE
    goto :eof
)
start "" notepad "%LOG%"
goto MENU

:DO_OPENBK
if not exist "%BKROOT%" md "%BKROOT%" >nul 2>&1
start "" explorer "%BKROOT%"
goto MENU

:MENU_RESTORE
cls
call :HEADER
echo.
echo   %WHITE%Restore backup%RESET%
echo   %GRAY%Pick the channel you want to restore.%RESET%
echo.
call :PICK_CHANNEL
if errorlevel 1 goto MENU
call :RESTORE_UI !PICK!
goto MENU

:MENU_UNINSTALL
cls
call :HEADER
echo.
echo   %WHITE%Uninstall%RESET%
echo   %GRAY%The newest backup of the channel is put back.%RESET%
echo.
call :PICK_CHANNEL
if errorlevel 1 goto MENU
call :UNINSTALL_UI !PICK!
goto MENU

:MENU_VERIFY
cls
call :HEADER
echo.
echo   %WHITE%Verify installation%RESET%
echo   %GRAY%Pick the channel you want to check.%RESET%
echo.
call :PICK_CHANNEL
if errorlevel 1 goto MENU
call :VERIFY_UI !PICK!
goto MENU

:: ============================================================
::                       INSTALL (UI)
:: ============================================================
:INSTALL_UI
cls
call :HEADER
echo.
echo   %WHITE%Install stereo fix%RESET%
echo.
call :PREP %~1
if !TCOUNT! EQU 0 (
    echo   %RED%[X] %~1 was not found on this PC.%RESET%
    echo.
    echo   %GRAY%Searched in: %LOCALAPPDATA%\%BASE_SUB%%RESET%
    echo.
    call :PAUSE
    exit /b 1
)
call :SHOW_MODULE_STATE
if errorlevel 1 (
    call :PAUSE
    exit /b 1
)
echo   %GRAY%Channel:%RESET% !NAME!
echo   %GRAY%Folders:%RESET% !TCOUNT!
echo.
for /L %%I in (1,1,!TCOUNT!) do (
    echo    %CYAN%-%RESET% !T_%%I!
)
echo.
choice /C YN /N /T 30 /D N /M "  Patch now? [Y/N] "
if errorlevel 2 (
    echo.
    echo   %GRAY%Cancelled.%RESET%
    timeout /t 1 >nul
    exit /b 1
)
cls
call :HEADER
echo.
call :INSTALL_RUN %~1
echo.
call :PAUSE
exit /b 0

:: ============================================================
::                       INSTALL (CORE)
:: ============================================================
:INSTALL_RUN
set "RESULT=2"
call :PREP %~1
if !TCOUNT! EQU 0 exit /b 2

set "WAS_RUN=0"
"%SYS%\tasklist.exe" /FI "IMAGENAME eq !EXE!" /NH 2>nul | "%SYS%\find.exe" /I "!EXE!" >nul && set "WAS_RUN=1"
if "!WAS_RUN!"=="1" (
    echo   %YELLOW%[warn]%RESET% Closing !NAME!...
    taskkill /F /IM "!EXE!" >nul 2>&1
    timeout /t 2 /nobreak >nul
)

call :PATCHALL
set "RESULT=!errorlevel!"

if "!WAS_RUN!"=="1" (
    call :STARTDISCORD
    if not errorlevel 1 echo   %GREEN%[OK]%RESET% !NAME! started.
)
exit /b !RESULT!

:PATCHALL
set "OKC=0"
set "FAILC=0"
set "BKDIR=!BKROOT!\!BKEY!"
if not exist "!BKDIR!" md "!BKDIR!" >nul 2>&1
for /L %%I in (1,1,!TCOUNT!) do (
    call :PATCHONE "!T_%%I!" "!TA_%%I!" "!TV_%%I!"
    if !errorlevel! EQU 0 (
        set /a OKC+=1
    ) else (
        set /a FAILC+=1
    )
)
echo.
echo   %GRAY%Patched: !OKC!   Failed: !FAILC!%RESET%
if !FAILC! GTR 0 call :LOG "PATCH finished with !FAILC! failure(s) for !NAME!"
if !FAILC! GTR 0 exit /b 1
exit /b 0

:PATCHONE
set "TGT=%~1"
set "APPN=%~2"
set "VOICEV=%~3"
set "BKDIR=!BKROOT!\!BKEY!"
if not exist "!BKDIR!" md "!BKDIR!" >nul 2>&1
set "BZIP=!BKDIR!\backup_!APPN!_!VOICEV!.zip"

echo   %CYAN%[..]%RESET% !APPN! / !VOICEV!

:: Move backups of older installer versions into the central folder.
for %%Z in ("!TGT!\*.zip") do (
    if exist "%%~fZ" (
        set "MVDEST=!BKDIR!\backup_!APPN!_legacy_%%~nZ.zip"
        if not exist "!MVDEST!" move /Y "%%~fZ" "!MVDEST!" >nul 2>&1
    )
)

if exist "!BZIP!" (
    echo        %GRAY%backup already saved%RESET%
) else (
    echo        %GRAY%backing up original files...%RESET%
    call :ZIP "!TGT!" "!BZIP!"
    if not exist "!BZIP!" (
        echo        %RED%[X] Backup failed. Nothing was changed.%RESET%
        call :LOG "BACKUP FAILED: !TGT!"
        exit /b 1
    )
)

echo        %GRAY%removing old files...%RESET%
for /d %%D in ("!TGT!\*") do rd /s /q "%%~fD" >nul 2>&1
for %%F in ("!TGT!\*") do if /I not "%%~xF"==".zip" del /f /q "%%~fF" >nul 2>&1
del /f /q "!TGT!\!MARKER!" >nul 2>&1

echo        %GRAY%copying stereo module...%RESET%
xcopy "!MODSRC!\*" "!TGT!\" /E /H /I /Y /Q >nul 2>&1
if errorlevel 1 (
    echo        %RED%[X] Copy failed. Close Discord and try again.%RESET%
    call :LOG "COPY FAILED: !TGT!"
    exit /b 1
)
if not exist "!TGT!\discord_voice.node" (
    echo        %RED%[X] Module file is missing after the copy.%RESET%
    call :LOG "COPY INCOMPLETE: !TGT!"
    exit /b 1
)

echo !CURRENT_VERSION!> "!TGT!\!MARKER!"
echo        %GREEN%[OK]%RESET% patched
call :LOG "PATCHED: !TGT! (module !VOICEV!)"
exit /b 0

:: ============================================================
::                       RESTORE / UNINSTALL
:: ============================================================
:RESTORE_UI
cls
call :HEADER
echo.
call :PREP %~1
if !TCOUNT! EQU 0 (
    echo   %RED%[X] No !NAME! installation was found.%RESET%
    echo.
    call :PAUSE
    exit /b 1
)
call :LIST_BACKUPS !BKEY!
echo   %WHITE%Backups for !NAME!%RESET%
echo.
if !BN! EQU 0 (
    echo   %YELLOW%No backup found for this channel.%RESET%
    echo   %GRAY%A backup is created the first time you patch.%RESET%
    echo.
    call :PAUSE
    exit /b 1
)
for /L %%I in (1,1,!BN!) do (
    for %%Z in ("!BKROOT!\!BKEY!\!BZ_%%I!") do (
        echo    %CYAN%[%%I]%RESET% %%~nxZ
        echo        %GRAY%%%~tZ   %%~zZ bytes%RESET%
    )
)
echo.
echo    %CYAN%[B]%RESET% Back
echo.
set "PICKZ="
set /p "PICKZ=  Number to restore: "
if /I "!PICKZ!"=="B" exit /b 0
if not defined PICKZ exit /b 0
set "SELZIP="
for /L %%I in (1,1,!BN!) do (
    if "!PICKZ!"=="%%I" set "SELZIP=!BZ_%%I!"
)
if not defined SELZIP (
    echo.
    echo   %RED%[X] Invalid number.%RESET%
    timeout /t 2 >nul
    exit /b 1
)
call :RESTORE_ZIP "!SELZIP!"
echo.
call :PAUSE
exit /b 0

:UNINSTALL_UI
cls
call :HEADER
echo.
call :PREP %~1
if !TCOUNT! EQU 0 (
    echo   %RED%[X] No !NAME! installation was found.%RESET%
    echo.
    call :PAUSE
    exit /b 1
)
call :LIST_BACKUPS !BKEY!
echo   %WHITE%Uninstall !NAME!%RESET%
echo.
if !BN! EQU 0 (
    echo   %YELLOW%No backup found, so the original files cannot be put back.%RESET%
    echo   %GRAY%Reinstall Discord to get clean files.%RESET%
    echo.
    call :PAUSE
    exit /b 1
)
set "LATEST=!BZ_1!"
echo   %GRAY%Newest backup:%RESET% !LATEST!
echo.
choice /C YN /N /T 30 /D N /M "  Put the original files back? [Y/N] "
if errorlevel 2 (
    echo   %GRAY%Cancelled.%RESET%
    timeout /t 1 >nul
    exit /b 1
)
call :RESTORE_ZIP "!LATEST!"
echo.
call :PAUSE
exit /b 0

:RESTORE_ZIP
set "SELZIP=%~1"
set "SELPATH=!BKROOT!\!BKEY!\!SELZIP!"
if not exist "!SELPATH!" (
    echo   %RED%[X] Backup file not found.%RESET%
    exit /b 1
)

:: Find the app folder that belongs to this backup, else use the newest one.
set "APPNAME="
for /f "tokens=2 delims=_" %%P in ("!SELZIP!") do set "APPNAME=%%P"
call :TARGET_FOR_APP "!APPNAME!"
if not defined RTGT (
    echo   %RED%[X] Target folder not found.%RESET%
    exit /b 1
)

echo.
echo   %GRAY%Backup:%RESET% !SELZIP!
echo   %GRAY%Target:%RESET% !RTGT!
echo.

set "WAS_RUN=0"
"%SYS%\tasklist.exe" /FI "IMAGENAME eq !EXE!" /NH 2>nul | "%SYS%\find.exe" /I "!EXE!" >nul && set "WAS_RUN=1"
if "!WAS_RUN!"=="1" (
    echo   %YELLOW%[warn]%RESET% Closing !NAME!...
    taskkill /F /IM "!EXE!" >nul 2>&1
    timeout /t 2 /nobreak >nul
)

echo   %CYAN%[..]%RESET% Removing patched files...
for /d %%D in ("!RTGT!\*") do rd /s /q "%%~fD" >nul 2>&1
for %%F in ("!RTGT!\*") do if /I not "%%~xF"==".zip" del /f /q "%%~fF" >nul 2>&1
del /f /q "!RTGT!\!MARKER!" >nul 2>&1

echo   %CYAN%[..]%RESET% Extracting backup...
call :UNZIP "!SELPATH!" "!RTGT!"
if errorlevel 1 (
    echo   %RED%[X] Extract failed. The backup is still in the backup folder.%RESET%
    call :LOG "RESTORE FAILED: !SELPATH!"
    if "!WAS_RUN!"=="1" call :STARTDISCORD
    exit /b 1
)

if not exist "!RTGT!\discord_voice.node" (
    echo   %YELLOW%[note]%RESET% The backup has no discord_voice.node.
    echo   %GRAY%      Reinstall Discord if voice does not work.%RESET%
    call :LOG "RESTORE INCOMPLETE: !SELPATH!"
)

echo   %GREEN%[OK]%RESET% Original files are back.
call :LOG "RESTORED: !SELPATH! to !RTGT!"
if "!WAS_RUN!"=="1" (
    call :STARTDISCORD
    if not errorlevel 1 echo   %GREEN%[OK]%RESET% !NAME! started.
)
exit /b 0

:: ============================================================
::                          VERIFY
:: ============================================================
:VERIFY_UI
cls
call :HEADER
echo.
call :PREP %~1
if !TCOUNT! EQU 0 (
    echo   %RED%[X] No !NAME! installation was found.%RESET%
    echo.
    call :PAUSE
    exit /b 1
)
call :SHOW_MODULE_STATE
if errorlevel 1 (
    call :PAUSE
    exit /b 1
)
call :VERIFY_RUN %~1
echo.
call :PAUSE
exit /b 0

:VERIFY_RUN
call :PREP %~1
if !TCOUNT! EQU 0 exit /b 2
set "VOK=0"
set "VBAD=0"
set "VFN=0"
for /L %%I in (1,1,!TCOUNT!) do (
    echo   %WHITE%!TA_%%I! / !TV_%%I!%RESET%
    if exist "!T_%%I!\!MARKER!" (
        echo        %GREEN%[OK]%RESET% patched marker found
    ) else (
        echo        %YELLOW%[note]%RESET% no patch marker
    )
    for %%F in ("!MODSRC!\*") do call :VERIFY_FILE "!T_%%I!" "%%F"
)
echo.
echo   %GRAY%Files checked: !VFN!   Match: !VOK!   Different: !VBAD!%RESET%
if !VBAD! GTR 0 (
    echo   %YELLOW%[note]%RESET% Run the installer again to repair the files.
    exit /b 1
)
echo   %GREEN%[OK]%RESET% Every module file is in place.
exit /b 0

:VERIFY_FILE
set /a VFN+=1
set "VF_OK=0"
if exist "%~1\%~nx2" (
    for %%G in ("%~1\%~nx2") do if "%%~zG"=="%~z2" set "VF_OK=1"
)
if "!VF_OK!"=="1" (
    set /a VOK+=1
) else (
    set /a VBAD+=1
    echo        %RED%[X] %~nx2%RESET%
)
exit /b 0

:: ============================================================
::                        CHANNEL HELPERS
:: ============================================================
:PREP
set "KEY=%~1"
set "BASE="
set "EXE="
set "NAME="
set "BKEY="
set "BASE_SUB="
if /I "%KEY%"=="DISCORD" (
    set "BASE=%LOCALAPPDATA%\Discord"
    set "EXE=Discord.exe"
    set "NAME=Discord"
    set "BKEY=Stable"
    set "BASE_SUB=Discord"
)
if /I "%KEY%"=="PTB" (
    set "BASE=%LOCALAPPDATA%\DiscordPTB"
    set "EXE=DiscordPTB.exe"
    set "NAME=Discord PTB"
    set "BKEY=PTB"
    set "BASE_SUB=DiscordPTB"
)
if /I "%KEY%"=="CANARY" (
    set "BASE=%LOCALAPPDATA%\DiscordCanary"
    set "EXE=DiscordCanary.exe"
    set "NAME=Discord Canary"
    set "BKEY=Canary"
    set "BASE_SUB=DiscordCanary"
)
set "TCOUNT=0"
set "PATCHEDN=0"
if not defined BASE exit /b 0
if not exist "!BASE!\" exit /b 0
for /d %%A in ("!BASE!\app-*") do (
    set "VOICE="
    for /d %%M in ("%%~fA\modules\discord_voice-*") do set "VOICE=%%~fM"
    if exist "!VOICE!\discord_voice\" (
        set /a TCOUNT+=1
        set "T_!TCOUNT!=!VOICE!\discord_voice"
        set "TA_!TCOUNT!=%%~nxA"
        for %%X in ("!VOICE!") do set "TV_!TCOUNT!=%%~nxX"
    )
)
if !TCOUNT! GTR 0 (
    for /L %%I in (1,1,!TCOUNT!) do if exist "!T_%%I!\%MARKER%" set /a PATCHEDN+=1
)
exit /b 0

:NEWEST_TARGET
set "NEWEST_T="
set "NEWEST_A="
set "NKEY=-1"
if not exist "!BASE!\" exit /b 0
for /d %%A in ("!BASE!\app-*") do (
    set "VOICE="
    for /d %%M in ("%%~fA\modules\discord_voice-*") do set "VOICE=%%~fM"
    if exist "!VOICE!\discord_voice\" (
        set "VN=%%~nxA"
        set "VN=!VN:app-=!"
        set "CMA=0"
        set "CMI=0"
        set "CRE=0"
        for /f "tokens=1,2,3 delims=.-" %%X in ("!VN!") do (
            set "CMA=%%X"
            set "CMI=%%Y"
            set "CRE=%%Z"
        )
        if "!CMA!"=="" set "CMA=0"
        if "!CMI!"=="" set "CMI=0"
        if "!CRE!"=="" set "CRE=0"
        set /a CKEY=CMA*100000000 + CMI*100000 + CRE
        if !CKEY! GTR !NKEY! (
            set "NKEY=!CKEY!"
            set "NEWEST_A=%%~nxA"
            set "NEWEST_T=!VOICE!\discord_voice"
        )
    )
)
exit /b 0

:TARGET_FOR_APP
set "RTGT="
call :NEWEST_TARGET
set "RTGT=!NEWEST_T!"
if "%~1"=="" exit /b 0
if "%~1"=="legacy" exit /b 0
if not exist "!BASE!\%~1\modules\" exit /b 0
set "PVOICE="
for /d %%M in ("!BASE!\%~1\modules\discord_voice-*") do set "PVOICE=%%~fM"
if defined PVOICE if exist "!PVOICE!\discord_voice\" set "RTGT=!PVOICE!\discord_voice"
exit /b 0

:LIST_BACKUPS
set "BN=0"
if not exist "!BKROOT!\%~1\" exit /b 0
for /f "delims=" %%Z in ('dir /b /a-d /o-d "!BKROOT!\%~1\backup_*.zip" 2^>nul') do (
    set /a BN+=1
    set "BZ_!BN!=%%Z"
)
exit /b 0

:STARTDISCORD
if exist "!BASE!\Update.exe" (
    start "" "!BASE!\Update.exe" --processStart "!EXE!" >nul 2>&1
    exit /b 0
)
if exist "!BASE!\!EXE!" (
    start "" "!BASE!\!EXE!" >nul 2>&1
    exit /b 0
)
exit /b 1

:: ============================================================
::                          ZIP HELPERS
:: ============================================================
:ZIP
set "ZSRC=%~1"
set "ZDST=%~2"
if exist "!ZDST!" del /f /q "!ZDST!" >nul 2>&1
powershell -NoProfile -ExecutionPolicy Bypass -Command "Compress-Archive -Path '!ZSRC!\*' -DestinationPath '!ZDST!' -Force" >nul 2>&1
if exist "!ZDST!" exit /b 0
if exist "%SystemRoot%\System32\tar.exe" (
    "%SystemRoot%\System32\tar.exe" -a -c -f "!ZDST!" -C "!ZSRC!" . >nul 2>&1
)
if exist "!ZDST!" exit /b 0
exit /b 1

:UNZIP
set "ZSRC=%~1"
set "ZDST=%~2"
if not exist "!ZDST!" md "!ZDST!" >nul 2>&1
powershell -NoProfile -ExecutionPolicy Bypass -Command "Expand-Archive -LiteralPath '!ZSRC!' -DestinationPath '!ZDST!' -Force" >nul 2>&1
if not errorlevel 1 exit /b 0
if exist "%SystemRoot%\System32\tar.exe" (
    "%SystemRoot%\System32\tar.exe" -x -f "!ZSRC!" -C "!ZDST!" >nul 2>&1
)
if not errorlevel 1 exit /b 0
exit /b 1

:: ============================================================
::                          UI HELPERS
:: ============================================================
:HEADER
cls
echo.
echo   %CYAN%╔═══════════════════════════════════════════════════════════
echo   %CYAN%║%RESET%  %WHITE%DISCORD STEREO FIX%RESET%   %GRAY%installer v!CURRENT_VERSION!
echo   %CYAN%║%RESET%  %GRAY%stereo - 248 kbps - clean full-band voice%RESET%
echo   %CYAN%╚═══════════════════════════════════════════════════════════%RESET%
exit /b 0

:RUNNING_NOTE
set "RN=0"
for %%X in (Discord.exe DiscordPTB.exe DiscordCanary.exe) do (
    "%SYS%\tasklist.exe" /FI "IMAGENAME eq %%X" /NH 2>nul | "%SYS%\find.exe" /I "%%X" >nul && set "RN=1"
)
if "!RN!"=="1" (
    echo   %YELLOW%Discord is running. The installer closes it to replace the files.%RESET%
) else (
    echo   %GRAY%Discord is not running.%RESET%
)
exit /b 0

:CHANROW
call :PREP %~1
set "PAD=!NAME!                    "
set "PAD=!PAD:~0,16!"
if !TCOUNT! EQU 0 (
    echo    %CYAN%[%~2]%RESET%  !PAD!  %GRAY%not installed%RESET%
    exit /b 0
)
if !PATCHEDN! GTR 0 (
    echo    %CYAN%[%~2]%RESET%  !PAD!  %GREEN%patched%RESET%  %GRAY%!TCOUNT! folder^(s^)%RESET%
    exit /b 0
)
echo    %CYAN%[%~2]%RESET%  !PAD!  %YELLOW%not patched%RESET%  %GRAY%!TCOUNT! folder^(s^)%RESET%
exit /b 0

:PICK_CHANNEL
echo    %CYAN%[1]%RESET%  Discord
echo    %CYAN%[2]%RESET%  Discord PTB
echo    %CYAN%[3]%RESET%  Discord Canary
echo    %CYAN%[B]%RESET%  Back
echo.
choice /C 123B /N /M "  Select: "
if errorlevel 4 exit /b 1
if errorlevel 3 (
    set "PICK=CANARY"
    exit /b 0
)
if errorlevel 2 (
    set "PICK=PTB"
    exit /b 0
)
set "PICK=DISCORD"
exit /b 0

:SHOW_MODULE_STATE
set "MISSING="
for %%F in (discord_voice.node index.js manifest.json package.json) do (
    if not exist "!MODSRC!\%%F" set "MISSING=!MISSING! %%F"
)
if defined MISSING (
    echo   %RED%[X] Module files are missing:!MISSING!%RESET%
    echo.
    echo   %GRAY%Folder: !MODSRC!%RESET%
    echo   %YELLOW%Extract the full release .zip and keep the modules folder%RESET%
    echo   %YELLOW%next to installer.bat.%RESET%
    echo.
    exit /b 1
)
exit /b 0

:PAUSE
echo.
echo   %GRAY%Press any key to return...%RESET%
pause >nul
exit /b 0

:LOG
if not exist "%DATA%" md "%DATA%" >nul 2>&1
>>"%LOG%" echo [%DATE% %TIME%] %~1
exit /b 0

:: ============================================================
::                          CLI MODES
:: ============================================================
:CLI_INSTALL
if not defined CHAN set "CHAN=ALL"
call :SHOW_MODULE_STATE
if errorlevel 1 exit /b 1
set "RC=0"
echo.
echo Discord Stereo Fix v!CURRENT_VERSION! - install
if /I "!CHAN!"=="ALL" (
    for %%K in (DISCORD PTB CANARY) do (
        call :PREP %%K
        if !TCOUNT! GTR 0 (
            echo.
            echo == !NAME! ==
            call :INSTALL_RUN %%K
            if errorlevel 1 set "RC=1"
        )
    )
) else (
    call :PREP !CHAN!
    if !TCOUNT! EQU 0 (
        echo [X] !NAME! was not found on this PC.
        exit /b 1
    )
    call :INSTALL_RUN !CHAN!
    if errorlevel 1 set "RC=1"
)
echo.
if "!RC!"=="0" (
    echo [OK] Done. Log: %LOG%
) else (
    echo [X] Some folders failed. Log: %LOG%
)
exit /b !RC!

:CLI_RESTORE
if not defined CHAN (
    echo Usage: installer.bat /restore discord^|ptb^|canary
    exit /b 2
)
call :PREP !CHAN!
if !TCOUNT! EQU 0 (
    echo [X] !NAME! was not found on this PC.
    exit /b 1
)
call :LIST_BACKUPS !BKEY!
if !BN! EQU 0 (
    echo [X] No backup found for !NAME!.
    exit /b 1
)
call :RESTORE_ZIP "!BZ_1!"
exit /b !errorlevel!

:CLI_UNINSTALL
if not defined CHAN (
    echo Usage: installer.bat /uninstall discord^|ptb^|canary
    exit /b 2
)
call :PREP !CHAN!
if !TCOUNT! EQU 0 (
    echo [X] !NAME! was not found on this PC.
    exit /b 1
)
call :LIST_BACKUPS !BKEY!
if !BN! EQU 0 (
    echo [X] No backup found for !NAME!.
    exit /b 1
)
call :RESTORE_ZIP "!BZ_1!"
exit /b !errorlevel!

:CLI_VERIFY
if not defined CHAN set "CHAN=ALL"
set "RC=0"
if /I "!CHAN!"=="ALL" (
    for %%K in (DISCORD PTB CANARY) do (
        call :PREP %%K
        if !TCOUNT! GTR 0 (
            echo.
            echo == !NAME! ==
            call :VERIFY_RUN %%K
            if errorlevel 1 set "RC=1"
        )
    )
) else (
    call :PREP !CHAN!
    if !TCOUNT! EQU 0 (
        echo [X] !NAME! was not found on this PC.
        exit /b 1
    )
    call :VERIFY_RUN !CHAN!
    if errorlevel 1 set "RC=1"
)
exit /b !RC!

:CLI_BACKUPS
set "FOUND=0"
echo.
echo Backups: %BKROOT%
for %%K in (Stable PTB Canary) do (
    if exist "!BKROOT!\%%K\" (
        for %%Z in ("!BKROOT!\%%K\backup_*.zip") do (
            if exist "%%~fZ" (
                echo   %%~nxZ
                echo     %%~tZ   %%~zZ bytes
                set "FOUND=1"
            )
        )
    )
)
if "!FOUND!"=="0" echo   No backups yet.
echo.
exit /b 0

:SELFTEST
echo.
echo Discord Stereo Fix v!CURRENT_VERSION! - self test
echo ----------------------------------------------------------
echo Installer folder : %ROOT%
echo Modules folder   : %MODSRC%
echo Data folder      : %DATA%
echo.
echo Module files:
set "ST=0"
for %%F in (discord_voice.node index.js manifest.json package.json mediapipe.dll) do (
    if exist "!MODSRC!\%%F" (
        echo   [OK] %%F
    ) else (
        echo   [--] %%F  MISSING
        set "ST=1"
    )
)
echo.
echo Tools:
if exist "%SystemRoot%\System32\tar.exe" (echo   [OK] tar.exe) else (echo   [--] tar.exe not found)
where powershell >nul 2>&1
if errorlevel 1 (echo   [--] PowerShell not found) else (echo   [OK] PowerShell)
where choice >nul 2>&1
if errorlevel 1 (echo   [--] choice not found) else (echo   [OK] choice)
echo.
echo Channels:
for %%K in (DISCORD PTB CANARY) do (
    call :PREP %%K
    if !TCOUNT! EQU 0 (
        echo   -- !NAME!  not installed
    ) else (
        echo   -- !NAME!  !TCOUNT! folder^(s^), !PATCHEDN! patched
        for /L %%I in (1,1,!TCOUNT!) do (
            echo        !T_%%I!
            echo        !TA_%%I!  !TV_%%I!
        )
    )
)
echo.
echo Backups:
set "BF=0"
for %%K in (Stable PTB Canary) do (
    if exist "!BKROOT!\%%K\" for %%Z in ("!BKROOT!\%%K\backup_*.zip") do (
        if exist "%%~fZ" (
            echo   %%~nxZ
            set "BF=1"
        )
    )
)
if "!BF!"=="0" echo   none
echo ----------------------------------------------------------
if "!ST!"=="0" (echo Result: OK) else (echo Result: module files missing)
echo.
exit /b !ST!

:VERSIONONLY
echo Discord Stereo Fix installer v%CURRENT_VERSION%
exit /b 0

:HELP
echo.
echo Discord Stereo Fix installer v%CURRENT_VERSION%
echo.
echo Usage:
echo   installer.bat                     Open the menu
echo   installer.bat /install  [channel] Patch one channel or all
echo   installer.bat /restore  [channel] Restore the newest backup
echo   installer.bat /uninstall [channel] Put original files back
echo   installer.bat /verify   [channel] Check installed files
echo   installer.bat /backups            List all backups
echo   installer.bat /selftest           Check this PC and the modules
echo   installer.bat /version            Show the version
echo.
echo Channels: discord ^| ptb ^| canary ^| all
echo Add /y to skip questions.
echo.
exit /b 0

:: ============================================================
:QUIT
echo.
echo   %GRAY%Done. Log: %LOG%%RESET%
echo.
if "%SILENT%"=="0" (
    echo   %GRAY%Press any key to close...%RESET%
    pause >nul
)
endlocal
exit /b 0
