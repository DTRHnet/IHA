:: =========================================================
:: FILE: START_IHEART_ASSISTANT.bat
:: =========================================================
@echo off
title iHeart Voice Assistant Installer

:: =========================================================
:: REQUEST ADMIN RIGHTS
:: =========================================================

net session >nul 2>&1

if %errorlevel% neq 0 (
    echo Requesting administrator privileges...
    powershell -Command "Start-Process '%~f0' -Verb RunAs"
    exit /b
)

cd /d "%~dp0"

echo.
echo ========================================================
echo iHeart Local Voice Assistant
echo ========================================================
echo.

:: =========================================================
:: CHECK INTERNET
:: =========================================================

ping google.com -n 1 >nul 2>&1

if %errorlevel% neq 0 (
    echo ERROR: Internet connection required.
    pause
    exit /b
)

:: =========================================================
:: CHECK PYTHON
:: =========================================================

python --version >nul 2>&1

if %errorlevel% neq 0 (

    echo Python not found.
    echo Downloading Python installer...

    powershell -Command ^
    "Invoke-WebRequest -Uri 'https://www.python.org/ftp/python/3.12.3/python-3.12.3-amd64.exe' -OutFile '%temp%\python_installer.exe'"

    if not exist "%temp%\python_installer.exe" (
        echo ERROR: Failed to download Python.
        pause
        exit /b
    )

    echo Installing Python...

    start /wait "" "%temp%\python_installer.exe" ^
    /quiet ^
    InstallAllUsers=1 ^
    PrependPath=1 ^
    Include_test=0

    timeout /t 10 >nul
)

:: =========================================================
:: VERIFY PYTHON
:: =========================================================

python --version >nul 2>&1

if %errorlevel% neq 0 (
    echo ERROR: Python installation failed.
    pause
    exit /b
)

echo Python detected successfully.
echo.

:: =========================================================
:: INSTALL/UPDATE PIP
:: =========================================================

python -m ensurepip --upgrade

python -m pip install --upgrade pip

:: =========================================================
:: INSTALL REQUIRED PACKAGES
:: =========================================================

echo Installing required packages...
echo.

python -m pip install --upgrade ^
playwright ^
speechrecognition ^
pyaudio ^
rapidfuzz

if %errorlevel% neq 0 (
    echo ERROR: Failed installing Python packages.
    pause
    exit /b
)

:: =========================================================
:: INSTALL PLAYWRIGHT CHROME SUPPORT
:: =========================================================

python -m playwright install chrome

if %errorlevel% neq 0 (
    echo ERROR: Failed installing browser support.
    pause
    exit /b
)

:: =========================================================
:: CHECK PYTHON SCRIPT
:: =========================================================

if not exist "%~dp0iheart_assistant.py" (

    echo.
    echo ERROR:
    echo iheart_assistant.py not found.
    echo.
    pause
    exit /b
)

:: =========================================================
:: CREATE STARTUP SHORTCUT OPTION
:: =========================================================

if not exist "%APPDATA%\Microsoft\Windows\Start Menu\Programs\Startup\iHeartAssistant.bat" (

    echo Creating startup shortcut...

    copy "%~f0" "%APPDATA%\Microsoft\Windows\Start Menu\Programs\Startup\iHeartAssistant.bat" >nul

)

:: =========================================================
:: START ASSISTANT
:: =========================================================

echo.
echo Launching assistant...
echo.

python "%~dp0iheart_assistant.py"

pause
