@echo off
if not exist "%~dp0batch.config.json" (
    echo [ERROR] batch.config.json not found!
    echo Copy batch.config.example.json to batch.config.json and set your local paths first.
    pause
    exit /b 1
)
for /f "usebackq tokens=1,* delims==" %%A in (`powershell -NoProfile -Command "(Get-Content -Raw '%~dp0batch.config.json' | ConvertFrom-Json).PSObject.Properties | ForEach-Object { $_.Name + '=' + $_.Value }"`) do set "%%A=%%B"

:: Fallback to "Scripts" if SCRIPTS_SUBFOLDER is not set in batch.config.json
if "%SCRIPTS_SUBFOLDER%"=="" set "SCRIPTS_SUBFOLDER=Scripts"
set "REPO_SRC=%~dp0%SCRIPTS_SUBFOLDER%"

if not exist "%REPO_SRC%\" (
    echo [ERROR] Scripts folder not found at "%REPO_SRC%"!
    echo Check SCRIPTS_SUBFOLDER in batch.config.json.
    pause
    exit /b 1
)

set "DATA_SRC=%SKYRIM_DIR%\Data\Source\Scripts"
set "LEGACY_SRC=%SKYRIM_DIR%\Data\Scripts\Source"
set "DATA_PEX=%SKYRIM_DIR%\Data\Scripts"
set "COMPILER=%SKYRIM_DIR%\Papyrus Compiler\PapyrusCompiler.exe"
set "FLAGS=%DATA_SRC%\TESV_Papyrus_Flags.flg"

set "IMPORTS=%DATA_SRC%"
if exist "%LEGACY_SRC%\" set "IMPORTS=%IMPORTS%;%LEGACY_SRC%"

:: Single File Mode (Notepad++ shortcut — fast script compile only)
if not "%~1"=="" (
    if /I not "%~x1"==".psc" (
        echo [ERROR] "%~nx1" is not a .psc file! Switch to a .psc tab first.
        pause
        exit /b 1
    )
    copy /Y "%~1" "%DATA_SRC%\%~nx1"
    if exist "%LEGACY_SRC%\" copy /Y "%~1" "%LEGACY_SRC%\%~nx1"
    "%COMPILER%" "%~1" -f="%FLAGS%" -i="%IMPORTS%" -o="%DATA_PEX%"
    if errorlevel 1 (
        pause
        exit /b 1
    )
    timeout /t 1 >nul
    exit /b 0
)

:: Batch Mode (double-click compile_all.bat — compiles all scripts & exports ESP to CK_Values)
xcopy /Y "%REPO_SRC%\*.psc" "%DATA_SRC%\"
if exist "%LEGACY_SRC%\" xcopy /Y "%REPO_SRC%\*.psc" "%LEGACY_SRC%\"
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
