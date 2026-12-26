# v0.9.1-zh.2 汉化说明与校验记录

- 本版 Release：`v0.9.1-zh.2`（上一版 `v0.9.1-zh.1` Release 保留不删）。
- 上游基准：tag `v0.9.1`（Hotfix），commit `8e9044a022072158ce0f7ff0b7ecd2151727cf10`（前序大版本为 `v0.9.0` Moonshot）。
- 整合补丁：`v0.9.1/larp-more-better-zh-0.9.1.patch`（28 个文件，28 files changed, 4285 insertions(+), 121 deletions(-)）。
- 补丁文件 SHA-256：`9b23f3d985fba22ed43c64d82fab562ca95a807a652763292058665e52c38363`

## 1. 汉化覆盖内容

### 桌面启动器 `larp-launcher.exe`
- 词典：2,137 条（`v0.9.1/zh-CN.json`，LF 规范化 SHA-256 `64277e7f755d4789727ed1b935e1d1dba956cfc9b3bb6ea159bcd4accc6e88ee`）。
- 覆盖：9 标签页、主页与预设卡片、图形/显示/控制/叠加层/实验/启动/模组/工具各设置页、Show/Hide Advanced、SM86 帧生成、成就页（含 54 项成就名称与描述）、工具页全部卡片与提示、Native Setup 原生模式设置向导全流程（目录选择与预检、硬件能力检查、驱动/文件系统/Resizable BAR/DirectStorage 提示、纹理包准备与烘焙/验证、可选着色器预烘焙、暂停/继续/取消/重试状态与错误模板）、toast / banner。
- 本次补全（新增 256 条）：显示页帧率上限“自动 / 无限制”、叠加层“迷你”、启动页“智能（推荐）/ 尚未检查 / 已是最新 / 有可用更新”、模组页说明与空状态、成就页状态词条、设置选项标签（左上/左下、降 1 级/降 2 级、编译线程、键鼠、Square / X + 十字键下等）、Native Setup 各步骤与错误提示（含“设置完成后 {name} 已被更改”），以及保存/导入/更新等 toast 文案。
- 合并适配：v0.9.1 新的 `font::LABEL` / `TypeToken` 样式与二分查找截断逻辑（`fit` 内先 `tr(s)` 再按中文宽度测量截断）；启动器 `larp-ui` 的 `Painter` 绘制层统一 `tr`。
- 保留修复：`build.rs` 自动查找 Windows SDK `rc.exe`（普通终端编译也能嵌入启动器图标、清单与版本信息），并使用上游 `--target x86_64-pc-windows-msvc` 触发 `+crt-static` 静态 CRT。
- 修复内嵌清单跨平台构建问题：`.gitattributes` 固定 `launcher/compat/** text eol=lf`，避免 Windows `core.autocrlf=true` 将 `index.sha256` 等内嵌夹具转为 CRLF 导致 Ed25519 验签失败（本机已实测复现并验证修复）。

### 游戏内 F10 设置菜单与 F9 性能 HUD（Native 运行时 `larp_runtime.dll`）
- v0.9.x 架构下 F10/F9 位于运行时动态库中：安装根目录的 `larp.exe` 由上游 `larp-convert.exe` 本地转换生成并加载 `larp_hal.dll`，再由 `larp_hal.dll` 从同目录加载 `larp_runtime.dll`。`tools/` 下通用版为 `larp_runtime.dll`（x86-64-v3），AMD Zen 5 版为 `larp_runtime_znver5.dll`。
- 词典：645 条静态映射 + `{0}` 占位符模板匹配 + 分隔符分段翻译，受 `larp_core::i18n::language() == "zh-CN"` 控制（跟随系统语言、F10 的 `Language` 选项即时切换、`LARP_LANGUAGE` 环境变量）。
- 字体与绘制：`crates/larp-ui` 的 `Painter` 测量/文本/换行统一走 `tr_text`，并在字体图集中增加系统微软雅黑 `fontdue` 回退（不含字体文件）。
- v0.9.x 新增词条：路径追踪（Lite/Full 说明）、独立 RTAO、全采样率远距离光追阴影、光追 BVH 结构质量与 Ultra+（第 4 级）、F10 菜单样式（现代 / 经典旧版界面）与相关说明、帧生成相机模式（真实（默认）/ 投影及三条投影警告）、太阳阴影锐度、传统音频缓冲限制、右上角按键提示与性能面板分段。

### 安装与补丁工具（自动包）
- `apply_zh_patch.ps1`：PowerShell 5.1+（Win10/11 自带，UTF-8 BOM）自动补丁脚本，`安装汉化.cmd` / `还原英文.cmd` 优先调用；找不到 `powershell.exe` 时 `.cmd` 自动回退 Python 版。支持自动识别安装目录（脚本所在目录 → 上一级 → 当前目录）；识别不到时输出中文说明，可拖入目录或按回车弹出图形文件夹选择窗口（`System.Windows.Forms.FolderBrowserDialog`），输入 Q 退出，未选择前不改动任何文件；未完成 Native Setup 或目录不存在的报错均为中文。备份格式与 Python 版兼容（`zh_backup/backup-index.json`）。
- `apply_zh_patch.py`：Python 3.8+ 标准库版同功能脚本，保留为备用（命令行 `--install-dir` / `--restore`）。
- 两个 zip：手动覆盖包 `LarpMoreBetter-0.9.1-zh-manual.zip`（仅 3 个预设路径条目：`larp-launcher.exe`、`tools/larp_runtime.dll`、`tools/larp_runtime_znver5.dll`）；自动包 `LarpMoreBetter-0.9.1-zh-patch.zip`（ps1/py 脚本、cmd、使用说明与 `zh_payload/`）。

## 2. 预编译产物哈希（两个 Release zip 内）

| 文件 / 包内位置 | 大小 | SHA-256 |
|---|---|---|
| `larp-launcher.exe（手动包根目录 / 自动包 zh_payload/）` | 11,944,960 B | `024dcf2f22d36702d95f03a3b6281c5f17d16dd24281a4de01e25acb7c7d3ffd` |
| `larp_runtime.dll（手动包 tools/ / 自动包 zh_payload/，通用 x86-64-v3）` | 36,976,640 B | `b8412edbc19606eaef44044be3756d4fd84d70398d9b15d3a5e0ea56a4e773f7` |
| `larp_runtime_znver5.dll（手动包 tools/ / 自动包 zh_payload/，AMD Zen 5）` | 37,357,056 B | `3b2406f30475fa125f520f045c9192be55384489af33274abbcb1597f430d689` |

ZIP 附件哈希（Release 全部附件）：

| 附件 | 大小 | SHA-256 |
|---|---|---|
| `LarpMoreBetter-0.9.1-zh-manual.zip（手动覆盖包）` | 35,860,164 B | `098b9a7932ab9d282c928adecb4b7f7facfa21656679c436564c3fafc45798e9` |
| `LarpMoreBetter-0.9.1-zh-patch.zip（自动补丁包）` | 35,874,690 B | `da056975dbd8b07e12dc49553d0f498af992054ef6fa2e20437ebf043bfdd11a` |

> 分发范围说明：本仓库 Release 仅分发上述两个 zip，**不托管上游官方完整 zip 包**（上游包内包含第三方图形运行库 DLL 与转换工具）。准备全新安装的用户请自行从上游官方渠道获取 v0.9.1 zip，在运行 Native Setup 前把手动覆盖包解压到其根目录覆盖即可（包内路径已预设：根目录 `larp-launcher.exe`、`tools/larp_runtime.dll`、`tools/larp_runtime_znver5.dll`；哈希由 Native Setup 从汉化 DLL 自动生成）；已完成 Native Setup 的用户使用自动补丁包（解压到安装根目录，双击 `安装汉化.cmd` 同步哈希）。

> 通用版与 Zen 5 版两个 `larp_runtime*.dll` 放在 `tools/` 下作为 Native Setup 的输入；安装根目录实际加载的 `larp_runtime.dll` 由 Native Setup 按 CPU 选择复制（Zen 5 机器上根目录 `larp_runtime.dll` 的内容即 Zen 5 运行时字节，哈希也按该运行时记录）。补丁脚本（`apply_zh_patch.ps1` 与 `apply_zh_patch.py`）按 `moonshot-setup.json` 里记录的 `conversion.runtime_variant` 自动选择对应字节放置到根目录与 `tools/`，因此两种机器上 `check_ready` 的暂存与根目录哈希检查均一致通过。

## 3. 构建命令（与上游官方一致）

- 启动器（在 `launcher/` 目录内，Rust 1.98.1）：
  `cargo build --locked --release --target x86_64-pc-windows-msvc -p larp-launcher`
- 通用运行时（仓库根目录，`-C target-cpu=x86-64-v3`）：
  `RUSTFLAGS="-C target-cpu=x86-64-v3" cargo build --profile dist --locked --target x86_64-pc-windows-msvc -p larp --lib`
  取 `target/x86_64-pc-windows-msvc/dist/larp_runtime.dll`。
- Zen 5 运行时（仓库根目录，`-C target-cpu=znver5`）：
  `RUSTFLAGS="-C target-cpu=znver5" cargo build --profile release-znver5 --locked --target x86_64-pc-windows-msvc -p larp --lib`
  取 `target/x86_64-pc-windows-msvc/release-znver5/larp_runtime.dll` 并改名为 `larp_runtime_znver5.dll`。
- 本仓库自编译原生运行时大小与官方预编译略有差异属正常现象（编译环境 / 链接器优化差异），已通过导出表 ABI 比对（见下）。

## 4. 本地验证记录

- `cargo test -p larp-core zh_text`：通过（表排序、占位符一致、语言开关生效）。
- `cargo test -p larp-ui`（引擎 UI crate）：93 项通过。
- `cargo test -p larp-ingame-ui --test zh_menu`：通过（无头渲染中文 F10 与 HUD，确认字形无缺失与英文回退）。
- 启动器侧 `cargo test -p larp-ui --lib i18n`：3 项通过（含词典占位符与不可恒等翻译约束测试，覆盖 2,137 条词典）。
- 启动器 `--gui-smoke`（`LARP_LANGUAGE=zh-CN`）：在隔离临时 fixture 下渲染主页/图形/显示/控制/叠加层/实验性/启动/模组/工具 9 个标签页与成就页截图，逐张核对已全部中文化（Series S、HDR、HUD、F10、Steam、v0.8、MB 等品牌/单位词保留）；仅末尾上游已知的本机 Steam 打开状态下 `FAIL Steam reopened` 等快速验证提示，所有 PNG 均正常写出。
- 干净源码验证：在全新 detached worktree（`8e9044a`）上执行 `git apply --check` 退出码 0（28 个文件，28 files changed, 4285 insertions(+), 121 deletions(-)）。
- Native 运行时 DLL 导出表核对：通用汉化 `larp_runtime.dll` 与官方 `tools/larp_runtime.dll`、Zen 5 汉化 `larp_runtime_znver5.dll` 与官方 `tools/larp_runtime_znver5.dll` 的导出符号集合均完全一致（各 4 个导出函数：`D3D12SDKPath`、`D3D12SDKVersion`、`nvi_register_ped_hook_v1`、`nvi_runtime_init_v1`），兼容官方 `larp_hal.dll` 的加载入口。
- `apply_zh_patch.py` 验证：用真实打包的 `LarpMoreBetter-0.9.1-zh-patch.zip` 在 4 组仿真安装（通用/Zen 5 变体 × runtime-compiler/local-pack VPC9 着色器包）上实测：① 解压进安装根目录后所有原有文件哈希不变（payload 在 `zh_payload/` 子目录，零覆盖）；② 执行包内 `安装汉化.cmd` 4 组全部退出码 0 并自检通过；③ 用上游真实 Rust 函数 `native_setup::ready::check_ready_with_runtime_variant` 对 4 组打补丁后的目录校验全部通过；④ 执行包内 `还原英文.cmd` 4 组全部恢复原始文件字节并通过上游 `check_ready` 与脚本自检。
- `apply_zh_patch.ps1`（Windows PowerShell 5.1.26100）验证：同一套 4 组仿真安装上，① 不带参数运行（自动识别脚本所在目录）4 组退出码 0 并自检通过；② 打补丁后用上游真实 Rust `check_ready_with_runtime_variant` 校验 4 组全部通过；③ `-Restore` 还原 4 组全部与打补丁前逐文件 SHA-256 一致并通过 `check_ready`；④ 解压到安装目录下一级子文件夹时自动识别上一级成功；⑤ 未识别到目录时输出中文说明、输入 Q 取消且不改动文件；⑥ `-InstallDir` 指向未完成 Native Setup 的目录时给出中文报错；⑦ 经 `安装汉化.cmd` / `还原英文.cmd` 双击路径调用 PowerShell 版成功；⑧ Python 版后备脚本仍可正常应用与还原（备份索引互通）。
- 手动覆盖包 `LarpMoreBetter-0.9.1-zh-manual.zip` 核对：仅含 `larp-launcher.exe`、`tools/larp_runtime.dll`、`tools/larp_runtime_znver5.dll` 三个条目，路径与官方安装根目录一致，解压覆盖即可；三个条目字节与上表哈希一致；包内不含上游第三方文件与游戏文件。
- 补丁 zip 内容与哈希已与本地汉化产物逐一比对一致，且包内 `使用说明.txt` 与 README/Release 正文的安装说明一致。
- 未做事项：本仓库构建环境没有用户本机游戏源文件，因此**没有在真实游戏目录上跑完整的 Native Setup 转换与进游戏实测**。
