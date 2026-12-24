# Changelog

## 0.8.1-zh.2 — 2026-12-25

- **新增游戏内 F10 设置菜单与 F9 性能 HUD 简体中文汉化**（此前官方包 F9/F10 显示英文）：
  - 原因：上游根目录 `larp-ui` 的 `GlyphAtlas` 只打包 Inter（无 CJK 字形），`larp-ingame-ui`（F10）的标签/说明/选项/按钮/页脚多为硬编码英文未走 `i18n`；F9 性能面板只接了少数 `perf.*` 键标签。
  - 在 `crates/larp-core/src/zh_text.rs` 新增内置菜单词典（**612 条**精确映射 + `{0}` 占位符模板匹配 + `" · "` / `"  |  "` 分段匹配，含上游根目录 `zh-CN.json` 复用的 108 条词条），由 `larp_core::i18n::language() == "zh-CN"` 统一控制（跟随系统显示语言、F10 的 `Language` 选项即时生效，或 `LARP_LANGUAGE` 环境变量）。
  - 在根目录 `crates/larp-ui` 的 `Painter`（`measure` / `text` / `wrap` / `wrapped_height`）接入翻译与 CJK 断行避头规则，并在 `crates/larp-ui/src/text.rs` 增加微软雅黑等系统中文字体的 `fontdue` 回退渲染（不打包字体文件）。
  - F9 性能面板在 `overlay/perf.rs` 的 `span`/`right` 构造函数与 `overlay/painted/canvas.rs` 的 `Canvas::text` 接入 `tr_text`。
  - 新增集成测试 `crates/larp-ingame-ui/tests/zh_menu.rs`：无头渲染中文 HUD 与 F10 5 个标签页及高级模式（1920×1080 导出 PNG），并验证中文字形无缺失、英文模式正常回退。
- **启动器部分**与 `0.8.1-zh.1` 一致（词典 1,496 条、静态 CRT、`build.rs` 自动查找 `rc.exe`），重新统一打包为“启动器 + 内置菜单”完整覆盖 zip 与单文件 exe。
- 补丁整合为一个文件：`v0.8.1/larp-more-better-zh-0.8.1.patch`（27 个文件 +3,591/−96，替换原 `larp-launcher-zh-0.8.1.patch`）。
- 引擎按上游 `CREDITS.md` 官方参数编译：
  - `bin/larp.exe`：`RUSTFLAGS="-C target-cpu=x86-64-v3"` + `cargo build --profile dist --locked --target x86_64-pc-windows-msvc -p larp`（大小与 SHA-256 见 `v0.8.1/NOTES.md`）。
  - `bin/larp-znver5.exe`：`RUSTFLAGS="-C target-cpu=znver5"` + `cargo build --profile release-znver5 --locked --target x86_64-pc-windows-msvc -p larp`。
  - 启动器：`cargo build --locked --release --target x86_64-pc-windows-msvc -p larp-launcher`（Rust 1.98.1，`+crt-static`）。

## 0.8.1-zh.1 — 2026-12-23

- 首个发布：基于上游 `v0.8.1`（`82a3657a`）的桌面启动器 `larp-launcher.exe` 简体中文汉化。
- 沿用社区 PR #165（MCTimeRL）的 i18n 框架、CJK 字体回退与首批 591 条词条，重新移植到 v0.8.1 启动器代码，并补全 v0.8.1 新增界面，词典共 1,496 条。
- 修复 `build.rs`：自动查找 Windows SDK `rc.exe`，普通 PowerShell 下 `cargo build` 也能嵌入图标、PerMonitorV2 清单与 VERSIONINFO。
