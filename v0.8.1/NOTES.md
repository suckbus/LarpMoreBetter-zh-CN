# v0.8.1 汉化说明

## 基本信息

| 项目 | 值 |
|---|---|
| 上游 | `larp-more-better/larp-more-better` tag `v0.8.1`（commit `82a3657af3d76bd4daaa305663344a59ff32d8b5`） |
| 补丁 | `v0.8.1/larp-launcher-zh-0.8.1.patch`（169,088 B，纯 LF） |
| 改动统计 | 16 个文件，+2,372 / −80（新增 `launcher/crates/larp-ui/src/i18n.rs`、`launcher/locales/zh-CN.json`） |
| 词典 | `launcher/locales/zh-CN.json`：1,496 条（tag `zh-CN`，aliases `zh` / `zh-Hans` / `zh-Hans-CN` / `zh-SG`），LF 换行 111,882 B、SHA-256（LF 规范化）`f2397516a51d3b75314f95b8f498b8812a6fd08702deccf2ff221965a185be13`（Windows `core.autocrlf=true` 检出为 CRLF 113,390 B 属正常；可用 `python tools/check_catalog.py --expect-sha f2397516…` 校验） |
| 官方发布包 | `LarpMoreBetter-0.8.1.zip`：227,701,264 B |
| 官方 `larp-launcher.exe` | 10,315,776 B |
| 汉化版 `larp-launcher.exe` | 10,526,720 B，SHA-256 `df86a93a34c4badc16a5f3a3035c82511671957148a60d1b13eb05129ae03699` |

补丁针对上游 tag `v0.8.1` 的源码树；只改 `launcher/`，不触碰引擎、着色器、根目录 `locales/`。
构建方式（跟随上游 `launcher/README.md`，在 `launcher/` 目录执行）：`cargo build --locked --release --target x86_64-pc-windows-msvc -p larp-launcher`（Rust 1.98.1，仓库 `rust-toolchain.toml` 锁定；Windows 本机 MSVC 构建，参数与上游 `cargo xwin build` 一致，无需安装 `cargo-xwin`）。显式 `--target` 使 `launcher/.cargo/config.toml` 的 `+crt-static` 生效（静态 CRT，不依赖 `VCRUNTIME140.dll`）。

## 替换与回滚

1. 备份官方目录下的 `larp-launcher.exe` → `larp-launcher.exe.orig`。
2. 用汉化版 `larp-launcher.exe` 覆盖 `larp-launcher.exe`（Release 附件 `larp-launcher-v0.8.1-zh.exe`）。`bin/`、`data/`、`lmb.toml`、着色器缓存无需改动。
3. 回滚：把 `larp-launcher.exe.orig` 改回 `larp-launcher.exe`。

## 语言选择

优先级与引擎一致：

1. 命令行 `--lang zh-CN` / `--lang en`（也支持 `--lang=zh-CN`）
2. 环境变量 `LARP_LANGUAGE=zh-CN` / `en`
3. Windows 显示语言（`GetUserPreferredUILanguages`）：`zh` / `zh-CN` / `zh-Hans*` / `zh-SG` → 简体中文
4. 回退英文

`auto` / `system` 跳过显式选择，直接走系统语言。繁体中文（`zh-TW` / `zh-Hant`）回退英文（本词典只含简体）。
`LARP_UI_FONT_REGULAR` / `LARP_UI_FONT_SEMIBOLD` 可指定中文字体文件（默认按微软雅黑 → 等线 → 黑体 → 宋体 → Noto Sans CJK / SC 顺序查找系统字体）。

## 已汉化范围

- **初始设置**：选游戏、硬件信息（显卡 / 显存 / 显示器）、画质预设卡片与副标题（含 `Beer RR · 2× 帧生成` 等）、完成页。
- **主页**：开始游戏、成就奖杯胶囊、Mods 状态胶囊、画质预设卡片、系统健康检查（0–5 条检查项标题与详情，含 NVIDIA 着色器堆、HAGS、开发者模式、电源计划、页面文件、XMP 等）、DLC / Steam / 更换游戏 / 清理旧缓存按钮、Beer RR 开关、更新横幅。
- **设置页**（图形 / 显示与 HDR / 控制 / 叠加层与 HUD / 实验性 / 启动前）：107 个注册设置项 + 76 个原始引擎微调项的标签、选项值、`F10 可改 / 重启生效` 提示、7 段长说明（帧生成后端/倍率、光线重建、Beer RR、FG 相机、DualSense PS5 手感、超高光追 GI）、守卫提示（超显存、影片全关、着色器替换空目录、树木曲面细分、MFG Unlocker 等）、预设导入/导出。
- **Mods / VISE 页**：VISE 卡片（未安装 / 已启用 / 已暂停 / 第三方代理、版本、更新提示）、安装 / 导入 ZIP / 更新 / 回滚 / 修改器菜单按钮、筛选标签（全部 / 脚本 / 插件 / 流式资源 / 视觉 / DLL）、Mod 行（类型、启用状态、大小、说明）、Mod 检查器（文件夹、加载器、说明、SHA-256）、Mod 安全（纯净启动）、冲突卡片与一键修复按钮（vise-mnk / TrueKeys / ViceHook / ReShade dxgi 槽位 / winmm / xinput 等）。
- **成就页**：统计与进度、全部 / 已解锁 / 未解锁筛选、54 条内置成就的标题与描述（含隐藏成就占位）、奖杯等级（铜 / 银 / 金 / 神话）、弹窗引擎状态、成就设置（启用 / 弹窗 / 音效 / 音量 / 位置 / 隐藏隐藏成就 / 进度弹窗）、进度导入 / 重置。
- **工具页**：着色器缓存、存档管理（导入 / 备份 / 恢复）、快照、叠加层与 HUD、添加到 Steam、桌面快捷方式、NVIDIA 着色器堆、问题反馈、打开日志 / lmb.toml、开发者覆盖项、包含最新存档、2 MB 大页（各状态与授权说明）、MFG Unlocker 控件、启动器更新卡片（通道、检查 / 更新 / 跳过 / 回滚、下载进度）。
- **子页面**：着色器缓存（默认 / 自定义 / 便携目录、清理旧缓存）、存档管理、快照列表、启动进度页（阶段、取消、最小化说明）、崩溃诊断页（GPU Device Removed、栈溢出、指令集不匹配、NOCP、访问冲突、未知退出码等标题/摘要/修复按钮）。
- **提示与状态**：全部 toast / banner / 保存失败横幅、外部修改 lmb.toml 的重新加载 / 保留确认、未保存修改与游戏运行状态、启动失败与取消、更新检查状态、拷贝存档 / 清理缓存等计数文案。
- **Win32 层**：窗口标题（`LMB 启动器`）、文件夹 / 文件选择框标题与类型筛选（Mod 文件、VISE 包、MFG Unlocker、预设 .toml）、错误消息框与按钮标题。

## 未汉化内容

- 引擎 / 驱动返回的底层异常细节（`{e:#}` 的英文报错，如 IO / Win32 错误文本）。
- 日志文件（`logs/launcher.log`、`logs/play.log.err`、`logs/session.json`、`logs/system.log`）与 `--report` 生成的报告内容。
- `lmb.toml` 键名与取值、命令行参数与 `--check-update` / `--inventory` 等 CLI 输出。
- 游戏内 F10 菜单（上游引擎自带官方简体中文，与本补丁无关）。
- 字体为系统微软雅黑，不随包分发。

## 实现说明

- `launcher/crates/larp-ui/src/i18n.rs`（新增）：内嵌 `zh-CN.json`；`tr()` 精确查表 → `{0}` / 命名占位符 `{标签}` 模板匹配（按字面骨架长度从长到短，捕获实参并尝试翻译实参）→ `" · "` 分段翻译；结果带缓存。`tf()` 为显式模板填充。`init()` 处理 `--lang` / `LARP_LANGUAGE` / 系统语言。
- `launcher/crates/larp-ui/src/views.rs`：`Painter::text / text_right / text_center / measure / wrap / wrapped_height` 统一过 `tr()`，因此所有静态界面文案无需逐处改调用点；`wrap_lines` 增加 CJK 按字断行与标点避头（行首不出现 `，。、；：！？）》」』】”’…—` 等）。`tr()` 在 `measure` 中同样生效，保证中文宽度参与布局与截断。
- `launcher/crates/larp-ui/src/text.rs`：Inter 缺字时惰性加载系统 CJK 字体（`msyh.ttc` / `msyhbd.ttc` → `Deng.ttf` / `Dengb.ttf` → `simhei.ttf` → `simsun.ttc` → Noto Sans CJK / SC），可选 `LARP_UI_FONT_REGULAR` / `LARP_UI_FONT_SEMIBOLD`；CJK 字符不做 Inter 字距调整（kern）。
- `launcher/apps/larp-launcher/src/gui/paint.rs`：`fit()` 改为**先翻译再截断**（否则截断后的英文无法命中词典，且宽度应按中文字形计算）；Play 按钮三角按实测文字宽度定位；toast 任务标签走 `tr()`。
- `launcher/apps/larp-launcher/src/gui.rs`、`gui/legacy_cache.rs`、`gui/mods_view.rs`：`--lang` 解析、`init()` 调用、局部 `tr()`/`tf()`（mod 元信息、文件夹行、DLC 状态、Mod 启用提示等），其余可见文案由 Painter 层统一翻译。
- `launcher/apps/larp-launcher/src/main.rs`、`window.rs`：错误消息框文本与标题、窗口标题、`CreateWindowExW` 标题、文件夹 / 文件选择框标题与筛选名（`tr_wide()` 生成 `HSTRING` 并传 `PCWSTR`）。
- `launcher/apps/larp-launcher/build.rs`：在原 `llvm-rc` / PATH 的 `rc.exe` 之后，补充查找 `%WindowsSdkDir%`、`%ProgramFiles(x86)%\Windows Kits\10\bin\<最新版本>\x64\rc.exe`、`%ProgramFiles%` 同路径。修复普通 PowerShell 下 `cargo build` 找不到 `rc.exe` 而静默跳过 `.res`、导致 exe 无图标 / 无 DPI 清单 / 无 VERSIONINFO（资源管理器显示空白图标）的问题。
- `launcher/ui-rev.lock`：更新 `crates/larp-ui/{Cargo.toml, src/lib.rs, src/i18n.rs, src/text.rs, src/views.rs}` 的 SHA-256；`launcher/Cargo.lock`：`larp-ui` 增加 `serde_json`；`launcher/README.md`：补充语言选择与字体覆盖说明。

## 验证

环境：Windows 11（本地），Rust 1.98.1（按仓库 `rust-toolchain.toml` 锁定；`x86_64-pc-windows-msvc`），VS 2022 Build Tools，Windows SDK 10.0.26100。注：Rust 1.100.1 也能通过全部构建与测试，但产物字节不同，本项目以锁定版本 1.98.1 的构建为准。

- `cargo build --locked --release --target x86_64-pc-windows-msvc -p larp-launcher`（在 `launcher/` 下，上游命令口径）：通过；产物为静态 CRT（`dumpbin /dependents` 无 `VCRUNTIME140.dll`），已嵌入 `lmb-launcher.ico`、PerMonitorV2 清单与 VERSIONINFO（`FileDescription` / `ProductName` / `ProductVersion`），SHA-256 与 Release 附件一致。
- `cargo run --locked --release --example contracts`（上游 README 命令）：通过（exit 0）。
- 上游完整测试命令 `cargo test --locked --release` 在**未打补丁的干净上游 `v0.8.1`** 上同样编译失败：`gui/tests.rs:585/626` 调用的 `CarryJob::stalled` 受 `#[cfg(any(test, debug_assertions))]` 限制，release 测试链接非 test lib 时不可见（E0599），属上游测试代码自身问题，与汉化无关。补丁自身覆盖范围用以下测试验证：
- `cargo test --locked --release -p larp-ui`：98 + 2 项全部通过（含词典完整性 / 占位符校验、CJK 换行测试、goldens、`no_alloc`）。
- `cargo test --locked --release --lib -p larp-launcher`：273 项通过；3 项失败均为环境限制，与本补丁无关：`report::save::tests::linked_save_refused` 需要 `mklink` 符号链接权限（`os error 1314`），两个 `launch::*` 测试仅在并行时相互干扰、单独运行通过。
- `larp-launcher.exe --gui-smoke DIR`，`LARP_LANGUAGE=zh-CN` 与 `en` 各生成 10 张 PNG：Setup（选游戏 / 完成）、Home、Graphics、Graphics（WARP）、Advanced、Display & HDR、Mods、Tools、自定义帧率上限，两种语言均正常渲染，中文无溢出（因本机运行着 Steam，冒烟测试最后一步返回 `FAIL Steam reopened`，属上游已知的环境限制，PNG 均已写出）。
- 用 `System.Drawing.Icon::ExtractAssociatedIcon` 提取汉化 exe 图标确认与官方图标一致（渐变圆角方块 + 播放三角）。

## 已知事项

- 启动器内“更新并重启”会把官方新包覆盖回来（恢复英文 `larp-launcher.exe`），升级后需等本补丁适配新版本。
- 上游未来若启用 `launcher-manifest.json` 签名清单，自编译启动器会因没有 `LARP_RELEASE_KEY_HEX` 进入只读模式；v0.8.1 无此清单，不受影响。
- 依赖 `format!` 的动态文案通过模板匹配翻译；遇到未被词典覆盖的新动态格式会回退显示英文原文（不影响功能）。
- 与上游社区 PR #165（MCTimeRL，基于 v0.8.0 之前的 main）的关系：沿用其 i18n / CJK 字体回退 / 换行思路与 591 条初始词条；PR #165 与 v0.8.1 冲突后由本仓库重新移植（`tr()` 增加模板与分段匹配、`fit()` 先翻译再截断、补齐 v0.8.1 新增界面 905 条词条，并修复 `build.rs` 的 `rc.exe` 查找）。