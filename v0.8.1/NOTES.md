# v0.8.1 汉化说明（v0.8.1-zh.2：启动器 + 内置 F9/F10 菜单）

## 基本信息与产物哈希

| 项目 | 值 |
|---|---|
| 上游 | `larp-more-better/larp-more-better` tag `v0.8.1`（commit `82a3657af3d76bd4daaa305663344a59ff32d8b5`） |
| 整合补丁 | `v0.8.1/larp-more-better-zh-0.8.1.patch`（240,263 B，纯 LF） |
| 改动统计 | 27 个文件，+3,591 / −96（含启动器与引擎两部分） |
| 启动器词典 | `launcher/locales/zh-CN.json`：1,496 条（LF 规范化 SHA-256 `f2397516a51d3b75314f95b8f498b8812a6fd08702deccf2ff221965a185be13`） |
| 内置菜单词典 | `crates/larp-core/src/zh_text.rs`：612 条精确映射（含上游 `locales/zh-CN.json` 复用的 108 条）+ `{0}` 模板 + 分段匹配 |
| 启动器 `larp-launcher.exe` | 10,526,720 B，SHA-256 `df86a93a34c4badc16a5f3a3035c82511671957148a60d1b13eb05129ae03699`（静态 CRT，`+crt-static`） |
| 引擎 `larp.exe`（Intel / 非 Zen 5） | 41,800,704 B，SHA-256 `9d26ea251d3b426d78e072aed1ba330e242951b91bb05270b8af3e95cabc98d8`（`x86-64-v3` dist Fat-LTO） |
| 引擎 `larp-znver5.exe`（AMD Zen 5） | 42,138,624 B，SHA-256 `bde072658e1b7eb2cf1e125ae01837faa714e34afc9cac9c0243c2bee7ca32b9`（`znver5` release-znver5 Fat-LTO） |

`bin/version.json` 不需要改动：`version` / `compat_version` 仍为 `0.8.1`，`cache_epoch` 与 `shader_hash` 保持官方值，启动器 Play 校验正常通过，已有着色器缓存可继续复用。

## 为什么官方包内置菜单是英文

1. **F10 菜单（`crates/larp-ingame-ui`）**：绝大部分设置标签（`SettingSpec.label`）、两行说明（`blurb`）、选项文本、标签页名称、生效徽标、底部按钮与 toast 都是硬编码英文，未调用 `larp_core::i18n`（全引擎 `i18n::text/lookup/format` 调用仅约 48 处，主要是状态提示）。
2. **字体图集不支持中文**：F10 使用根目录 `crates/larp-ui` 的 `GlyphAtlas`（`fontdue` + 内嵌 Inter Regular/SemiBold），没有打包中文字形，直接给英文界面塞中文也只会画出方框替换符。
3. **F9 性能 HUD 只接了一部分**：`overlay/perf.rs` 里部分行标签用了 `larp_core::i18n::text("perf.*")`，但帧率/帧生成状态行（如 `Native`、`Frame generation off`）、经典/现代 HUD 画布文字仍是英文。

## 汉化实现（引擎部分）

- `crates/larp-core/src/zh_text.rs`（新增）：
  - 内嵌排序静态表 `TABLE`（612 条，无额外 crate 依赖，`binary_search_by_key` 查表）+ `{0}` 占位符模板匹配（跳过相邻占位符模板防错位，字面骨架长度 ≥ 2）+ `"  |  "` / `" | "` / `" · "` 分段匹配 + `Search: ` 前缀处理。
  - `tr_text()` 读取上游 `larp_core::i18n::language()`：仅当活动语言为 `zh-CN` 时翻译，否则原样返回英文。动态缓存上限 2048 条，防止帧率数字变化导致字符串泄漏。
- `crates/larp-ui`（F10 绘制层）：
  - `Cargo.toml` 增加 `larp-core.workspace = true`（`larp-core` 不依赖 `larp-ui`，无循环依赖；`Cargo.lock` 已同步）。
  - `views.rs` 的 `Painter::measure / text / wrap / wrapped_height` 先过 `tr_text`（`text_right` / `text_center` 内部调用 `measure` + `text`，自动覆盖）；`wrap_lines` 增加 CJK 按字断行与标点避头。
  - `text.rs` 增加 `FallbackFonts`（系统微软雅黑 `msyh.ttc` / `msyhbd.ttc` → 等线 → 黑体 → 宋体 → Noto Sans CJK，支持 `LARP_UI_FONT_REGULAR` / `LARP_UI_FONT_SEMIBOLD` 覆盖），Inter 缺字时从系统字体光栅化进同一 `GlyphAtlas`，非 Inter 字形跳过字距 kern。
- F9 文字入口：
  - `crates/larp-gpu/src/overlay/perf.rs`：`span()` 与 `right()` 对文本过 `tr_text`（在列宽测量前翻译，且上游 `Panel::fit` 会自动加宽面板避免长中文压到数值）。
  - `crates/larp-gpu/src/overlay/painted/canvas.rs`：`Canvas::text` 入口过 `tr_text`（GDI `TextOutW` 绘制，Windows 字体链接与宽度测量均支持中文）。

## 语言切换与优先级

- 引擎启动时由 `apps/larp/src/main.rs` 调 `larp_core::i18n::initialize(cli.lang)` 初始化语言；运行期 `Target::Language`（F10 的 `Language` 设置）调用 `larp_core::i18n::set_language` 即时切换。
- 本补丁的 F9/F10 翻译读取同一 `larp_core::i18n::language()`，因此：
  - 默认跟随 Windows 显示语言（`zh-CN` → 中文；其他语言 → 英文）；
  - 在 F10 里把 Language 切到 `zh-CN` → 立即变中文，切到 `en` → 立即变英文；
  - 环境变量 `LARP_LANGUAGE=zh-CN` 或 `en` 也可指定（与上游引擎语言一致）。

## 构建方式（完全跟随上游官方文档）

工具链：Rust 1.98.1（上游 `rust-toolchain.toml` 锁定）、VS 2022 Build Tools、Windows SDK（10.0.26100）。

1. **启动器**（上游 `launcher/README.md`，在 `launcher/` 目录执行）：
   - `cargo run --locked --release --example contracts`（通过）
   - `cargo build --locked --release --target x86_64-pc-windows-msvc -p larp-launcher`（显式 `--target` 触发 `launcher/.cargo/config.toml` 的 `+crt-static` 静态 CRT，不依赖 `VCRUNTIME140.dll`）。
2. **引擎**（上游 `CREDITS.md`）：
   - `$env:RUSTFLAGS = "-C target-cpu=x86-64-v3"; cargo build --profile dist --locked --target x86_64-pc-windows-msvc -p larp`
   - `$env:RUSTFLAGS = "-C target-cpu=znver5"; cargo build --profile release-znver5 --locked --target x86_64-pc-windows-msvc -p larp`
   - `apps/larp/build.rs` 用 Windows SDK `dxc.exe` 编译 `shaders/replace/*.hlsl`；本补丁未修改任何着色器源码，替换着色器内容不变。

## 验证记录

环境：Windows 11（本地，CPU i5-13600K，显卡 RTX 5070 Ti），Rust 1.98.1。

- **词典单测**：`cargo test --offline -p larp-core zh_text`：3 项通过（表排序与占位符一致、精确与模板匹配、按 `i18n` 语言开关生效）。
- **larp-ui 原测试与像素金样**：`cargo test --offline -p larp-ui`：93 项单元测试 + 2 项金样测试全部通过（英文模式下 `tr_text` 原样返回，CJK 字体回退不影响 Inter 渲染，金样逐位一致）。
- **F10 UI 测试**：`cargo test --offline -p larp-ingame-ui`：全部通过。
- **中文渲染集成测试**：新增 `crates/larp-ingame-ui/tests/zh_menu.rs`（`larp-ingame-ui/Cargo.toml` 的 `[dev-dependencies]` 增加 `larp-core.workspace = true`）：
  - 在 `i18n::set_language(Some("zh-CN"))` 下无头构建 `OverlayShell` 并用 `larp_ui::raster::render` 渲染出 1080p 图像；
  - 断言常用中文字形在字体图集中无缺失（不走 replacement 方框）；
  - 切回英文后断言 `tr_text` 返回英文原文；
  - 设置 `LARP_ZH_SHOTS` 环境变量可导出预览 PNG（`preview/内置菜单-*.png` 与 `性能HUD.png` 即由此生成，人工检查排版与中文显示正常）。
- **引擎编译**：上述官方 `dist` 与 `release-znver5` 命令均通过 `--locked` 编译链接。
- **整合补丁可应用性**：在干净上游 tag `v0.8.1` worktree 上 `git apply --check --whitespace=nowarn` 通过。

## 未汉化与已知事项

- **未汉化**：引擎/驱动底层异常英文报错（`{e:#}` 或 Win32 错误文本）、日志文件（`logs/`、`bin/logs/`）、`--report` 报告内容、CLI 子命令与终端输出、DLSS/FSR/RenoDX 等品牌与模型专有名词。部分未收录的新格式动态字符串会保留英文，不影响功能。
- 启动器内“更新并重启”或重新解压官方完整包会覆盖回英文 exe；升级上游新版本后需等本补丁重新适配。
- 如果未来上游给官方包启用 `launcher-manifest.json` 签名清单，自编译启动器会进入只读模式（v0.8.1 无此清单，不受影响）。
- 启动器完整 `cargo test --locked --release` 在干净上游 v0.8.1 上会因 `CarryJob::stalled` 的 cfg 问题编译失败（上游自身测试代码限制），与本补丁无关。
