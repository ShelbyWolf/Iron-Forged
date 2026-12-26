@echo off
if not exist "%~dp0batch.config.json" (
    echo [ERROR] batch.config.json not found!
    echo Copy batch.config.example.json to batch.config.json and set your local paths first.
    pause
    exit /b 1
)
for /f "usebackq tokens=1,* delims==" %%A in (`powershell -NoProfile -Command "(Get-Content -Raw '%~dp0batch.config.json' | ConvertFrom-Json).PSObject.Properties | ForEach-Object { $_.Name + '=' + $_.Value }"`) do set "%%A=%%B"

set "INPUT_YAML=%~dp0CK_Values"
set "LIVE_ESP=%SKYRIM_DIR%\Data\%ESP_NAME%"
set "TEST_ESP=%~dp0SIFB_TestRebuild.esp"

if not exist "%INPUT_YAML%\" (
    echo [ERROR] CK_Values folder not found! Run compile_all.bat first.
    pause
    exit /b 1
)

echo =======================================================
echo   Spriggit ESP Rebuilder (from CK_Values YAML)
echo =======================================================
echo   [T] Test rebuild to local SIFB_TestRebuild.esp (Safe)
echo   [R] Restore directly to Skyrim Data\%ESP_NAME% (Backs up old ESP first)
echo   [C] Cancel
echo =======================================================
choice /C TRC /N /M "Choose [T], [R], or [C]: "

if errorlevel 3 exit /b 0
if errorlevel 2 goto :restore_live
if errorlevel 1 goto :test_rebuild

:test_rebuild
echo.
echo Building test ESP at "%TEST_ESP%"...
"%SPRIGGIT%" deserialize --InputPath "%INPUT_YAML%" --OutputPath "%TEST_ESP%" --PackageName %SPRIGGIT_PKG% --PackageVersion %SPRIGGIT_VER%
if errorlevel 1 (
    echo [ERROR] Spriggit test deserialize failed!
    pause
    exit /b 1
)
echo.
echo [SUCCESS] Created "%TEST_ESP%"! Open it in SSEEdit to verify, then delete it.
pause
exit /b 0

:restore_live
echo.
if exist "%LIVE_ESP%" (
    copy /Y "%LIVE_ESP%" "%LIVE_ESP%.before_restore.bak" >nul
    echo Backed up current %ESP_NAME% to %ESP_NAME%.before_restore.bak
)
echo Rebuilding "%LIVE_ESP%" from CK_Values...
"%SPRIGGIT%" deserialize --InputPath "%INPUT_YAML%" --OutputPath "%LIVE_ESP%" --PackageName %SPRIGGIT_PKG% --PackageVersion %SPRIGGIT_VER%
if errorlevel 1 (
    echo [ERROR] Spriggit restore failed! Your backup is at %ESP_NAME%.before_restore.bak
    pause
    exit /b 1
)
echo.
echo [SUCCESS] %ESP_NAME% has been rebuilt into Skyrim Data!
echo Tip: Double-click compile_all.bat next so all .pex scripts are compiled too.
pause
exit /b 0
