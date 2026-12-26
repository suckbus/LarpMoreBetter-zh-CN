# LarpMoreBetter 启动器 + 内置菜单简体中文汉化

给 LarpMoreBetter 做的非官方简体中文汉化，覆盖两部分：

- **桌面启动器**（`larp-launcher.exe`）：全界面简体中文；
- **游戏内 F10 设置菜单与 F9 性能 HUD**：内置菜单标签、选项、说明、按钮、提示 toast 与性能面板中文化。

当前适配最新版 **LarpMoreBetter v0.9.1**（含 v0.9.0 “Moonshot” Native 运行时与全新 Native Setup 流程、9 标签页启动器界面，以及 v0.9.x 新增的路径追踪、光追 BVH 质量、F10 菜单样式等选项）。

> **非官方汉化。** 与 LarpMoreBetter 作者及上游项目无关，不是官方发行版，也不包含任何游戏文件。问题请提到本仓库的 Issues，不要去上游反馈。

> 作者 B 站：[DDBirds](https://space.bilibili.com/192426856)

## 版本对照

| 上游版本 | 汉化 tag | 覆盖范围 | 补丁 | 说明与哈希 | 预编译包 |
|---|---|---|---|---|---|
| **v0.9.1** | `v0.9.1-zh.1` | 启动器 `larp-launcher.exe` + Native 运行时 F10/F9（`larp_runtime.dll`、`larp_runtime_znver5.dll`） | [`v0.9.1/larp-more-better-zh-0.9.1.patch`](v0.9.1/larp-more-better-zh-0.9.1.patch) | [v0.9.1/NOTES.md](v0.9.1/NOTES.md) | Release `v0.9.1-zh.1` |
| v0.8.1 | `v0.8.1-zh.2` | 旧托管架构：启动器 + `bin/larp.exe` / `bin/larp-znver5.exe` | [`v0.8.1/`](v0.8.1/) | [v0.8.1/NOTES.md](v0.8.1/NOTES.md) | 历史 Release `v0.8.1-zh.2` |

补丁针对上游 tag `v0.9.1`（commit `8e9044a0`）源码树。启动器词典 **1,881 条**（`v0.9.1/zh-CN.json`，可运行 `python tools/check_catalog.py` 校验），内置菜单词典 **645 条**（支持 `{0}` 占位符模板与 `" · "` 分段匹配，并复用上游根目录 `locales/zh-CN.json` 官方词条）。源码英文常量保持不变，仅在绘制层翻译。

## v0.9.x 与旧版的关键差异（装之前必看）

v0.9.0 起，上游改为 **Native PC 运行时**：

- 首次运行启动器进入 **Native Setup（原生模式设置）**，用 `larp-convert.exe` 从你本机合法游戏文件在本地生成安装根目录的 `larp.exe`。
- 根目录 `larp.exe` 加载 `larp_hal.dll`，再由它加载同目录的 **`larp_runtime.dll`**（在 `tools/` 下的源文件为 `larp_runtime.dll` 与 Zen 5 专用的 `larp_runtime_znver5.dll`）。**F10 与 F9 界面都在这两个运行时 DLL 里**，不再是旧版的 `bin/larp.exe`。
- Native Setup 会把运行时 DLL 的 SHA-256 写进 `larp-manifest.json`、`moonshot-setup.json` 以及本地着色器包索引键；启动器每次启动和开玩前都会走 `check_ready` 校验这些哈希。
  - 因此：**已完成 Native Setup 的安装，不能只手动替换 DLL 了事**（会被哈希校验拒绝）；请在运行 Native Setup 前按下方方式 A 预替换文件重走设置，或用方式 B 补丁包脚本自动同步哈希。
- v0.8.x → v0.9.x 属于架构升级：首次 Native Setup 需重新生成本地着色器/纹理包，建议预留约 **65 GB** 可用磁盘空间；缓存格式 epoch（`v090-1`）与纹理包按上游规则处理。

## 安装方式（按是否已跑过 Native Setup 二选一）

> 本仓库 Release 只分发**补丁包和我们自行编译的 3 个二进制文件**，不镜像、不分发上游官方完整 zip 包（上游整包内带有 NVIDIA / Intel / AMD 的图形运行库 DLL 与转换工具）。全新安装所需的官方包请你自行从上游官方渠道获取。

### 方式 A：尚未运行 Native Setup（全新安装或重装 v0.9.1）

附件（从 Release 下载 3 个原名单独文件）：`larp-launcher.exe`、`larp_runtime.dll`、`larp_runtime_znver5.dll`（也可从补丁包的 `zh_payload/` 里取到同样这 3 个文件）。

1. 完全退出游戏与旧启动器，自行从上游官方渠道获取 **`LarpMoreBetter-0.9.1.zip`** 原版包并解压到一个新目录（**先不要运行 `larp-launcher.exe`**）。
2. 在运行 Native Setup **之前**，把 3 个文件按原名放入对应位置覆盖：
   - `larp-launcher.exe` → 包根目录的 `larp-launcher.exe`（替换启动器）；
   - `larp_runtime.dll` → 包内 `tools/larp_runtime.dll`（通用 x86-64-v3 运行时）；
   - `larp_runtime_znver5.dll` → 包内 `tools/larp_runtime_znver5.dll`（AMD Zen 5 专用运行时）。
3. 覆盖完成后双击 `larp-launcher.exe`，进入中文 **原生模式设置（Native Setup）**，按界面指引选择源文件夹、安装文件夹并完成转换与纹理/着色器准备。
4. Native Setup 会直接从这 3 个汉化文件记录运行时哈希并生成本地清单与日志，转换完成后正常点“开始游戏”即可，**无需任何手动改哈希或重新烘焙补丁**。

> 已经完成 Native Setup 的安装目录**不要用纯手动替换**（会被哈希校验拒绝），请用下面的方式 B。

### 方式 B：已完成 v0.9.1 Native Setup 的安装（补丁包自动处理哈希）

附件：`LarpMoreBetter-0.9.1-zh-patch.zip`（约 34 MB，只含自编译汉化文件与补丁脚本，不含上游整包或第三方图形 DLL）。

1. 确认你的安装目录已完成 v0.9.1 Native Setup（根目录存在 `larp.exe`、`larp-manifest.json`、`larp-manifest.sha256`）。完全关闭游戏与启动器。
2. 把补丁 zip 完整解压**直接放进该安装根目录**（只新增脚本、`zh_payload/` 子目录与说明，解压时不覆盖任何现有文件）。
3. 电脑装有 Python 3.10+ 的情况下，双击 **`安装汉化.cmd`** 即可。也可以手动在终端执行：
   `python apply_zh_patch.py --install-dir "你的安装目录"`
4. 脚本会自动：备份原文件到安装目录下的 `zh_backup/`、按当前变体（generic / znver5）替换根目录与 `tools/` 的对应运行时 DLL 和 `larp-launcher.exe`，并同步更新 `larp-manifest.json` / `larp-manifest.sha256` / `moonshot-setup.json` / `release-manifest.json` 中的相关哈希，然后按上游 `check_ready` 等价规则自检。
5. 自检通过后直接打开 `larp-launcher.exe` 正常游玩，不需要重新烘焙纹理包或着色器。
6. **还原英文**：双击 **`还原英文.cmd`**，或执行 `python apply_zh_patch.py --install-dir "你的安装目录" --restore`，从 `zh_backup` 恢复全部原文件。

## 语言切换与界面回退

- **默认跟随 Windows 显示语言**：简体中文系统 → 启动器与游戏内菜单显示中文；非中文系统 → 英文。
- **启动器**：`--lang zh-CN` / `LARP_LANGUAGE=zh-CN` 指定中文；`--lang en` / `LARP_LANGUAGE=en` 指定英文。
- **游戏内 F10 菜单**：在设置里切换 `Language`（语言）选项可**即时切换中 / 英文**；也可用环境变量 `LARP_LANGUAGE` 指定。
- 切换英文时源码英文原文完整保留，F10 切到 Classic（经典）菜单样式同样支持中文词典。

## 汉化范围与未汉化项

- **启动器**：9 个标签页（主页、图形、显示、控制、叠加层、实验性、启动、模组、工具）、Native Setup 全流程向导（源/安装目录选择、硬件能力检查、DirectStorage 与 Resizable BAR 预检说明、纹理包准备/烘焙/验证、可选着色器预烘焙、取消/暂停/恢复与错误提示）、Show/Hide Advanced、画质预设与导入导出、SM86 帧生成下载安装、Mods 拖放与安全提示、成就页、工具页全部卡片、2 MB 大页 / 页面文件 / 驱动配置覆盖提示、toast 与弹窗。附带自动定位 Windows SDK `rc.exe` 的构建修复（普通终端自编译也带图标）。
- **游戏内 F10 菜单与 F9 HUD**：图形/显示器/控制/叠加层/实验各标签页、简单与高级模式、经典（Legacy OG）与现代菜单样式、路径追踪 / 独立 RTAO / 光追 BVH / 帧生成相机模式（含投影警告）等 v0.9.x 新项、按钮、页脚快捷键、生效时机标签、toast 与 F9 性能面板中文标签。
- **未汉化**：引擎与驱动底层英文报错、日志文件与 `--report` 输出、CLI 文本、DLSS / FSR / XeSS / NVIDIA Reflex 等品牌专有名词、极少数未入词典的新动态串（回退英文，不影响功能）。`lmb.toml` 键名与取值保持英文（仅显示层翻译）。

## 预览（v0.9.1）

| 启动器主页 | 启动器图形页 |
|---|---|
| ![主页](v0.9.1/preview/主页.png) | ![图形](v0.9.1/preview/图形.png) |
| **启动器工具页** | **F10 图形页** |
| ![工具](v0.9.1/preview/工具.png) | ![F10图形](v0.9.1/preview/内置菜单-图形.png) |
| **F10 实验页（路径追踪等新项）** | **游戏内性能 HUD** |
| ![F10实验](v0.9.1/preview/内置菜单-实验页.png) | ![性能HUD](v0.9.1/preview/性能HUD.png) |

内置菜单与 HUD 样张由汉化代码通过 `crates/larp-ingame-ui/tests/zh_menu.rs` 无头渲染生成（1920×1080 真实排版），启动器样张来自上游 `--gui-smoke` 界面冒烟测试。

## 从源码构建（跟随上游官方 Cargo 构建方式）

1. 自行获取上游 **`v0.9.1` tag**（commit `8e9044a0`）源码压缩包并解压（本仓库不提供上游源码镜像与仓库链接）。
2. 解压进入源码根目录，执行：
   ```powershell
   git apply --whitespace=nowarn "<本仓库路径>\v0.9.1\larp-more-better-zh-0.9.1.patch"
   ```
   > **换行符注意**：Windows 上若 Git 配置为 `core.autocrlf=true`，`launcher/compat/` 下内嵌夹具若被转成 CRLF 会导致签名/哈希校验失败。本补丁在 `.gitattributes` 固定了 `launcher/compat/** text eol=lf`；若你是在已存在的 CRLF 工作副本上 `git apply`（未重新 checkout 未改文件），请重新解压干净源码后再打补丁，确保 `launcher/compat/` 保持 LF。
3. 环境：Windows x64、Rust **1.98.1**（`rust-toolchain.toml` 锁定，MSVC `x86_64-pc-windows-msvc`）、VS 2022 Build Tools（C++ x64）、Windows SDK（`rc.exe`、`dxc.exe`）。
4. 按上游 `CREDITS.md` 官方参数编译（Native 模式只需要运行时 `--lib` 的 `larp_runtime.dll`；安装根目录 `larp.exe` 由上游转换器在本地生成）：
   ```powershell
   # 1) 桌面启动器（务必带 --target 以启用 launcher/.cargo/config.toml 的 +crt-static 静态 CRT）
   Set-Location launcher
   cargo build --locked --release --target x86_64-pc-windows-msvc -p larp-launcher
   # 产物：launcher/target/x86_64-pc-windows-msvc/release/larp-launcher.exe
   Set-Location ..

   # 2) 通用 x86-64-v3 运行时 DLL（dist Fat-LTO profile）
   $env:RUSTFLAGS = "-C target-cpu=x86-64-v3"
   cargo build --profile dist --locked --target x86_64-pc-windows-msvc -p larp --lib
   # 产物：target/x86_64-pc-windows-msvc/dist/larp_runtime.dll

   # 3) AMD Zen 5 专用运行时 DLL（release-znver5 profile）
   $env:RUSTFLAGS = "-C target-cpu=znver5"
   cargo build --profile release-znver5 --locked --target x86_64-pc-windows-msvc -p larp --lib
   # 产物：target/x86_64-pc-windows-msvc/release-znver5/larp_runtime.dll（作为包内 larp_runtime_znver5.dll）
   Remove-Item Env:RUSTFLAGS
   ```
5. 验证（可选）：
   ```powershell
   cargo test --offline -p larp-core zh_text
   cargo test --offline -p larp-ui
   cargo test --offline -p larp-ingame-ui --test zh_menu
   ```

## 仓库结构与许可

```
LarpMoreBetter-zh-CN/
├─ tools/
│  ├─ check_catalog.py                 词典结构与占位符校验脚本（Python 标准库）
│  └─ apply_zh_patch.py                已完成 Native Setup 的补丁应用/还原脚本（同时用于补丁包）
├─ v0.9.1/
│  ├─ larp-more-better-zh-0.9.1.patch  针对上游 tag v0.9.1 的整合汉化补丁
│  ├─ zh-CN.json                       启动器简体中文词典（便于独立校验）
│  ├─ NOTES.md                         汉化细节、产物 SHA-256、替换与验证记录
│  └─ preview/                         启动器与内置菜单中文渲染样张
├─ v0.8.1/                             历史 v0.8.1 汉化资料（保留不覆盖）
├─ CHANGELOG.md
├─ THIRD_PARTY_NOTICES.md
└─ LICENSE                             GPL-3.0
```

- **致谢**：感谢 LarpMoreBetter 项目及其贡献者，以及上游 CREDITS 列出的基础项目与贡献者（larp-frontier by CuddlyBlanket、skodar、Beer、Vodka、RenoDX / clshortfuse、SAxense 等）、社区汉化 PR #165 作者 MCTimeRL。
- 本汉化补丁为 LarpMoreBetter 的衍生作品，随上游采用 **GPL-3.0**，见 [LICENSE](LICENSE)。上游版权归 LarpMoreBetter 项目及其贡献者、以及上游致谢列出的基础项目与贡献者（larp-frontier by CuddlyBlanket、skodar、Beer、Vodka、RenoDX / clshortfuse、SAxense 等）所有。
- 启动器 i18n 框架与首批 591 条词条源自社区 PR #165（作者 MCTimeRL），经本仓库移植到 v0.8.1 / v0.9.1 并扩充；内置菜单汉化复用了部分上游官方 `zh-CN.json` 文本。
- 中文字体在运行时加载系统自带微软雅黑（`msyh.ttc` 等），**不分发任何字体文件**；可用 `LARP_UI_FONT_REGULAR` / `LARP_UI_FONT_SEMIBOLD` 指定其他中文字体。

---

### English summary

Unofficial Simplified Chinese localization for **LarpMoreBetter v0.9.1**, covering the desktop launcher (`larp-launcher.exe`) and the in-game F10 settings menu / F9 performance HUD inside the Native runtime DLLs (`larp_runtime.dll` and `larp_runtime_znver5.dll`). Because v0.9.x uses Native Setup and binds runtime DLL hashes in `larp-manifest.json` and `moonshot-setup.json`, this repo only distributes the patch package and three self-built standalone binaries (not a mirror of upstream's full archive). Before running Native Setup, drop those three prebuilt files (`larp-launcher.exe`, `larp_runtime.dll`, `larp_runtime_znver5.dll`) into your own official `LarpMoreBetter-0.9.1.zip` extraction; for installs that already completed Native Setup, use the patch package's `apply_zh_patch.py` helper. Language follows the OS display language by default and can be overridden with `--lang`, `LARP_LANGUAGE`, or the F10 `Language` option. GPL-3.0, same as upstream. Unofficial and unaffiliated with LarpMoreBetter.
