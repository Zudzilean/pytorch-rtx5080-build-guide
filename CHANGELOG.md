# Changelog

## [1.0.0] - 2025-11-05

### Added
- 完整的 Windows 构建指南
- RTX 5080 (Blackwell sm_120) 支持补丁
- 修复补丁中的正则表达式问题（支持两位数版本号）
- 构建脚本（批处理和 PowerShell 版本）
- 系统要求检查脚本
- Windows 长路径支持脚本
- PyTorch 安装验证脚本
- 详细的问题排查文档

### Fixed
- 修复补丁无法识别 "12.0" 架构的问题
- 修复 CMake 无法找到 CUDA 工具集的问题
- 修复 Git 长路径问题
- 修复 PowerShell 执行策略问题

### Verified
- ✅ PyTorch 成功识别 RTX 5080
- ✅ GPU compute capability: (12, 0) - sm_120
- ✅ CUDA 张量操作正常
- ✅ Stable Diffusion WebUI 成功使用 GPU 加速

