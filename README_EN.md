# PyTorch RTX 5080 (Blackwell sm_120) Build Guide for Windows

> **English Version:** [README_EN.md](README_EN.md) | **中文版本：** [README.md](README.md)

## 🎉 Success Story

This repository documents the complete process of building PyTorch from source with RTX 5080 (Blackwell, sm_120) architecture support on Windows.

**Tested Environment:**
- GPU: NVIDIA GeForce RTX 5080 Laptop GPU
- CUDA: 12.8
- Python: 3.10.6
- OS: Windows 10/11
- Visual Studio: 2022 Community
- CMake: 3.29.6
- Build System: Ninja

**Verification Results:**
- ✅ PyTorch successfully recognizes RTX 5080
- ✅ GPU compute capability: (12, 0) - sm_120
- ✅ CUDA tensor operations work correctly
- ✅ Stable Diffusion WebUI successfully uses GPU acceleration

---

## 📋 Table of Contents

- [Problem Background](#problem-background)
- [Solution Overview](#solution-overview)
- [Prerequisites](#prerequisites)
- [Detailed Steps](#detailed-steps)
- [Issues and Solutions](#issues-and-solutions)
- [File Descriptions](#file-descriptions)
- [Verification](#verification)
- [Acknowledgments](#acknowledgments)

---

## 🔍 Problem Background

### Core Issue

The RTX 5080 uses NVIDIA's Blackwell architecture with CUDA compute capability **sm_120 (12.0)**. Official PyTorch pre-built versions (including nightly builds) currently **do not support** this architecture, causing:

1. PyTorch cannot use RTX 5080 GPU
2. Error: `RuntimeError: CUDA error: no kernel image is available for execution on the device`
3. Applications like Stable Diffusion WebUI cannot use GPU acceleration

### Why Build from Source?

PyTorch needs to compile CUDA kernels for each GPU architecture. Official pre-built versions don't include kernels for sm_120, so we must build from source and add support.

---

## 💡 Solution Overview

We used a community-provided patch ([pytorch-rtx5080-support](https://github.com/kentstone84/pytorch-rtx5080-support)) and fixed issues in the patch to successfully compile PyTorch with RTX 5080 support.

**Key Steps:**
1. Clone PyTorch source and patch repository
2. Apply patch to PyTorch's CMake configuration
3. **Fix regex issue in the patch** (support two-digit version numbers)
4. Configure complete build environment
5. Build PyTorch from source

---

## 📦 Prerequisites

### Required Software

1. **Python 3.10.6** (or other 3.10.x versions)
   - Download: https://www.python.org/downloads/
   - Ensure it's added to PATH

2. **CUDA Toolkit 12.8**
   - Download: https://developer.nvidia.com/cuda-downloads
   - Verify after installation: `nvcc --version`

3. **Visual Studio 2022 Community** (or Build Tools)
   - Download: https://visualstudio.microsoft.com/
   - Required components:
     - Desktop development with C++
     - Windows 10/11 SDK
     - CMake tools for Windows

4. **CMake 3.29.6** (stable version, avoid 4.x preview)
   - Download: https://cmake.org/download/
   - Add to PATH

5. **Ninja Build System**
   - Download: https://ninja-build.org/
   - Add to PATH

6. **Git**
   - Download: https://git-scm.com/download/win
   - Configure long path support: `git config --global core.longpaths true`

### System Requirements

- **Windows 10/11** (64-bit)
- **At least 50GB free disk space** (PyTorch source and build artifacts)
- **At least 16GB RAM** (32GB recommended)
- **Windows long path support enabled** (see `scripts/enable-long-paths.ps1`)

---

## 🚀 Detailed Steps

### Step 1: Preparation

```powershell
# 1. Create build directory
mkdir "D:\Program Files\pytorch-build"
cd "D:\Program Files\pytorch-build"

# 2. Enable Windows long path support (requires admin)
.\scripts\enable-long-paths.ps1

# 3. Configure Git long path support
git config --global core.longpaths true
```

### Step 2: Clone Source and Patch

```powershell
# Clone PyTorch source (this may take some time, ~1GB+)
git clone --recursive https://github.com/pytorch/pytorch.git

# Clone RTX 5080 support patch
git clone https://github.com/kentstone84/pytorch-rtx5080-support.git
```

### Step 3: Apply Patch

```powershell
cd pytorch

# Apply patch manually (see patches/README.md for details)
```

**Important:** We fixed an issue in the patch, see [Issues and Solutions](#issues-and-solutions).

### Step 4: Fix Patch Issue

The patch's regex cannot match two-digit version numbers (`12.0`). Manual fix required:

**File:** `pytorch/cmake/Modules_CUDA_fix/upstream/FindCUDA/select_compute_arch.cmake`

**Fix Location:** Line 200

**Original Code:**
```cmake
if(arch_name MATCHES "^([0-9]\\.[0-9]a?(\\([0-9]\\.[0-9]\\))?)$")
```

**Fixed:**
```cmake
if(arch_name MATCHES "^([0-9]+\\.[0-9]a?(\\([0-9]+\\.[0-9]\\))?)$")
```

**Explanation:** Change `[0-9]` to `[0-9]+` to support multi-digit version numbers.

### Step 5: Run Build Script

```cmd
cd "D:\Program Files\pytorch-build"
START_BUILD.bat
```

Or use PowerShell:

```powershell
cd "D:\Program Files\pytorch-build"
Set-ExecutionPolicy -ExecutionPolicy Bypass -Scope Process -Force
.\START_BUILD_PS.ps1
```

**Build Time:** Approximately 2-4 hours (depends on CPU performance)

**Output File:** `build_output.txt` (saved in build directory)

### Step 6: Verify Installation

```cmd
.\TEST_PYTORCH.bat
```

Expected output:
```
PyTorch version: 2.5.0a0+git32f585d
CUDA available: True
CUDA version: 12.8
GPU count: 1
GPU name: NVIDIA GeForce RTX 5080 Laptop GPU
GPU compute capability: (12, 0)
```

---

## 🐛 Issues and Solutions

### Issue 1: CMake Cannot Find CUDA Toolset

**Error:**
```
CMake Error: No CUDA toolset found.
```

**Solution:**
1. Use Ninja build system instead of Visual Studio generator
2. Call `vcvars64.bat` in build script to initialize Visual Studio environment
3. Ensure CMake version is stable (3.29.6), avoid 4.x preview

### Issue 2: Patch Cannot Recognize "12.0" Architecture

**Error:**
```
CMake Error: Unknown CUDA Architecture Name 12.0
```

**Cause:** Regex only matches single-digit version numbers (like `3.5`, `9.0`), cannot match `12.0`.

**Solution:** Modify regex, change `[0-9]` to `[0-9]+`.

### Issue 3: Git Clone Filename Too Long

**Error:**
```
error: unable to create file ... Filename too long
```

**Solution:**
1. Enable Windows long path support (see `scripts/enable-long-paths.ps1`)
2. Configure Git: `git config --global core.longpaths true`

### Issue 4: PowerShell Execution Policy Restriction

**Error:**
```
Cannot load file because script execution is disabled on this system
```

**Solution:**
```powershell
Set-ExecutionPolicy -ExecutionPolicy Bypass -Scope Process -Force
```

### Issue 5: Python Environment Mismatch

**Problem:** Dependencies installed for Python 3.11, but script uses Python 3.10.6.

**Solution:** Ensure all operations use the same Python version.

---

## 📁 File Descriptions

### Build Scripts

- **`START_BUILD.bat`** - Windows batch build script (recommended)
- **`START_BUILD_PS.ps1`** - PowerShell build script

### Utility Scripts

- **`check-requirements.bat`** / **`check-requirements.ps1`** - Check system requirements
- **`enable-long-paths.ps1`** - Enable Windows long path support
- **`TEST_PYTORCH.bat`** - Verify PyTorch installation

### Patch Files

- **`patches/select_compute_arch_fix.diff`** - Fixed patch file
- **`patches/README.md`** - Patch application instructions

### Documentation

- **`README.md`** - This file (Chinese version)
- **`README_EN.md`** - English version
- **`QUICKSTART.md`** - Quick start guide

---

## ✅ Verification

Run test script:

```cmd
.\TEST_PYTORCH.bat
```

Or verify in Python:

```python
import torch

print(f"PyTorch version: {torch.__version__}")
print(f"CUDA available: {torch.cuda.is_available()}")
print(f"CUDA version: {torch.version.cuda}")
print(f"GPU count: {torch.cuda.device_count()}")

if torch.cuda.is_available():
    print(f"GPU name: {torch.cuda.get_device_name(0)}")
    print(f"GPU compute capability: {torch.cuda.get_device_capability(0)}")
    
    # Test CUDA tensor
    x = torch.randn(2, 3).cuda()
    print(f"Tensor device: {x.device}")
    print("✅ CUDA tensor test passed!")
```

**Expected Output:**
- `CUDA available: True`
- `GPU compute capability: (12, 0)` ← Key! This indicates sm_120 support is successful

---

## 🎯 Using the Compiled PyTorch

### In Stable Diffusion WebUI

1. Ensure `webui-user.bat` uses correct Python path
2. Remove `--skip-torch-cuda-test` parameter (no longer needed)
3. Remove `--use-cpu all --no-half` parameters (can now use GPU)
4. Run `webui-user.bat`

### In Other Projects

The compiled PyTorch is installed in your Python environment and can be used directly:

```python
import torch

# Automatically uses RTX 5080
device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
```

---

## 📝 Technical Details

### What Does the Patch Do?

1. **Add Architecture Definition:**
   - Add "Blackwell" to `CUDA_KNOWN_GPU_ARCHITECTURES`
   - Add "12.0" to `CUDA_COMMON_GPU_ARCHITECTURES`

2. **Add Architecture Processing Logic:**
   ```cmake
   elseif(${arch_name} STREQUAL "Blackwell")
     set(arch_bin 12.0)
     set(arch_ptx 12.0)
   ```

3. **Fix Regex:**
   - Support recognizing "12.0" format architecture version numbers

### Why Fix the Patch?

The original patch had two issues:
1. Only added architecture name, but didn't handle architecture recognition logic (fixed by patch)
2. Regex cannot match two-digit version numbers (we manually fixed)

---

## 🙏 Acknowledgments

- **Patch Provider:** [kentstone84/pytorch-rtx5080-support](https://github.com/kentstone84/pytorch-rtx5080-support)
- **PyTorch Team:** Excellent deep learning framework
- **NVIDIA:** Powerful GPU hardware and CUDA platform

---

## 📄 License

Scripts and documentation in this repository follow MIT License. PyTorch itself follows BSD License.

---

## ⚠️ Disclaimer

This guide is based on personal experience and does not guarantee success in all environments. The author is not responsible for any issues arising from using this guide.

---

## 📧 Feedback

If you encounter issues or have suggestions for improvement, please submit an Issue or Pull Request.

---

**Last Updated:** November 5, 2025

**Status:** ✅ Verified Working

