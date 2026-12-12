@echo off
chcp 65001 >nul
setlocal
title NMU Campus Lost and Found - App Launcher

REM Ensure working directory is this script's directory, handling spaces in path
cd /d "%~dp0"

echo =====================================================================
echo           NMU Campus Lost and Found Mobile App Launcher
echo =====================================================================
echo.

REM 1. Check if Node.js is already available in PATH
where node >nul 2>&1
if %ERRORLEVEL% EQU 0 goto NODE_FOUND

REM Check standard 64-bit Program Files
if not exist "C:\Program Files\nodejs\node.exe" goto CHECK_PF_X86
set "PATH=C:\Program Files\nodejs;%PATH%"
goto NODE_FOUND

:CHECK_PF_X86
REM Check 32-bit Program Files
if not exist "C:\Program Files (x86)\nodejs\node.exe" goto CHECK_LOCALAPPDATA
set "PATH=C:\Program Files (x86)\nodejs;%PATH%"
goto NODE_FOUND

:CHECK_LOCALAPPDATA
REM Check LocalAppData Programs
if not exist "%LOCALAPPDATA%\Programs\node\node.exe" goto CHECK_LOCALAPPDATA_NODEJS
set "PATH=%LOCALAPPDATA%\Programs\node;%PATH%"
goto NODE_FOUND

:CHECK_LOCALAPPDATA_NODEJS
if not exist "%LOCALAPPDATA%\Programs\nodejs\node.exe" goto CHECK_APPDATA_NVM
set "PATH=%LOCALAPPDATA%\Programs\nodejs;%PATH%"
goto NODE_FOUND

:CHECK_APPDATA_NVM
if not exist "%APPDATA%\nvm\nodejs\node.exe" goto CHECK_APPDATA_NPM
set "PATH=%APPDATA%\nvm\nodejs;%PATH%"
goto NODE_FOUND

:CHECK_APPDATA_NPM
if not exist "%APPDATA%\npm\node.exe" goto CHECK_NVM_ROOT
set "PATH=%APPDATA%\npm;%PATH%"
goto NODE_FOUND

:CHECK_NVM_ROOT
if not exist "C:\nvm\nodejs\node.exe" goto NODE_MISSING
set "PATH=C:\nvm\nodejs;%PATH%"
goto NODE_FOUND

:NODE_FOUND
REM Add project local binaries to PATH so expo can be called directly or via npx
set "PATH=%~dp0node_modules\.bin;%PATH%"

echo [OK] Node.js is detected:
call node -v
call npm -v
echo.

REM 2. Verify dependencies and Expo CLI are properly installed
if not exist "%~dp0node_modules\.bin\expo.cmd" goto INSTALL_DEPS
if not exist "%~dp0node_modules\expo\bin\cli" goto INSTALL_DEPS
goto LAUNCH_MENU

:INSTALL_DEPS
echo =====================================================================
echo [INFO] Expo or dependencies are missing. Installing node_modules...
echo        جاري تثبيت حزم ومكتبات المشروع بالكامل...
echo =====================================================================
echo.
set NODE_TLS_REJECT_UNAUTHORIZED=0
call npm install --legacy-peer-deps --strict-ssl=false
if %ERRORLEVEL% NEQ 0 goto INSTALL_ERROR

echo.
echo [OK] Dependencies installed successfully.
echo.
goto LAUNCH_MENU

:INSTALL_ERROR
echo.
echo =====================================================================
echo [ERROR] Failed to install dependencies!
echo         فشل في تثبيت المكتبات. يرجى التأكد من اتصال الإنترنت والمحاولة ثانية.
echo =====================================================================
echo.
echo Window will remain open. Press any key to exit...
pause
exit /b 1

:LAUNCH_MENU
echo =====================================================================
echo             NMU Campus Lost and Found Mobile App
echo =====================================================================
echo.
echo Select how you want to launch the project:
echo.
echo   [1] Android / iOS - Expo Go - Scan QR code with your mobile phone [Default]
echo   [2] Web Browser   - Preview inside your web browser
echo   [3] Android Emulator - Launch on connected Android emulator or device
echo   [4] Reinstall Dependencies - npm install --legacy-peer-deps
echo   [5] Exit
echo.
echo =====================================================================
set "LAUNCH_OPTION=1"
set /p "LAUNCH_OPTION=Enter your choice [1-5] and press Enter [default is 1]: "
set "LAUNCH_OPTION=%LAUNCH_OPTION: =%"
if "%LAUNCH_OPTION%"=="" set "LAUNCH_OPTION=1"

if "%LAUNCH_OPTION%"=="1" goto RUN_EXPO_GO
if "%LAUNCH_OPTION%"=="2" goto RUN_WEB
if "%LAUNCH_OPTION%"=="3" goto RUN_EMULATOR
if "%LAUNCH_OPTION%"=="4" goto FORCE_INSTALL
if "%LAUNCH_OPTION%"=="5" goto EXIT_SCRIPT

echo.
echo Invalid choice "%LAUNCH_OPTION%". Starting default option [1] Expo Go...
goto RUN_EXPO_GO

:RUN_EXPO_GO
cls
echo =====================================================================
echo Starting Expo Development Server for Expo Go...
echo 1. Open Expo Go app on your Android or iPhone.
echo 2. Scan the QR code that appears below.
echo =====================================================================
echo.
call npx expo start -c
if %ERRORLEVEL% NEQ 0 goto SERVER_ERROR
goto RETURN_MENU

:RUN_WEB
cls
echo =====================================================================
echo Starting Expo Web Preview...
echo Press 'w' in terminal if browser does not open automatically.
echo =====================================================================
echo.
call npx expo start --web -c
if %ERRORLEVEL% NEQ 0 goto SERVER_ERROR
goto RETURN_MENU

:RUN_EMULATOR
cls
echo =====================================================================
echo Starting on Android Emulator...
echo Note: Make sure an emulator or device is running and visible via adb.
echo =====================================================================
echo.
call npx expo start --android -c
if %ERRORLEVEL% NEQ 0 goto SERVER_ERROR
goto RETURN_MENU

:SERVER_ERROR
echo.
echo =====================================================================
echo [ERROR] The development server encountered an issue or was stopped.
echo =====================================================================
goto RETURN_MENU

:FORCE_INSTALL
cls
echo =====================================================================
echo Reinstalling dependencies: npm install --legacy-peer-deps ...
echo =====================================================================
echo.
set NODE_TLS_REJECT_UNAUTHORIZED=0
call npm install --legacy-peer-deps --strict-ssl=false
echo.
goto RETURN_MENU

:RETURN_MENU
echo.
echo Press any key to return to menu...
pause >nul
cls
goto LAUNCH_MENU

:NODE_MISSING
echo =====================================================================
echo [ERROR] Node.js is NOT installed or NOT detected on this computer!
echo         تنبيه: Node.js غير مثبت أو غير متعرف عليه في النظام!
echo =====================================================================
echo.
echo To run this React Native / Expo application, Node.js is required.
echo.
echo Required Steps:
echo   1. Download and install Node.js [LTS version] from:
echo      https://nodejs.org/
echo   2. Run the Node.js installer and follow the setup wizard.
echo   3. After installation completes, double-click this start.bat file again.
echo.
echo =====================================================================
echo Press any key to open the Node.js download website in your browser...
pause >nul
start https://nodejs.org/
echo.
echo The terminal will remain open for your inspection.
echo Press any key to exit when you are ready...
pause >nul
exit /b 1

:EXIT_SCRIPT
exit /b 0
