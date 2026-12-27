@echo off
setlocal EnableDelayedExpansion

if not exist "%~dp0batch.config.json" (
    echo [ERROR] batch.config.json not found!
    echo Copy batch.config.example.json to batch.config.json and set your local paths first.
    pause
    exit /b 1
)

:: Test that batch.config.json is valid JSON first
powershell -NoProfile -Command "Get-Content -Raw '%~dp0batch.config.json' | ConvertFrom-Json | Out-Null"
if errorlevel 1 (
    echo.
    echo [ERROR] batch.config.json has a JSON syntax error! Check for missing commas or quotes.
    pause
    exit /b 1
)

for /f "usebackq tokens=1,* delims==" %%A in (`powershell -NoProfile -Command "(Get-Content -Raw '%~dp0batch.config.json' | ConvertFrom-Json).PSObject.Properties | ForEach-Object { $_.Name + '=' + $_.Value }"`) do set "%%A=%%B"

if "!SKYRIM_DIR:~-1!"=="\" set "SKYRIM_DIR=!SKYRIM_DIR:~0,-1!"
set "DID_SYNC=0"

:: =======================================================
:: 1. Copy Nemesis Behavior Files
:: =======================================================
if not "!NEMESIS_REPO_DIR!"=="" if not "!NEMESIS_DEST_DIR!"=="" (
    if "!NEMESIS_REPO_DIR:~0,1!"=="\" set "NEMESIS_REPO_DIR=!NEMESIS_REPO_DIR:~1!"
    if "!NEMESIS_REPO_DIR:~-1!"=="\" set "NEMESIS_REPO_DIR=!NEMESIS_REPO_DIR:~0,-1!"
    if "!NEMESIS_DEST_DIR:~0,1!"=="\" set "NEMESIS_DEST_DIR=!NEMESIS_DEST_DIR:~1!"
    if "!NEMESIS_DEST_DIR:~-1!"=="\" set "NEMESIS_DEST_DIR=!NEMESIS_DEST_DIR:~0,-1!"

    set "NEM_SRC=%~dp0!NEMESIS_REPO_DIR!"
    if "!NEMESIS_DEST_DIR:~1,1!"==":" (
        set "NEM_DEST=!NEMESIS_DEST_DIR!"
    ) else (
        set "NEM_DEST=!SKYRIM_DIR!\!NEMESIS_DEST_DIR!"
    )

    if not exist "!NEM_SRC!\" (
        echo [ERROR] Nemesis source folder not found at "!NEM_SRC!"!
        pause
        exit /b 1
    )

    echo [1/2] Syncing Nemesis files...
    echo       From: "!NEM_SRC!"
    echo       To:   "!NEM_DEST!"
    xcopy /E /I /Y "!NEM_SRC!\*" "!NEM_DEST!\" >nul
    if errorlevel 1 (
        echo [ERROR] Failed to copy Nemesis files!
        pause
        exit /b 1
    )
    set "DID_SYNC=1"
)

:: =======================================================
:: 2. Copy Animation (.hkx) Files
:: =======================================================
if not "!ANIM_REPO_DIR!"=="" if not "!ANIM_DEST_DIR!"=="" (
    if "!ANIM_REPO_DIR:~0,1!"=="\" set "ANIM_REPO_DIR=!ANIM_REPO_DIR:~1!"
    if "!ANIM_REPO_DIR:~-1!"=="\" set "ANIM_REPO_DIR=!ANIM_REPO_DIR:~0,-1!"
    if "!ANIM_DEST_DIR:~0,1!"=="\" set "ANIM_DEST_DIR=!ANIM_DEST_DIR:~1!"
    if "!ANIM_DEST_DIR:~-1!"=="\" set "ANIM_DEST_DIR=!ANIM_DEST_DIR:~0,-1!"

    set "ANIM_SRC=%~dp0!ANIM_REPO_DIR!"
    if "!ANIM_DEST_DIR:~1,1!"==":" (
        set "ANIM_DEST=!ANIM_DEST_DIR!"
    ) else (
        set "ANIM_DEST=!SKYRIM_DIR!\!ANIM_DEST_DIR!"
    )

    if not exist "!ANIM_SRC!\" (
        echo [ERROR] Animation source folder not found at "!ANIM_SRC!"!
        pause
        exit /b 1
    )

    echo [2/2] Syncing Animations...
    echo       From: "!ANIM_SRC!"
    echo       To:   "!ANIM_DEST!"
    xcopy /E /I /Y "!ANIM_SRC!\*" "!ANIM_DEST!\" >nul
    if errorlevel 1 (
        echo [ERROR] Failed to copy Animation files!
        pause
        exit /b 1
    )
    set "DID_SYNC=1"
)

if "!DID_SYNC!"=="0" (
    echo [INFO] Nemesis and Animation paths are empty in batch.config.json. Nothing to sync.
    pause
    exit /b 0
)

echo.
echo [SUCCESS] Nemesis and Animation files synced! Remember to launch Nemesis Behavior Engine.
pause
exit /b 0
