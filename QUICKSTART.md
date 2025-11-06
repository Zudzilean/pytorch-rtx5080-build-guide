# 快速开始指南

## 5 分钟快速概览

### 1. 安装前置要求

- ✅ Python 3.10.x
- ✅ CUDA Toolkit 12.8
- ✅ Visual Studio 2022 Community（包含 C++ 桌面开发）
- ✅ CMake 3.29.6
- ✅ Ninja Build System
- ✅ Git

运行检查脚本：
```cmd
scripts\check-requirements.bat
```

### 2. 启用长路径支持

以管理员身份运行：
```powershell
Set-ExecutionPolicy -ExecutionPolicy Bypass -Scope Process -Force
.\scripts\enable-long-paths.ps1
```

配置 Git：
```cmd
git config --global core.longpaths true
```

### 3. 克隆源码

```cmd
git clone --recursive https://github.com/pytorch/pytorch.git
git clone https://github.com/kentstone84/pytorch-rtx5080-support.git
```

### 4. 应用补丁

编辑 `pytorch/cmake/Modules_CUDA_fix/upstream/FindCUDA/select_compute_arch.cmake`：

1. 在第 82 行附近添加架构定义（见 `patches/README.md`）
2. 在第 237 行附近添加架构处理逻辑
3. **重要**：修复第 200 行的正则表达式（`[0-9]` → `[0-9]+`）

详细说明见 `patches/README.md`

### 5. 配置并运行构建

编辑 `scripts/START_BUILD.bat`，修改路径：
- `PYTHON_PATH`
- `CUDA_PATH`
- `VS_PATH`

运行构建：
```cmd
scripts\START_BUILD.bat
```

**预计时间：** 2-4 小时

### 6. 验证安装

```cmd
scripts\TEST_PYTORCH.bat
```

预期看到：
```
GPU compute capability: (12, 0)  ← 关键！
```

## 常见问题

### Q: 构建失败怎么办？
A: 查看 `build_output.txt` 中的错误信息，参考 `README.md` 中的问题排查部分。

### Q: 补丁应用失败？
A: 确保手动应用了所有三个修改点，特别是正则表达式的修复。

### Q: CMake 找不到 CUDA？
A: 确保使用 Ninja 构建系统，并在脚本中正确调用了 `vcvars64.bat`。

## 需要帮助？

查看完整的 `README.md` 获取详细说明和问题排查指南。

