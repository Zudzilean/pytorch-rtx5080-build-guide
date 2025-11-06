@echo off
REM ========================================
REM Check RTX 5080 PyTorch Build Requirements
REM ========================================

echo ========================================
echo Checking RTX 5080 PyTorch Build Requirements
echo ========================================
echo.

set "ERRORS=0"

echo [1/5] Python...
where python >nul 2>&1
if %errorlevel% == 0 (
    python --version
    echo   OK Python found
) else (
    echo   FAIL Python not found
    set /a ERRORS+=1
)

echo.
echo [2/5] Git...
git --version >nul 2>&1
if %errorlevel% == 0 (
    git --version
    echo   OK Git found
) else (
    echo   FAIL Git not found
    echo     Download: https://git-scm.com/download/win
    set /a ERRORS+=1
)

echo.
echo [3/5] CUDA Toolkit...
if defined CUDA_PATH (
    echo   OK CUDA_PATH: %CUDA_PATH%
    if exist "%CUDA_PATH%\bin\nvcc.exe" (
        "%CUDA_PATH%\bin\nvcc.exe" --version | findstr /C:"release"
        echo   OK nvcc.exe found
    ) else (
        echo   WARN nvcc.exe not found
        set /a ERRORS+=1
    )
) else (
    echo   WARN CUDA_PATH environment variable not set
    echo     Need to install CUDA Toolkit 12.8
    echo     Download: https://developer.nvidia.com/cuda-12-8-0-download-archive
    set /a ERRORS+=1
)

echo.
echo [4/5] CMake...
cmake --version >nul 2>&1
if %errorlevel% == 0 (
    cmake --version | findstr /C:"version"
    echo   OK CMake found
) else (
    echo   WARN CMake not found
    echo     Install: winget install Kitware.CMake
    set /a ERRORS+=1
)

echo.
echo [5/5] Ninja...
ninja --version >nul 2>&1
if %errorlevel% == 0 (
    ninja --version
    echo   OK Ninja found
) else (
    echo   WARN Ninja not found
    echo     Download: https://ninja-build.org/
    set /a ERRORS+=1
)

echo.
echo ========================================
if %ERRORS% == 0 (
    echo All requirements met!
) else (
    echo Found %ERRORS% missing requirement(s)
)
echo ========================================
pause

