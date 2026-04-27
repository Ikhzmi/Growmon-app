@echo off
REM Script untuk menjalankan integration tests di Windows
REM Usage: scripts\run_integration_tests.bat [test_file] [device_id]

setlocal enabledelayedexpansion

echo ========================================
echo   Growmon Integration Tests Runner
echo ========================================
echo.

REM Check if Flutter is installed
where flutter >nul 2>nul
if %errorlevel% neq 0 (
    echo [ERROR] Flutter tidak ditemukan. Install Flutter terlebih dahulu.
    exit /b 1
)

echo [OK] Flutter ditemukan
flutter --version | findstr /C:"Flutter"

REM Get test file argument (optional)
set TEST_FILE=%1
if "%TEST_FILE%"=="" set TEST_FILE=integration_test

set DEVICE_ID=%2

REM Check connected devices
echo.
echo [INFO] Checking connected devices...
flutter devices

if "%DEVICE_ID%"=="" (
    echo.
    echo [WARNING] Device ID tidak dispesifikasikan. Menggunakan device default.
) else (
    echo.
    echo [OK] Menggunakan device: %DEVICE_ID%
)

REM Clean and get dependencies
echo.
echo [INFO] Getting dependencies...
flutter pub get

REM Run integration tests
echo.
echo ========================================
echo   Running Integration Tests
echo ========================================
echo.

if "%DEVICE_ID%"=="" (
    flutter test %TEST_FILE% --verbose
) else (
    flutter test %TEST_FILE% --device-id=%DEVICE_ID% --verbose
)

if %errorlevel% equ 0 (
    echo.
    echo ========================================
    echo   [SUCCESS] All Tests PASSED
    echo ========================================
) else (
    echo.
    echo ========================================
    echo   [FAILED] Some Tests FAILED
    echo ========================================
    exit /b 1
)

endlocal
