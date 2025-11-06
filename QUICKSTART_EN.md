# Quick Start Guide

## 5-Minute Overview

### 1. Install Prerequisites

- ✅ Python 3.10.x
- ✅ CUDA Toolkit 12.8
- ✅ Visual Studio 2022 Community (with C++ desktop development)
- ✅ CMake 3.29.6
- ✅ Ninja Build System
- ✅ Git

Run check script:
```cmd
scripts\check-requirements.bat
```

### 2. Enable Long Path Support

Run as Administrator:
```powershell
Set-ExecutionPolicy -ExecutionPolicy Bypass -Scope Process -Force
.\scripts\enable-long-paths.ps1
```

Configure Git:
```cmd
git config --global core.longpaths true
```

### 3. Clone Source

```cmd
git clone --recursive https://github.com/pytorch/pytorch.git
git clone https://github.com/kentstone84/pytorch-rtx5080-support.git
```

### 4. Apply Patch

Edit `pytorch/cmake/Modules_CUDA_fix/upstream/FindCUDA/select_compute_arch.cmake`:

1. Add architecture definition around line 82 (see `patches/README.md`)
2. Add architecture processing logic around line 237
3. **Important:** Fix regex on line 200 (`[0-9]` → `[0-9]+`)

See `patches/README.md` for details.

### 5. Configure and Run Build

Edit `scripts/START_BUILD.bat`, modify paths:
- `PYTHON_PATH`
- `CUDA_PATH`
- `VS_PATH`

Run build:
```cmd
scripts\START_BUILD.bat
```

**Estimated Time:** 2-4 hours

### 6. Verify Installation

```cmd
scripts\TEST_PYTORCH.bat
```

Expected to see:
```
GPU compute capability: (12, 0)  ← Key!
```

## FAQ

### Q: Build failed?
A: Check `build_output.txt` for errors, refer to troubleshooting section in `README.md`.

### Q: Patch application failed?
A: Ensure all three modification points are manually applied, especially the regex fix.

### Q: CMake cannot find CUDA?
A: Ensure using Ninja build system and correctly calling `vcvars64.bat` in script.

## Need Help?

See full `README_EN.md` for detailed instructions and troubleshooting guide.

