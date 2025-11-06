@echo off
REM ========================================
REM Building PyTorch with RTX 5080 support
REM ========================================
REM
REM Usage: Modify the paths below to match your system, then run this script.
REM
REM IMPORTANT: This script assumes:
REM   - PyTorch source is in: ..\pytorch (relative to this script)
REM   - Python is installed at: PYTHON_PATH (set below)
REM   - CUDA is installed at: CUDA_PATH (set below)
REM   - Visual Studio is installed at: VS_PATH (set below)

setlocal enabledelayedexpansion

REM ========================================
REM CONFIGURATION - Modify these paths
REM ========================================
set "PYTHON_PATH=D:\Program Files\Programming\Python3.10.6\python.exe"
set "CUDA_PATH=C:\Program Files\NVIDIA GPU Computing Toolkit\CUDA\v12.8"
set "VS_PATH=D:\Program Files\Microsoft Visual Studio\2022\Community\VC\Auxiliary\Build\vcvars64.bat"
set "BUILD_DIR=%~dp0.."
set "PYTORCH_DIR=%BUILD_DIR%\pytorch"
set "OUTPUT_FILE=%BUILD_DIR%\build_output.txt"

REM ========================================
REM Environment variables
REM ========================================
set TORCH_CUDA_ARCH_LIST=12.0
set CMAKE_GENERATOR=Ninja
set PATH=%CUDA_PATH%\bin;%PATH%
set CUDA_PATH_V12_8=%CUDA_PATH%
set CMAKE_CUDA_COMPILER=%CUDA_PATH%\bin\nvcc.exe

echo ========================================
echo Building PyTorch with RTX 5080 support
echo ========================================
echo.
echo Configuration:
echo   Python: %PYTHON_PATH%
echo   CUDA: %CUDA_PATH%
echo   PyTorch source: %PYTORCH_DIR%
echo   Output: %OUTPUT_FILE%
echo.
echo Environment variables:
echo   TORCH_CUDA_ARCH_LIST = %TORCH_CUDA_ARCH_LIST%
echo   CMAKE_GENERATOR = %CMAKE_GENERATOR%
echo.

REM Check if PyTorch directory exists
if not exist "%PYTORCH_DIR%" (
    echo ERROR: PyTorch source directory not found: %PYTORCH_DIR%
    echo Please clone PyTorch first: git clone --recursive https://github.com/pytorch/pytorch
    pause
    exit /b 1
)

cd /d "%PYTORCH_DIR%"

echo WARNING: This build may take 2-4 hours!
echo Do NOT close this window during build!
echo.
pause

echo Clearing old CMake cache...
if exist build rmdir /s /q build
if exist .setuptools-cmake-build rmdir /s /q .setuptools-cmake-build

echo Setting up Visual Studio environment...
if not exist "%VS_PATH%" (
    echo WARNING: Visual Studio path not found: %VS_PATH%
    echo Please update VS_PATH in this script.
    pause
)
call "%VS_PATH%"

echo Starting build...
echo Output will be saved to: %OUTPUT_FILE%
echo.

"%PYTHON_PATH%" setup.py install > "%OUTPUT_FILE%" 2>&1

echo.
echo ========================================
echo Build completed!
echo ========================================
echo.
echo Full output saved in: %OUTPUT_FILE%
echo.
echo To verify installation, run: ..\scripts\TEST_PYTORCH.bat
echo.
pause

