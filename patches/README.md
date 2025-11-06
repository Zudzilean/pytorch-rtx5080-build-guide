# PyTorch RTX 5080 (Blackwell) Patch

## 概述

本补丁用于在 PyTorch 的 CMake 配置中添加对 NVIDIA Blackwell 架构（sm_120 / 12.0）的支持，使 RTX 5080/5090 等 GPU 能够使用 PyTorch。

## 补丁来源

原始补丁来自：[kentstone84/pytorch-rtx5080-support](https://github.com/kentstone84/pytorch-rtx5080-support)

## 修复说明

原始补丁存在一个问题：正则表达式无法匹配两位数版本号（如 `12.0`）。我们修复了这个问题。

## 应用补丁

### 方法 1: 手动应用（推荐）

1. 克隆 PyTorch 源码：
   ```bash
   git clone --recursive https://github.com/pytorch/pytorch.git
   cd pytorch
   ```

2. 编辑文件：`cmake/Modules_CUDA_fix/upstream/FindCUDA/select_compute_arch.cmake`

3. 在文件开头（约第 82 行）添加：
   ```cmake
   # === Begin Blackwell (sm_120) CUDA Architecture Support ===
   # NVIDIA Blackwell architecture corresponds to CUDA compute capability 12.0 (sm_120).
   # This architecture is not yet supported natively in official PyTorch builds,
   # so we manually append it here to enable compilation for RTX 5080/5090 GPUs.
   if(NOT CUDA_VERSION VERSION_LESS "12.8")
     list(APPEND CUDA_KNOWN_GPU_ARCHITECTURES "Blackwell")
     list(APPEND CUDA_COMMON_GPU_ARCHITECTURES "12.0")
     list(APPEND CUDA_ALL_GPU_ARCHITECTURES "12.0")
   endif()
   # === End Blackwell support patch ===
   ```

4. 在架构处理逻辑中（约第 237 行）添加：
   ```cmake
   elseif(${arch_name} STREQUAL "Blackwell")
     set(arch_bin 12.0)
     set(arch_ptx 12.0)
   ```

5. **重要修复**：修改第 200 行的正则表达式：
   
   **原代码：**
   ```cmake
   if(arch_name MATCHES "^([0-9]\\.[0-9]a?(\\([0-9]\\.[0-9]\\))?)$")
   ```
   
   **修复后：**
   ```cmake
   if(arch_name MATCHES "^([0-9]+\\.[0-9]a?(\\([0-9]+\\.[0-9]\\))?)$")
   ```
   
   **说明：** 将 `[0-9]` 改为 `[0-9]+` 以支持多位数字版本号（如 `12.0`）。

### 方法 2: 使用补丁文件

如果原始补丁仓库提供了 `.diff` 文件，可以尝试使用 `git apply` 或 `patch` 命令，但需要手动修复正则表达式问题。

## 验证补丁

应用补丁后，运行构建脚本。如果 CMake 配置成功且没有 "Unknown CUDA Architecture Name 12.0" 错误，说明补丁应用成功。

## 文件位置

补丁需要修改的文件：
- `pytorch/cmake/Modules_CUDA_fix/upstream/FindCUDA/select_compute_arch.cmake`

## 技术细节

### 补丁做了什么？

1. **添加架构定义**：
   - 将 "Blackwell" 添加到已知架构列表
   - 将 "12.0" 添加到常用架构列表

2. **添加架构处理逻辑**：
   - 当 CMake 遇到 "Blackwell" 架构名称时，将其映射到 `12.0`

3. **修复正则表达式**：
   - 使 CMake 能够识别 "12.0" 格式的架构版本号

### 为什么需要修复？

原始补丁的正则表达式 `^([0-9]\\.[0-9]...)` 只匹配单数字版本号（如 `3.5`、`9.0`），无法匹配 `12.0`（12 是两位数）。修复后的正则表达式 `^([0-9]+\\.[0-9]...)` 使用 `[0-9]+` 可以匹配一位或多位数字。

## 参考

- [原始补丁仓库](https://github.com/kentstone84/pytorch-rtx5080-support)
- [PyTorch 构建文档](https://github.com/pytorch/pytorch#from-source)

