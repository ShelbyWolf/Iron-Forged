@echo off
if not exist "%~dp0batch.config.json" (
    echo [ERROR] batch.config.json not found!
    echo Copy batch.config.example.json to batch.config.json and set your local paths first.
    pause
    exit /b 1
)
for /f "usebackq tokens=1,* delims==" %%A in (`powershell -NoProfile -Command "(Get-Content -Raw '%~dp0batch.config.json' | ConvertFrom-Json).PSObject.Properties | ForEach-Object { $_.Name + '=' + $_.Value }"`) do set "%%A=%%B"

:: Clean up accidental slashes and default to Scripts
if "%SKYRIM_DIR:~-1%"=="\" set "SKYRIM_DIR=%SKYRIM_DIR:~0,-1%"
if "%SCRIPTS_DIR%"=="" set "SCRIPTS_DIR=Scripts"
if "%SCRIPTS_DIR:~0,1%"=="\" set "SCRIPTS_DIR=%SCRIPTS_DIR:~1%"
if "%SCRIPTS_DIR:~-1%"=="\" set "SCRIPTS_DIR=%SCRIPTS_DIR:~0,-1%"

set "REPO_SRC=%~dp0%SCRIPTS_DIR%"
set "DATA_SRC=%SKYRIM_DIR%\Data\Source\Scripts"
set "LEGACY_SRC=%SKYRIM_DIR%\Data\Scripts\Source"
set "DATA_PEX=%SKYRIM_DIR%\Data\Scripts"
set "COMPILER=%SKYRIM_DIR%\Papyrus Compiler\PapyrusCompiler.exe"

set "FLAGS=%DATA_SRC%\TESV_Papyrus_Flags.flg"
if not exist "%FLAGS%" if exist "%LEGACY_SRC%\TESV_Papyrus_Flags.flg" set "FLAGS=%LEGACY_SRC%\TESV_Papyrus_Flags.flg"

if not exist "%DATA_SRC%\" mkdir "%DATA_SRC%"

set "IMPORTS=%DATA_SRC%"
if exist "%LEGACY_SRC%\" set "IMPORTS=%IMPORTS%;%LEGACY_SRC%"
if exist "%REPO_SRC%\" set "IMPORTS=%IMPORTS%;%REPO_SRC%"

:: Single File Mode (Notepad++ shortcut — fast script compile only)
if not "%~1"=="" (
    if /I not "%~x1"==".psc" (
        echo [ERROR] "%~nx1" is not a .psc file! Switch to a .psc tab first.
        pause
        exit /b 1
    )
    copy /Y "%~1" "%DATA_SRC%\%~nx1" >nul
    if exist "%LEGACY_SRC%\" copy /Y "%~1" "%LEGACY_SRC%\%~nx1" >nul
    "%COMPILER%" "%~1" -f="%FLAGS%" -i="%IMPORTS%" -o="%DATA_PEX%"
    if errorlevel 1 (
        pause
        exit /b 1
    )
    timeout /t 1 >nul
    exit /b 0
)

:: Batch Mode (double-click compile_all.bat — compiles all scripts & exports ESP to CK_Values)
if not exist "%REPO_SRC%\" (
    echo [ERROR] Folder not found at "%REPO_SRC%"!
    echo Check SCRIPTS_DIR in batch.config.json.
    pause
    exit /b 1
)

xcopy /Y "%REPO_SRC%\*.psc" "%DATA_SRC%\" >nul
if exist "%LEGACY_SRC%\" xcopy /Y "%REPO_SRC%\*.psc" "%LEGACY_SRC%\" >nul
set "FAILED=0"
for %%f in ("%REPO_SRC%\*.psc") do (
    "%COMPILER%" "%%f" -f="%FLAGS%" -i="%IMPORTS%" -o="%DATA_PEX%"
    if errorlevel 1 set "FAILED=1"
)

if "%FAILED%"=="1" (
    pause
    exit /b 1
)

"%SPRIGGIT%" serialize --InputPath "%SKYRIM_DIR%\Data\%ESP_NAME%" --OutputPath "%~dp0CK_Values" --GameRelease SkyrimSE --PackageName %SPRIGGIT_PKG% --PackageVersion %SPRIGGIT_VER%
if errorlevel 1 (
    echo [ERROR] Spriggit serialize failed!
    pause
    exit /b 1
)

timeout /t 1 >nul
exit /b 0
