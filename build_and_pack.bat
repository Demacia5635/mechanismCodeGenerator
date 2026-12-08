@echo off
cd /d "%~dp0"

call flutter build windows --release

if errorlevel 1 (
    echo ERROR: Flutter build failed.
    pause
    exit /b 1
)

set ISCC_PATH=
if exist "C:\Program Files (x86)\Inno Setup 6\ISCC.exe" set ISCC_PATH="C:\Program Files (x86)\Inno Setup 6\ISCC.exe"
if exist "C:\Program Files\Inno Setup 6\ISCC.exe" set ISCC_PATH="C:\Program Files\Inno Setup 6\ISCC.exe"
if exist "%LOCALAPPDATA%\Programs\Inno Setup 6\ISCC.exe" set ISCC_PATH="%LOCALAPPDATA%\Programs\Inno Setup 6\ISCC.exe"

if defined ISCC_PATH (
    %ISCC_PATH% installer.iss
    if errorlevel 1 (
        echo ERROR: Installer compilation failed.
        pause
        exit /b 1
    )
    echo Build and packaging completed successfully.
) else (
    echo ERROR: ISCC.exe not found. Please open installer.iss and compile manually.
)

pause