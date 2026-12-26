# Changelog

## 0.9.1-zh.2 — 2026-12-27

- **启动器词典 1,881 → 2,137 条**（新增 256 条、补充 4 条一致项）：补齐此前中英混杂的界面文字——显示页帧率上限“自动 / 无限制”、叠加层“迷你”、启动页“智能（推荐）/ 尚未检查 / 已是最新 / 有可用更新”、模组页说明与空状态、成就页条目与状态、设置选项标签（左上/左下、降 1 级/降 2 级、编译线程、键鼠、Square / X + 十字键下等）、Native Setup 各步骤与错误提示（含“设置完成后 {name} 已被更改”），以及保存/导入/更新等 toast 文案。
- **Release 附件改为两个 zip**：新增手动覆盖包 `LarpMoreBetter-0.9.1-zh-manual.zip`（包内路径已按官方安装目录预设：根目录 `larp-launcher.exe` + `tools/larp_runtime.dll`、`tools/larp_runtime_znver5.dll`，解压到官方原版包根目录覆盖即可，用于尚未运行 Native Setup 的首次安装）；自动包 `LarpMoreBetter-0.9.1-zh-patch.zip` 更新启动器、脚本与说明（用于已完成 Native Setup 的安装）。撤下此前拆散的 3 个单独二进制附件。
- **自动包改用 Windows 自带 PowerShell（保留 Python 版备用）**：新增 `apply_zh_patch.ps1`（Windows PowerShell 5.1+，UTF-8 BOM），`安装汉化.cmd` / `还原英文.cmd` 优先调用它，找不到 PowerShell 时回退 `apply_zh_patch.py`。支持自动识别安装目录（脚本所在目录 → 上一级目录 → 当前目录）；识别不到时给出中文说明，可拖入目录或按回车打开图形文件夹选择窗口，输入 Q 退出，未选择前不改动任何文件；未完成 Native Setup 或路径不存在等错误均为中文提示。备份格式与 Python 版兼容（`zh_backup/backup-index.json`）。
- **安装说明重排优先级**：README、Release 正文与补丁包内 `使用说明.txt` 统一为「尚未运行 Native Setup → 优先用手动覆盖包」；补充已跑过 Native Setup 直接覆盖手动包后的表现（横幅「原生模式设置需要处理 · larp_runtime.dll was changed after setup」并禁用“开始游戏”）与重跑 Native Setup 的修复步骤；补充无 PowerShell / 无 Python 时的替代路径。
- README 首页简介重写：开头直接给出覆盖范围、词典数量、两个下载包的一句话安装指引；版本对照更新为 `v0.9.1-zh.2`（`v0.9.1-zh.1` Release 保留不删）。
- 同步更新 `v0.9.1/larp-more-better-zh-0.9.1.patch`、`v0.9.1/zh-CN.json`、`tools/apply_zh_patch.ps1` 与 `v0.9.1/NOTES.md`（词典与两个 zip 的 SHA-256、体积、PowerShell 验证记录）。

## 文档与署名调整（2026-12-27）

- README 作者 B 站行统一为 Markdown 链接写法：`> 作者 B 站：[DDBirds](https://space.bilibili.com/192426856)`。
- README「仓库结构与许可」与 `THIRD_PARTY_NOTICES.md` 增加对 LarpMoreBetter 项目及贡献者的致谢。
- 补丁包 `LarpMoreBetter-0.9.1-zh-patch.zip` 内 `使用说明.txt` 补上作者 B 站链接与上游致谢，重新打包并更新 `v0.9.1/NOTES.md` 中的体积与 SHA-256。

## 0.9.1-zh.1 — 2026-12-27

- **适配上游 `v0.9.1`（含 `v0.9.0` Moonshot Native 大版本与 `v0.9.1` Hotfix，基准 commit `8e9044a0`）**：
  - 架构适配：F10 设置菜单与 F9 性能 HUD 汉化移植到 Native 运行时动态库 `larp_runtime.dll` 与 `larp_runtime_znver5.dll`（不再修改托管版 `bin/larp.exe`；根目录 `larp.exe` 由上游 `larp-convert.exe` 在 Native Setup 时本地生成）。启动器 `larp-launcher.exe` 按 v0.9.1 新界面（9 标签页、Native Setup 流程、新的 `TypeToken` 排版与二元搜索截断）重新合并。
  - 词典补全：启动器词典扩充到 **1,881 条**（补齐 9 标签页名称、主页卡片、工具页卡片、Show/Hide Advanced、Native Setup 向导全流程按钮与状态、硬件/驱动/文件系统/Resizable BAR 预检说明、SM86 帧生成与新增设置标签及详细说明、护栏警告与错误模板）。内置菜单词典扩充到 **645 条**（补齐路径追踪、独立 RTAO、全采样率远距离光追阴影、光追 BVH 质量、F10 菜单样式 Modern/Classic、帧生成相机模式及投影警告、太阳阴影锐度、传统音频缓冲限制等 v0.9.x 新词条）。
  - Native Setup 哈希链兼容：针对已完成 Native Setup 的安装提供纯 Python 标准库工具 `tools/apply_zh_patch.py`（同时放入补丁 zip），自动备份并同步 `larp-manifest.json`（及旁路 `larp-manifest.sha256`）、`moonshot-setup.json`（`conversion.runtime_sha256` 与 local-pack `shaders.key.runtime_sha256`）和 `release-manifest.json` 文件表哈希；已用上游 `check_ready_with_runtime_variant` 在通用/Zen 5 两种变体 × runtime-compiler/local-pack 两种着色器模式、重复执行与还原场景下验证通过。
  - 修复 Windows 源码构建陷阱：`.gitattributes` 新增 `launcher/compat/** text eol=lf`，防止 `core.autocrlf=true` 把内嵌夹具 `index.sha256` 与 JSON 转成 CRLF 导致启动器内嵌清单 Ed25519 验签或文件哈希失败。
  - 启动器按上游官方参数编译：`cargo build --locked --release --target x86_64-pc-windows-msvc -p larp-launcher`（静态 CRT、`build.rs` 自动查找 SDK `rc.exe` 嵌入图标）。运行时按上游 `CREDITS.md` 参数只编 `--lib`：`dist` profile + `RUSTFLAGS="-C target-cpu=x86-64-v3"`（输出 `larp_runtime.dll`）与 `release-znver5` profile + `RUSTFLAGS="-C target-cpu=znver5"`（输出改名为 `larp_runtime_znver5.dll`）。
- 新增 `v0.9.1/zh-CN.json` 完整词典副本与 `v0.9.1/NOTES.md`；README 更新为 v0.9.1 说明并清理外部仓库链接；保留全部历史 `v0.8.1` 资料与 Release。

- **分发范围调整（同日补充）**：Release 不再附带托管上游完整原版 zip 的整包附件（上游包内含 NVIDIA/Intel/AMD 第三方图形运行库 DLL 与转换工具），只保留补丁包 `LarpMoreBetter-0.9.1-zh-patch.zip` 与 3 个自编译原名二进制附件。全新安装改为「自行获取上游官方 v0.9.1 zip + 运行 Native Setup 前覆盖这 3 个自编译文件」，效果与预替换整包一致。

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
