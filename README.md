# LarpMoreBetter 启动器汉化（larp-launcher.exe）

给 [LarpMoreBetter](https://github.com/larp-more-better/larp-more-better) 的 Windows 桌面启动器（`larp-launcher.exe`）做的简体中文汉化补丁 + 预编译 `larp-launcher.exe`。

> **非官方汉化。** 与 LarpMoreBetter 作者及上游项目无关，不是官方发行版，也不包含任何游戏文件。问题请提到本仓库的 Issues，不要去上游反馈。
>
> 说明：游戏内 **F10 设置菜单** 的中文是上游引擎自带的（仓库根目录 `locales/*.json`，随 Windows 显示语言切换，可用 `LARP_LANGUAGE` 覆盖）；本仓库只汉化**桌面启动器**这一层。

## 版本对照

| LarpMoreBetter 版本 | 启动器 | 补丁 | 说明 | 汉化版 `larp-launcher.exe` |
|---|---|---|---|---|
| **v0.8.1** | `launcher/`（`larp-launcher.exe`；含 v0.8.1 新增的 Mods/VISE、成就、更新器、2 MB 大页、页面文件、系统健康检查、崩溃页） | [`v0.8.1/larp-launcher-zh-0.8.1.patch`](v0.8.1/larp-launcher-zh-0.8.1.patch) · 16 文件 +2,372/−80 | [v0.8.1/NOTES.md](v0.8.1/NOTES.md) | Release 附件 · 10,526,720 B · `df86a93a…03699` |

补丁针对上游 tag `v0.8.1`（`82a3657a`）的源码树。汉化词典共 **1,496 条**；英文界面路径保持原样（不替换任何源码英文常量），可随时切回英文。

## 预览（v0.8.1）

| 主页 | 图形 |
|---|---|
| ![主页](v0.8.1/preview/主页.png) | ![图形](v0.8.1/preview/图形.png) |
| Mods | 工具 |
| ![Mods](v0.8.1/preview/Mods.png) | ![工具](v0.8.1/preview/工具.png) |

样张由 `larp-launcher.exe --gui-smoke` 在 `LARP_LANGUAGE=zh-CN` 下实际渲染生成；`v0.8.1/preview/图标.png` 为从 exe 资源提取的图标。

## 安装（替换 `larp-launcher.exe`）

1. 解压官方 `LarpMoreBetter-0.8.1.zip` 到任意目录（如果已有官方 v0.8.1 目录可跳过）。
2. 备份目录下的 `larp-launcher.exe` → `larp-launcher.exe.orig`。
3. 用本仓库 Release 里的 `larp-launcher-v0.8.1-zh.exe` 覆盖 `larp-launcher.exe`。`bin/`、`data/`、`lmb.toml`、缓存等都不需要动。
4. 双击运行即可。语言按以下优先级自动选择：
   `--lang zh-CN` > 环境变量 `LARP_LANGUAGE=zh-CN` > Windows 显示语言（简体中文）> 英文。
   强制英文：`larp-launcher.exe --lang en`。
5. 回滚：把 `larp-launcher.exe.orig` 改回 `larp-launcher.exe`。

汉化版为自编译 release 构建（`cargo build --locked --release --target x86_64-pc-windows-msvc -p larp-launcher`，与上游 `cargo xwin build` 参数一致的原生 MSVC 构建，启用 `+crt-static` 静态链接）。v0.8.1 的官方发布包没有 `launcher-manifest.json` 签名清单，验证走 `bin/version.json` 路径，因此自编译 exe 与官方 v0.8.1 目录完全兼容；命令行参数、`lmb.toml` 与缓存行为与官方一致。

> 如果以后升级到带 `launcher-manifest.json` 签名的上游版本，自编译启动器会进入“只读”模式（不能改设置），届时需要官方合并汉化或重新适配。

## 汉化了什么 / 没汉化什么

- **已汉化**：启动器全部界面与流程 —— 初始设置（选游戏 / 选画质 / 完成）、主页（预设卡片、系统健康检查、DLC / Steam 按钮、Mods 状态、Beer RR 开关）、图形 / 显示与 HDR / 控制 / 叠加层与 HUD / 实验性 / 启动前 各设置页（设置标签、原始引擎微调标签、选项值与提示文案）、Mods / VISE 页、成就页（含 54 条内置成就名称与描述）、工具页（着色器缓存、存档管理、快照、更新卡片、2 MB 大页、MFG Unlocker、问题反馈）、更新横幅与更新进度、启动进度页、崩溃诊断页、搜索 / 空状态、Win32 窗口标题、文件选择框与消息框。
- **未汉化**：引擎 / 驱动返回的底层异常文本（`{e:#}` 中的英文报错）、日志文件（`logs/`）内容、`--report` 生成的报告内容；`lmb.toml` 的键名与取值保持英文（只在显示层翻译，保证与官方配置兼容）。
- 游戏内 F10 菜单的中文由上游引擎自带，不在本仓库范围。

每版的完整清单、文件哈希、构建验证与已知事项见 [`v0.8.1/NOTES.md`](v0.8.1/NOTES.md)。

## 从源码构建

构建方式完全跟随上游（见上游 `launcher/README.md` 的 *Build and test*）：直接在 `launcher/` 目录下用 Cargo 命令，无额外脚本。Rust 版本由上游 `rust-toolchain.toml` 锁定为 1.98.1。

依赖：Windows x64、Git、Rust（rustup，MSVC 工具链 `x86_64-pc-windows-msvc`）、VS 2022 Build Tools（C++ x64）、Windows SDK（`rc.exe` 与链接器）。跨平台交叉构建才需要额外安装 `cargo-xwin`。

```powershell
# 1. 克隆上游 v0.8.1（GitHub 慢时可换成镜像前缀，如 https://gh-proxy.com/https://github.com/...）
git clone --depth 1 --branch v0.8.1 https://github.com/larp-more-better/larp-more-better.git larp-more-better-0.8.1
cd larp-more-better-0.8.1

# 2. 套用汉化补丁（在本仓库根目录运行；已下载补丁文件则写补丁路径即可）
git apply --whitespace=nowarn <本仓库路径>\v0.8.1\larp-launcher-zh-0.8.1.patch

# 3. 进入 launcher/ 目录，按上游 README 用 Cargo 构建（与上游 Build and test 一致）
cd launcher
cargo test --locked --release -p larp-ui
cargo run --locked --release --example contracts
cargo build --locked --release --target x86_64-pc-windows-msvc -p larp-launcher
```

产物：`launcher/target/x86_64-pc-windows-msvc/release/larp-launcher.exe`。

与上游 README 的差异说明（仅本机原生构建）：

- 上游启动器 README 的构建行是 `cargo xwin build --locked --release --target x86_64-pc-windows-msvc -p larp-launcher`，面向 `cargo xwin` 交叉编译；在装有 VS Build Tools + Windows SDK 的 Windows 本机，把 `cargo xwin build` 换成 `cargo build`（其余参数不变）即可，无需安装 `cargo-xwin`。
- **务必保留 `--target x86_64-pc-windows-msvc`**：上游 `launcher/.cargo/config.toml` 给该 target 配置了 `-C target-feature=+crt-static`（静态链接 C 运行时）。省略 `--target` 时 Cargo 不应用这条配置，编出的 exe 会依赖 `VCRUNTIME140.dll`、且字节哈希不同；带上 `--target` 的产物为自包含静态 CRT exe（与上游 `cargo xwin` 口径一致）。
- 完整测试命令 `cargo test --locked --release` 在未修改的干净上游 `v0.8.1` 上也会因上游测试代码 `gui/tests.rs` 引用 `CarryJob::stalled`（`#[cfg(any(test, debug_assertions))]` 限制）编译失败（E0599），与汉化补丁无关；`-p larp-ui` 测试与 `contracts` 示例可正常通过。

> 图标 / DPI 清单 / 版本信息由 `launcher/apps/larp-launcher/build.rs` 调用 `rc.exe` 嵌入。补丁已让 `build.rs` 自动去 Windows SDK 目录查找 `rc.exe`，普通命令行 / PowerShell 不在 VS 开发者环境也能嵌入图标。

## 目录结构

```
LarpMoreBetter-zh-CN/
├─ tools/
│  └─ check_catalog.py                 词典结构与占位符校验脚本（Python 标准库，可选）
├─ v0.8.1/
│  ├─ larp-launcher-zh-0.8.1.patch      针对上游 tag v0.8.1 的启动器汉化补丁
│  ├─ NOTES.md                          汉化范围、哈希、替换 / 回滚、未汉化项、验证
│  └─ preview/                          中文界面渲染样张（主页 / 图形 / Mods / 工具 / 图标）
├─ CHANGELOG.md
├─ THIRD_PARTY_NOTICES.md
└─ LICENSE                              GPL-3.0（全文）
```

## 发布 Release 时的清单

- 附件：`larp-launcher-v0.8.1-zh.exe`（汉化版 `larp-launcher.exe`）。
- 在 Release 说明里贴出对应源码：上游 tag `v0.8.1` + 本仓库 `v0.8.1/` 补丁（`git apply` 后按上游 Cargo 命令构建），满足 GPL-3.0 对二进制发布“提供对应源码”的要求。
- `v0.8.1/NOTES.md` 的表格已包含官方包 / 官方 exe / 汉化版 exe 的大小与 SHA-256，可直接引用。
- tag 用含版本号的形式（`v0.8.1-zh.1`），附件为 `.exe`。

## 许可与致谢

- 本汉化补丁为 LarpMoreBetter 的衍生作品，随上游采用 **GPL-3.0**，见 [LICENSE](LICENSE)；上游版权归 [larp-more-better/larp-more-better](https://github.com/larp-more-better/larp-more-better)（含基础仓库 [larp-frontier](https://git.gtahub.st/cuddlyblanket/larp-frontier) by CuddlyBlanket）及其贡献者所有。
- 汉化框架与首批 591 条词条基于社区 PR #165（作者 MCTimeRL），本仓库在其基础上重新移植到 v0.8.1 并补全其余 905 条。
- 中文字体使用 Windows 系统自带的 **微软雅黑**（`msyh.ttc` 等，`larp-ui` 惰性加载），不随仓库 / exe 分发任何字体文件；可用 `LARP_UI_FONT_REGULAR` / `LARP_UI_FONT_SEMIBOLD` 指定其他字体。
- 其他第三方组件与完整声明见 [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md)。

---

### English summary

Unofficial Simplified Chinese localization for the Desktop Launcher (`larp-launcher.exe`) of [LarpMoreBetter](https://github.com/larp-more-better/larp-more-better). The in-game F10 menu is already localized upstream; this project covers the launcher only. The patch targets upstream tag `v0.8.1`; a prebuilt `larp-launcher.exe` is attached to Releases. Replace only `larp-launcher.exe` in a complete official v0.8.1 install. To build from source, apply `v0.8.1/larp-launcher-zh-0.8.1.patch` onto upstream tag `v0.8.1` and run `cargo build --locked --release --target x86_64-pc-windows-msvc -p larp-launcher` inside `launcher/` (same Cargo flow as upstream). Licensed under GPL-3.0, same as upstream. Not affiliated with the LarpMoreBetter project.