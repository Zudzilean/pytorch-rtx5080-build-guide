@echo off
REM ========================================
REM Testing PyTorch Installation
REM ========================================

setlocal

REM ========================================
REM CONFIGURATION - Modify this path
REM ========================================
set "PYTHON_PATH=D:\Program Files\Programming\Python3.10.6\python.exe"

echo ========================================
echo Testing PyTorch Installation
echo ========================================
echo.

"%PYTHON_PATH%" -c "import torch; print('PyTorch version:', torch.__version__); print('CUDA available:', torch.cuda.is_available()); print('CUDA version:', torch.version.cuda if torch.cuda.is_available() else 'N/A'); print('GPU count:', torch.cuda.device_count() if torch.cuda.is_available() else 0); print('')" 2>&1

if %errorlevel% equ 0 (
    echo.
    echo Testing GPU...
    "%PYTHON_PATH%" -c "import torch; print('GPU name:', torch.cuda.get_device_name(0) if torch.cuda.is_available() else 'N/A'); print('GPU compute capability:', torch.cuda.get_device_capability(0) if torch.cuda.is_available() else 'N/A'); print('')" 2>&1
    
    echo.
    echo Testing CUDA tensor...
    "%PYTHON_PATH%" -c "import torch; x = torch.randn(2, 3).cuda() if torch.cuda.is_available() else torch.randn(2, 3); print('Tensor device:', x.device); print('Tensor created successfully!')" 2>&1
    
    echo.
    echo ========================================
    echo SUCCESS: PyTorch is working correctly!
    echo ========================================
) else (
    echo.
    echo ========================================
    echo ERROR: Failed to import PyTorch!
    echo ========================================
)

echo.
pause

