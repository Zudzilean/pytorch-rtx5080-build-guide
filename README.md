# PyTorch RTX 5080 (Blackwell sm_120) Build Guide for Windows

> **English Version:** [README_EN.md](README_EN.md) | **中文版本：** [README.md](README.md)

## 🎉 成功案例

本仓库记录了在 Windows 系统上从源码编译支持 RTX 5080 (Blackwell, sm_120) 架构的 PyTorch 的完整过程。

**测试环境：**
- GPU: NVIDIA GeForce RTX 5080 Laptop GPU
- CUDA: 12.8
- Python: 3.10.6
- OS: Windows 10/11
- Visual Studio: 2022 Community
- CMake: 3.29.6
- Build System: Ninja

**验证结果：**
- ✅ PyTorch 成功识别 RTX 5080
- ✅ GPU compute capability: (12, 0) - sm_120
- ✅ CUDA 张量操作正常
- ✅ Stable Diffusion WebUI 成功使用 GPU 加速

---

## 📋 目录

- [问题背景](#问题背景)
- [解决方案概述](#解决方案概述)
- [前置要求](#前置要求)
- [详细步骤](#详细步骤)
- [遇到的问题及解决方案](#遇到的问题及解决方案)
- [文件说明](#文件说明)
- [验证安装](#验证安装)
- [致谢](#致谢)

---

## 🔍 问题背景

### 核心问题

RTX 5080 使用 NVIDIA Blackwell 架构，CUDA 计算能力为 **sm_120 (12.0)**。PyTorch 官方预编译版本（包括 nightly builds）目前**不支持**此架构，导致：

1. PyTorch 无法使用 RTX 5080 GPU
2. 出现错误：`RuntimeError: CUDA error: no kernel image is available for execution on the device`
3. Stable Diffusion WebUI 等应用无法使用 GPU 加速

### 为什么需要从源码编译？

PyTorch 需要为每个 GPU 架构编译对应的 CUDA kernels。官方预编译版本不包含 sm_120 的 kernels，因此必须从源码编译并添加支持。

---

## 💡 解决方案概述

我们使用了社区提供的补丁（[pytorch-rtx5080-support](https://github.com/kentstone84/pytorch-rtx5080-support)），并修复了补丁中的一些问题，成功编译了支持 RTX 5080 的 PyTorch。

**关键步骤：**
1. 克隆 PyTorch 源码和补丁仓库
2. 应用补丁到 PyTorch 的 CMake 配置
3. **修复补丁中的正则表达式问题**（支持两位数版本号）
4. 配置完整的构建环境
5. 从源码编译 PyTorch

---

## 📦 前置要求

### 必需软件

1. **Python 3.10.6**（或其他 3.10.x 版本）
   - 下载地址：https://www.python.org/downloads/
   - 确保添加到 PATH

2. **CUDA Toolkit 12.8**
   - 下载地址：https://developer.nvidia.com/cuda-downloads
   - 安装后验证：`nvcc --version`

3. **Visual Studio 2022 Community**（或 Build Tools）
   - 下载地址：https://visualstudio.microsoft.com/
   - 必需组件：
     - Desktop development with C++
     - Windows 10/11 SDK
     - CMake tools for Windows

4. **CMake 3.29.6**（稳定版本，避免使用 4.x 预览版）
   - 下载地址：https://cmake.org/download/
   - 添加到 PATH

5. **Ninja Build System**
   - 下载地址：https://ninja-build.org/
   - 添加到 PATH

6. **Git**
   - 下载地址：https://git-scm.com/download/win
   - 配置长路径支持：`git config --global core.longpaths true`

### 系统要求

- **Windows 10/11**（64位）
- **至少 50GB 可用磁盘空间**（PyTorch 源码和构建产物）
- **至少 16GB RAM**（推荐 32GB）
- **启用 Windows 长路径支持**（见 `scripts/enable-long-paths.ps1`）

---

## 🚀 详细步骤

### 步骤 1: 准备工作

```powershell
# 1. 创建构建目录
mkdir "D:\Program Files\pytorch-build"
cd "D:\Program Files\pytorch-build"

# 2. 启用 Windows 长路径支持（需要管理员权限）
.\scripts\enable-long-paths.ps1

# 3. 配置 Git 长路径支持
git config --global core.longpaths true
```

### 步骤 2: 克隆源码和补丁

```powershell
# 克隆 PyTorch 源码（这可能需要一些时间，约 1GB+）
git clone --recursive https://github.com/pytorch/pytorch.git

# 克隆 RTX 5080 支持补丁
git clone https://github.com/kentstone84/pytorch-rtx5080-support.git
```

### 步骤 3: 应用补丁

```powershell
cd pytorch

# 应用补丁（Linux/Mac 使用 .sh，Windows 需要手动应用）
# 补丁文件位置：../pytorch-rtx5080-support/patch_blackwell.diff

# 手动应用补丁（见 patches/ 目录中的说明）
```

**重要：** 我们修复了补丁中的一个问题，详见 [遇到的问题及解决方案](#遇到的问题及解决方案)。

### 步骤 4: 修复补丁问题

补丁中的正则表达式无法匹配两位数版本号（`12.0`），需要手动修复：

**文件：** `pytorch/cmake/Modules_CUDA_fix/upstream/FindCUDA/select_compute_arch.cmake`

**修复位置：** 第 200 行

**原代码：**
```cmake
if(arch_name MATCHES "^([0-9]\\.[0-9]a?(\\([0-9]\\.[0-9]\\))?)$")
```

**修复后：**
```cmake
if(arch_name MATCHES "^([0-9]+\\.[0-9]a?(\\([0-9]+\\.[0-9]\\))?)$")
```

**说明：** 将 `[0-9]` 改为 `[0-9]+` 以支持多位数字版本号。

### 步骤 5: 运行构建脚本

```cmd
cd "D:\Program Files\pytorch-build"
START_BUILD.bat
```

或者使用 PowerShell：

```powershell
cd "D:\Program Files\pytorch-build"
Set-ExecutionPolicy -ExecutionPolicy Bypass -Scope Process -Force
.\START_BUILD_PS.ps1
```

**构建时间：** 约 2-4 小时（取决于 CPU 性能）

**输出文件：** `build_output.txt`（保存在构建目录）

### 步骤 6: 验证安装

```cmd
.\TEST_PYTORCH.bat
```

预期输出：
```
PyTorch version: 2.5.0a0+git32f585d
CUDA available: True
CUDA version: 12.8
GPU count: 1
GPU name: NVIDIA GeForce RTX 5080 Laptop GPU
GPU compute capability: (12, 0)
```

---

## 🐛 遇到的问题及解决方案

### 问题 1: CMake 无法识别 CUDA 工具集

**错误信息：**
```
CMake Error: No CUDA toolset found.
```

**解决方案：**
1. 使用 Ninja 构建系统替代 Visual Studio 生成器
2. 在构建脚本中调用 `vcvars64.bat` 初始化 Visual Studio 环境
3. 确保 CMake 版本为稳定版（3.29.6），避免使用 4.x 预览版

### 问题 2: 补丁无法识别 "12.0" 架构

**错误信息：**
```
CMake Error: Unknown CUDA Architecture Name 12.0
```

**原因：** 正则表达式只匹配单数字版本号（如 `3.5`、`9.0`），无法匹配 `12.0`。

**解决方案：** 修改正则表达式，将 `[0-9]` 改为 `[0-9]+`。

### 问题 3: Git 克隆时文件名过长

**错误信息：**
```
error: unable to create file ... Filename too long
```

**解决方案：**
1. 启用 Windows 长路径支持（见 `scripts/enable-long-paths.ps1`）
2. 配置 Git：`git config --global core.longpaths true`

### 问题 4: PowerShell 执行策略限制

**错误信息：**
```
无法加载文件，因为在此系统上禁止运行脚本
```

**解决方案：**
```powershell
Set-ExecutionPolicy -ExecutionPolicy Bypass -Scope Process -Force
```

### 问题 5: Python 环境不匹配

**问题：** 依赖安装在 Python 3.11，但脚本使用 Python 3.10.6。

**解决方案：** 确保所有操作使用相同的 Python 版本。

---

## 📁 文件说明

### 构建脚本

- **`START_BUILD.bat`** - Windows 批处理构建脚本（推荐）
- **`START_BUILD_PS.ps1`** - PowerShell 构建脚本

### 工具脚本

- **`check-requirements.bat`** / **`check-requirements.ps1`** - 检查系统要求
- **`enable-long-paths.ps1`** - 启用 Windows 长路径支持
- **`TEST_PYTORCH.bat`** - 验证 PyTorch 安装

### 补丁文件

- **`patches/select_compute_arch.cmake.patch`** - 修复后的补丁文件
- **`patches/README.md`** - 补丁应用说明

### 文档

- **`README.md`** - 本文件
- **`BUILD_GUIDE_WINDOWS.md`** - 详细的构建指南（如果存在）

---

## ✅ 验证安装

运行测试脚本：

```cmd
.\TEST_PYTORCH.bat
```

或在 Python 中验证：

```python
import torch

print(f"PyTorch version: {torch.__version__}")
print(f"CUDA available: {torch.cuda.is_available()}")
print(f"CUDA version: {torch.version.cuda}")
print(f"GPU count: {torch.cuda.device_count()}")

if torch.cuda.is_available():
    print(f"GPU name: {torch.cuda.get_device_name(0)}")
    print(f"GPU compute capability: {torch.cuda.get_device_capability(0)}")
    
    # 测试 CUDA 张量
    x = torch.randn(2, 3).cuda()
    print(f"Tensor device: {x.device}")
    print("✅ CUDA tensor test passed!")
```

**预期输出：**
- `CUDA available: True`
- `GPU compute capability: (12, 0)` ← 关键！这表示 sm_120 支持成功

---

## 🎯 使用编译好的 PyTorch

### 在 Stable Diffusion WebUI 中使用

1. 确保 `webui-user.bat` 使用正确的 Python 路径
2. 移除 `--skip-torch-cuda-test` 参数（现在不需要了）
3. 移除 `--use-cpu all --no-half` 参数（现在可以使用 GPU）
4. 运行 `webui-user.bat`

### 在其他项目中使用

编译好的 PyTorch 已安装到 Python 环境，可以直接使用：

```python
import torch

# 自动使用 RTX 5080
device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
```

---

## 📝 技术细节

### 补丁做了什么？

1. **添加架构定义：**
   - 在 `CUDA_KNOWN_GPU_ARCHITECTURES` 中添加 "Blackwell"
   - 在 `CUDA_COMMON_GPU_ARCHITECTURES` 中添加 "12.0"

2. **添加架构处理逻辑：**
   ```cmake
   elseif(${arch_name} STREQUAL "Blackwell")
     set(arch_bin 12.0)
     set(arch_ptx 12.0)
   ```

3. **修复正则表达式：**
   - 支持识别 "12.0" 格式的架构版本号

### 为什么需要修复补丁？

原始补丁存在两个问题：
1. 只添加了架构名称，但未处理架构识别逻辑（已通过补丁修复）
2. 正则表达式无法匹配两位数版本号（我们手动修复）

---

## 🙏 致谢

- **补丁提供者：** [kentstone84/pytorch-rtx5080-support](https://github.com/kentstone84/pytorch-rtx5080-support)
- **PyTorch 团队：** 提供了优秀的深度学习框架
- **NVIDIA：** 提供了强大的 GPU 硬件和 CUDA 平台

---

## 📄 许可证

本仓库中的脚本和文档遵循 MIT 许可证。PyTorch 本身遵循 BSD 许可证。

---

## ⚠️ 免责声明

本指南基于个人经验整理，不保证在所有环境下都能成功。使用本指南产生的任何问题，作者不承担责任。

---

## 📧 反馈

如果遇到问题或有改进建议，欢迎提交 Issue 或 Pull Request。

---

**最后更新：** 2025年11月5日

**状态：** ✅ 已验证可用

