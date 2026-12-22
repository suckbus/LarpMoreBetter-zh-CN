# Changelog

## 0.8.1-zh.1 — 2026-12-23

- 首个发布：基于上游 `v0.8.1`（`82a3657a`）的桌面启动器 `larp-launcher.exe` 简体中文汉化。
- 沿用社区 PR #165（MCTimeRL）的 i18n 框架、CJK 字体回退与首批 591 条词条，重新移植到 v0.8.1 启动器代码，并补全 v0.8.1 新增界面，词典共 1,496 条：
  - 初始设置、主页（系统健康检查 / 预设卡片 / DLC / Beer RR / Mods 胶囊）、图形 / 显示与 HDR / 控制 / 叠加层与 HUD / 实验性 / 启动前 设置页（107 个设置项 + 76 个原始微调项标签与选项值、长说明、守卫提示）；
  - v0.8.1 新增：Mods / VISE 页（Mod 列表、检查器、安全开关、冲突与一键修复）、成就页（含 54 条内置成就名称与描述、成就设置）、启动器更新卡片与横幅、2 MB 大页、页面文件修复、健康检查、崩溃诊断页；
  - 工具页、着色器缓存、存档管理、快照、启动进度页、全部 toast / banner / 保存失败提示；
  - Win32 窗口标题、文件 / 文件夹选择框标题与筛选名、错误消息框。
- `tr()` 支持 `{0}` / 命名占位符模板匹配（翻译 `format!` 动态文案）与 `" · "` 分段匹配；`fit()` 先翻译再截断；`--lang` 解析。
- 修复 `build.rs`：在 `llvm-rc` / PATH 之外自动查找 Windows SDK 的 `rc.exe`，普通 PowerShell 下 `cargo build` 也能嵌入图标、PerMonitorV2 清单与 VERSIONINFO（此前产物无资源，资源管理器显示空白图标）。
- 16 个文件 +2,372 / −80；产物 `larp-launcher.exe` 10,526,720 B，SHA-256 `df86a93a34c4badc16a5f3a3035c82511671957148a60d1b13eb05129ae03699`。
- 构建对齐上游 `launcher/README.md`：在 `launcher/` 下用 `cargo build --locked --release --target x86_64-pc-windows-msvc -p larp-launcher`（本机 MSVC 等价于上游 `cargo xwin build ...`，显式 `--target` 触发 `launcher/.cargo/config.toml` 的 `+crt-static` 静态链接，不依赖 `VCRUNTIME140.dll`）。
- 移除 `build.ps1` 包装脚本，README 直接给出与上游一致的 Cargo 构建命令。
- 预览：5 张（主页 / 图形 / Mods / 工具 / 图标）。