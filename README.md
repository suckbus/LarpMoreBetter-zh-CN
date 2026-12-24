# LarpMoreBetter 启动器 + 内置菜单汉化（v0.8.1）

给 [LarpMoreBetter](https://github.com/larp-more-better/larp-more-better) 做的简体中文汉化补丁与预编译二进制，覆盖两部分：

- **桌面启动器**（`larp-launcher.exe`）：全界面简体中文；
- **游戏内 F10 设置菜单与 F9 性能 HUD**（`bin/larp.exe` / `bin/larp-znver5.exe`）：内置菜单标签、选项、说明、按钮、提示 toast 与性能面板中文化。

> **非官方汉化。** 与 LarpMoreBetter 作者及上游项目无关，不是官方发行版，也不包含任何游戏文件。问题请提到本仓库的 Issues，不要去上游反馈。
>
> 为什么官方包的 F9/F10 是英文：上游虽然内嵌了 `locales/zh-CN.json`，但 F10 菜单（`larp-ingame-ui`）绝大部分标签、说明、按钮是硬编码英文、未接入 `i18n`，且根目录 `larp-ui` 的字体图集只打包了 Inter（不含中文字形）；F9 性能面板也只接了少数 `perf.*` 行标签。所以仅改语言文件无法让内置菜单显示中文，必须重编引擎。

## 版本对照

| LarpMoreBetter 版本 | 汉化范围 | 补丁 | 说明 | 预编译产物 |
|---|---|---|---|---|
| **v0.8.1**（`v0.8.1-zh.2`） | 启动器 `larp-launcher.exe` + 游戏内 F10 菜单 / F9 性能 HUD（`bin/larp.exe`、`bin/larp-znver5.exe`） | [`v0.8.1/larp-more-better-zh-0.8.1.patch`](v0.8.1/larp-more-better-zh-0.8.1.patch) · 27 文件 +3,591/−96 | [v0.8.1/NOTES.md](v0.8.1/NOTES.md) | Release `v0.8.1-zh.2`（完整覆盖包 zip + 单独 exe） |

补丁针对上游 tag `v0.8.1`（`82a3657a`）源码树。启动器词典 **1,496 条**，内置菜单词典 **612 条**（另复用上游根目录 `locales/zh-CN.json` 里 108 条官方词条，支持 `{0}` 占位符模板与 `" · "` / `"  |  "` 分段翻译）。英文界面路径保持原样（不替换任何源码英文常量），可随时切回英文。

## 预览（v0.8.1）

| 启动器主页 | 启动器图形页 |
|---|---|
| ![主页](v0.8.1/preview/主页.png) | ![图形](v0.8.1/preview/图形.png) |
| **内置 F10 菜单 · 图形** | **内置 F10 菜单 · 控制** |
| ![内置菜单图形](v0.8.1/preview/内置菜单-图形.png) | ![内置菜单控制](v0.8.1/preview/内置菜单-控制.png) |
| **内置 F10 菜单 · 高级模式** | **游戏内性能 HUD** |
| ![内置菜单高级](v0.8.1/preview/内置菜单-高级.png) | ![性能HUD](v0.8.1/preview/性能HUD.png) |

内置菜单与 HUD 样张由本仓库汉化代码渲染生成（`larp-ingame-ui` 集成测试 `tests/zh_menu.rs` 导出，1920×1080 真实排版渲染）。

## 安装（覆盖 3 个 exe，无需重编着色器缓存）

### 方式 A：完整覆盖包（推荐，普通用户）

1. 先解压官方 `LarpMoreBetter-0.8.1.zip` 到任意目录（已有官方 v0.8.1 目录可直接用；`bin/`、`data/`、`lmb.toml`、缓存、mods 都不用动）。
2. 备份你原目录的 `larp-launcher.exe` → `larp-launcher.exe.orig`，`bin\larp.exe` → `bin\larp.exe.orig`（`bin\larp-znver5.exe` 同理）。
3. 把 Release 附件 **`LarpMoreBetter-0.8.1-zh-full.zip`** 解压后，把里面的 `larp-launcher.exe` 和 `bin/` 下的两个 exe 覆盖到官方 v0.8.1 目录对应位置。
4. 双击 `larp-launcher.exe`（或点 Steam 里已添加的 `LMB Launcher` 快捷方式）运行即可。缓存键（`cache_epoch` / `shader_hash`）未改，**不需要重刷着色器缓存**。
5. 回滚：把备份的 `.orig` 改回原文件名即可。

### 方式 B：按 CPU 只换需要的 exe

- **桌面启动器**：任何 CPU 都换根目录 `larp-launcher.exe`（附件名 `larp-launcher-v0.8.1-zh.exe`）。
- **游戏引擎（F10/F9）**：启动器按 CPU 自动二选一：
  - Intel 全系 / AMD 非 Zen 5（如 13600K、7800X3D 等）→ 换 `bin\larp.exe`（附件名 `larp-v0.8.1-zh.exe`，放进 `bin/` 改名为 `larp.exe`）。
  - AMD Zen 5（如 9950X、9700X）→ 换 `bin\larp-znver5.exe`（附件名 `larp-znver5-v0.8.1-zh.exe`，放进 `bin/` 改名为 `larp-znver5.exe`）。

> 兼容说明：v0.8.1 官方包没有 `launcher-manifest.json` 签名清单，启动器 Play 校验走 `bin/version.json`，因此自编译 `larp-launcher.exe` 与自编译 `bin/larp.exe` 均可正常通过启动器校验直接游玩。Steam“添加到 Steam”添加过的快捷方式继续有效（条目指向 `larp-launcher.exe --play`，再拉起 `bin/larp.exe`）。

## 语言切换

- **默认自动跟随系统显示语言**：简体中文 Windows → 启动器、F10 菜单、F9 HUD 都是中文；英文系统 → 全英文。
- **启动器**：`--lang zh-CN` / `LARP_LANGUAGE=zh-CN` 强制中文；`--lang en` / `LARP_LANGUAGE=en` 强制英文。
- **游戏内菜单**：在 F10 菜单中切换 `Language`（语言）选项即可即时切换中文 / 英文；也可用环境变量 `LARP_LANGUAGE=zh-CN`（或 `en`）启动游戏指定。`LARP_LANGUAGE` 对引擎内置 `larp_core::i18n` 与本补丁的 F9/F10 翻译同时生效。

## 汉化了什么 / 没汉化什么

- **启动器**：初始设置、主页、图形 / 显示与 HDR / 控制 / 叠加层与 HUD / 实验性 / 启动前 各设置页、Mods / VISE 页、成就页（54 条内置成就）、工具页、更新、2 MB 大页、页面文件、健康检查、崩溃诊断页、toast / banner 与 Win32 对话框。另修复 `build.rs` 自动查找 Windows SDK `rc.exe`（普通终端自编译也有图标）。
- **游戏内 F10 菜单**：5 个标签页（图形、显示器、控制、叠加层、实验，及开启后的成就页）、简单/高级视图下的设置标签、说明（blurb）、下拉选项值、生效时机徽标（实时 / 重置帧 / 重启）、底部按钮（导出预设、问题反馈包、退出游戏）、快捷键栏、锁定原因、重启横幅、搜索提示、toast 通知与成就页文案。
- **游戏内 F9 性能面板 / HUD**：帧率与 1% 低帧行、帧生成状态行（含帧生成关闭/暂停/回退、Reflex 帧率上限提示）、显存与管线行标签、经典/现代 HUD 面板文字。
- **未汉化**：引擎/驱动底层异常英文报错、日志文件（`logs/`）与 `--report` 内容、命令行 CLI 输出、DLSS/FSR/XeSS/RenoDX/Reinhard 等专有名词与 `200 nits` 这类数值单位（保持通用写法）、未命中词典的极个别新格式动态串（回退英文，不影响功能）。
- `lmb.toml` 键名与取值保持英文（只在显示层翻译）。

## 从源码构建（跟随上游官方方式）

上游引擎构建方式见根目录 `CREDITS.md`，启动器见 `launcher/README.md`；两者都用纯 Cargo 命令构建。Rust 版本由 `rust-toolchain.toml` 锁定为 1.98.1。依赖：Windows x64、Git、Rust（MSVC `x86_64-pc-windows-msvc`）、VS 2022 Build Tools（C++ x64）、Windows SDK（含 `rc.exe` 与 `dxc.exe`）。

```powershell
# 1. 克隆上游 v0.8.1 并套用整合补丁
git clone --depth 1 --branch v0.8.1 https://github.com/larp-more-better/larp-more-better.git larp-more-better-0.8.1
cd larp-more-better-0.8.1
git apply --whitespace=nowarn <本仓库路径>\v0.8.1\larp-more-better-zh-0.8.1.patch

# 2. 编译启动器（上游 launcher/README.md 的原生 MSVC 等价命令；务必保留 --target 以启用 +crt-static）
cd launcher
cargo run --locked --release --example contracts
cargo build --locked --release --target x86_64-pc-windows-msvc -p larp-launcher
# 产物：launcher/target/x86_64-pc-windows-msvc/release/larp-launcher.exe
cd ..

# 3. 编译引擎 larp.exe（上游 CREDITS.md 官方 dist 配置，x86-64-v3 Fat-LTO）
$env:RUSTFLAGS = "-C target-cpu=x86-64-v3"
cargo build --profile dist --locked --target x86_64-pc-windows-msvc -p larp
# 产物：target/x86_64-pc-windows-msvc/dist/larp.exe

# 4. 可选：编译 AMD Zen 5 版引擎（上游 release-znver5 配置）
$env:RUSTFLAGS = "-C target-cpu=znver5"
cargo build --profile release-znver5 --locked --target x86_64-pc-windows-msvc -p larp
# 产物：target/x86_64-pc-windows-msvc/release-znver5/larp.exe（改名为 larp-znver5.exe 放入 bin/）
Remove-Item Env:RUSTFLAGS
```

验证（可选）：

```powershell
cargo test --offline -p larp-core zh_text
cargo test --offline -p larp-ui
cargo test --offline -p larp-ingame-ui
```

> 说明：启动器完整 `cargo test --locked --release` 在未修改的干净上游 `v0.8.1` 上也会因上游测试代码 `CarryJob::stalled` 的 cfg 限制编译失败（E0599），与本补丁无关。中文字体使用系统微软雅黑（`msyh.ttc` 等）运行时加载，不打包字体文件。

## 目录结构

```
LarpMoreBetter-zh-CN/
├─ tools/
│  └─ check_catalog.py                 启动器词典校验脚本（Python 标准库，可选）
├─ v0.8.1/
│  ├─ larp-more-better-zh-0.8.1.patch  针对上游 tag v0.8.1 的整合汉化补丁（启动器 + 内置 F9/F10 菜单）
│  ├─ NOTES.md                         汉化范围、哈希、替换/回滚、未汉化项与验证记录
│  └─ preview/                         启动器与内置菜单渲染样张
├─ CHANGELOG.md
├─ THIRD_PARTY_NOTICES.md
└─ LICENSE                              GPL-3.0（全文）
```

## 许可与致谢

- 本汉化补丁为 LarpMoreBetter 的衍生作品，随上游采用 **GPL-3.0**，见 [LICENSE](LICENSE)；上游版权归 [larp-more-better/larp-more-better](https://github.com/larp-more-better/larp-more-better)（含基础仓库 [larp-frontier](https://git.gtahub.st/cuddlyblanket/larp-frontier) by CuddlyBlanket）及其贡献者所有。
- 启动器汉化框架与首批 591 条词条基于社区 PR #165（作者 MCTimeRL），本仓库在其基础上移植到 v0.8.1 并补全其余 905 条；内置菜单汉化复用了上游根目录 `locales/zh-CN.json` 的部分官方翻译文本。
- 中文字体使用 Windows 系统自带的 **微软雅黑**（`msyh.ttc` 等），不随仓库 / exe 分发任何字体文件；可用 `LARP_UI_FONT_REGULAR` / `LARP_UI_FONT_SEMIBOLD` 指定其他字体。

---

### English summary

Unofficial Simplified Chinese localization for LarpMoreBetter v0.8.1 covering **both** the Desktop Launcher (`larp-launcher.exe`) and the in-game **F10 settings menu / F9 performance HUD** (`bin/larp.exe` and `bin/larp-znver5.exe`). Upstream bundles `locales/zh-CN.json`, but F10 labels/blurbs/buttons are hardcoded English and root `larp-ui` only embeds Inter (no CJK glyphs); this patch adds a display-layer `tr_text` lookup (612 entries + templates, reusing upstream `i18n` language selection) and a system Microsoft YaHei font fallback in `larp-ui`. Prebuilt binaries and a drop-in zip are attached to Release `v0.8.1-zh.2`; replace `larp-launcher.exe` and `bin/larp.exe` (or `bin/larp-znver5.exe` on AMD Zen 5) in a complete official v0.8.1 install. Language follows the OS display language by default (`LARP_LANGUAGE` or the F10 Language option can override). Licensed under GPL-3.0, same as upstream. Not affiliated with the LarpMoreBetter project.
