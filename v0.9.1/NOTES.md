# v0.9.1-zh.1 汉化说明与校验记录

- 上游基准：tag `v0.9.1`（Hotfix），commit `8e9044a022072158ce0f7ff0b7ecd2151727cf10`（前序大版本为 `v0.9.0` Moonshot）。
- 整合补丁：`v0.9.1/larp-more-better-zh-0.9.1.patch`（28 个文件，28 files changed, 4029 insertions(+), 121 deletions(-)）。
- 补丁文件 SHA-256：`7c5b1c40891d5705594cb791193af64eb7c6a2797b1de89aedba5167393e1ca2`

## 1. 汉化覆盖内容

### 桌面启动器 `larp-launcher.exe`
- 词典：1,881 条（`v0.9.1/zh-CN.json`，LF 规范化 SHA-256 `8780636429ac94ef232c4de1c80994f4797a129920b042ca938fb41cc5b2cc02`）。
- 覆盖：9 标签页、主页与预设卡片、图形/显示/控制/叠加层/实验/启动/模组/工具各设置页、Show/Hide Advanced、SM86 帧生成、成就页、工具页全部卡片与提示、Native Setup 原生模式设置向导全流程（目录选择与预检、硬件能力检查、驱动/文件系统/Resizable BAR/DirectStorage 提示、纹理包准备与烘焙/验证、可选着色器预烘焙、暂停/继续/取消/重试状态与错误模板）、toast / banner。
- 合并适配：v0.9.1 新的 `font::LABEL` / `TypeToken` 样式与二分查找截断逻辑（`fit` 内先 `tr(s)` 再按中文宽度测量截断）；启动器 `larp-ui` 的 `Painter` 绘制层统一 `tr`。
- 保留修复：`build.rs` 自动查找 Windows SDK `rc.exe`（普通终端编译也能嵌入启动器图标、清单与版本信息），并使用上游 `--target x86_64-pc-windows-msvc` 触发 `+crt-static` 静态 CRT。
- 修复内嵌清单跨平台构建问题：`.gitattributes` 固定 `launcher/compat/** text eol=lf`，避免 Windows `core.autocrlf=true` 将 `index.sha256` 等内嵌夹具转为 CRLF 导致 Ed25519 验签失败（本机已实测复现并验证修复）。

### 游戏内 F10 设置菜单与 F9 性能 HUD（Native 运行时 `larp_runtime.dll`）
- v0.9.x 架构下 F10/F9 位于运行时动态库中：安装根目录的 `larp.exe` 由上游 `larp-convert.exe` 本地转换生成并加载 `larp_hal.dll`，再由 `larp_hal.dll` 从同目录加载 `larp_runtime.dll`。`tools/` 下通用版为 `larp_runtime.dll`（x86-64-v3），AMD Zen 5 版为 `larp_runtime_znver5.dll`。
- 词典：645 条静态映射 + `{0}` 占位符模板匹配 + 分隔符分段翻译，受 `larp_core::i18n::language() == "zh-CN"` 控制（跟随系统语言、F10 的 `Language` 选项即时切换、`LARP_LANGUAGE` 环境变量）。
- 字体与绘制：`crates/larp-ui` 的 `Painter` 测量/文本/换行统一走 `tr_text`，并在字体图集中增加系统微软雅黑 `fontdue` 回退（不含字体文件）。
- v0.9.x 新增词条：路径追踪（Lite/Full 说明）、独立 RTAO、全采样率远距离光追阴影、光追 BVH 结构质量与 Ultra+（第 4 级）、F10 菜单样式（现代 / 经典旧版界面）与相关说明、帧生成相机模式（真实（默认）/ 投影及三条投影警告）、太阳阴影锐度、传统音频缓冲限制、右上角按键提示与性能面板分段。

## 2. 预编译产物哈希（Release 附件）

| 文件 / 对应包内位置 | 大小 | SHA-256 |
|---|---|---|
| `larp-launcher.exe（独立附件，同名替换）` | 11,924,480 B | `5465bc58229d7d447b008ae02a3ac996b7f3adeb41930a2cdbeedb2b390142e1` |
| `larp_runtime.dll（独立附件，对应 tools/larp_runtime.dll 通用版）` | 36,976,640 B | `b8412edbc19606eaef44044be3756d4fd84d70398d9b15d3a5e0ea56a4e773f7` |
| `larp_runtime_znver5.dll（独立附件，对应 tools/larp_runtime_znver5.dll Zen 5 版）` | 37,357,056 B | `3b2406f30475fa125f520f045c9192be55384489af33274abbcb1597f430d689` |

ZIP 附件哈希：

| 附件 | 大小 | SHA-256 |
|---|---|---|
| `LarpMoreBetter-0.9.1-zh-patch.zip` | 35,862,453 B | `ea346a19be015aa751caca05c7abb2a10ba7b576b135a9def3462646994ee3a5` |

> 分发范围说明：本仓库 Release 仅分发补丁 zip 与上表 3 个自编译二进制文件，**不托管上游官方完整 zip 包**（上游包内包含第三方图形运行库 DLL 与转换工具）。准备全新安装的用户请自行从上游官方渠道获取 v0.9.1 zip，在运行 Native Setup 前预替换上述 3 个同名文件即可（效果相同，哈希由 Native Setup 从汉化 DLL 自动生成）。

> 通用版与 Zen 5 版两个 `larp_runtime*.dll` 放在 `tools/` 下作为 Native Setup 的输入；安装根目录实际加载的 `larp_runtime.dll` 由 Native Setup 按 CPU 选择复制（Zen 5 机器上根目录 `larp_runtime.dll` 的内容即 Zen 5 运行时字节，哈希也按该运行时记录）。补丁包脚本 `apply_zh_patch.py` 按 `moonshot-setup.json` 里记录的 `conversion.runtime_variant` 自动选择对应字节放置到根目录与 `tools/`，因此两种机器上 `check_ready` 的暂存与根目录哈希检查均一致通过。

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
- 启动器侧 `cargo test -p larp-ui`：全部通过（98 + 2 项，含词典占位符与不可恒等翻译约束测试）。
- 启动器 `--gui-smoke`（`LARP_LANGUAGE=zh-CN`）在隔离临时 fixture 下渲染 11 张各页面截图，人工核对 9 标签页、主页、图形、实验性、工具页中文显示正常（仅末尾上游已知的本机 Steam 打开状态下 `FAIL Steam reopened` 提示，所有 PNG 均正常写出）。注意本机另发现上游 `larp-launcher` 完整 `cargo test --release` 在 `gui/tests.rs` 引用 `#[cfg(any(test, debug_assertions))]` 符号存在编译限制（dev profile 测试正常），非本汉化引入。
- 干净源码验证：在全新 detached worktree（`8e9044a`）上执行 `git apply --check` 与 `git apply` 均退出码 0，应用后的 4 个新增文件与分支内容逐字节一致（换行符规范化后）。
- Native 运行时 DLL 导出表核对：通用汉化 `larp_runtime.dll` 与官方 `tools/larp_runtime.dll`、Zen 5 汉化 `larp_runtime_znver5.dll` 与官方 `tools/larp_runtime_znver5.dll` 的导出符号集合均完全一致（各 4 个导出函数：`D3D12SDKPath`、`D3D12SDKVersion`、`nvi_register_ped_hook_v1`、`nvi_runtime_init_v1`），兼容官方 `larp_hal.dll` 的加载入口。
- `apply_zh_patch.py` 验证：用真实打包的 `LarpMoreBetter-0.9.1-zh-patch.zip` 在 4 组仿真安装（通用/Zen 5 变体 × runtime-compiler/local-pack VPC9 着色器包）上实测：① 解压进安装根目录后所有原有文件哈希不变（payload 在 `zh_payload/` 子目录，零覆盖）；② 执行包内 `安装汉化.cmd` 4 组全部退出码 0 并自检通过；③ 用上游真实 Rust 函数 `native_setup::ready::check_ready_with_runtime_variant` 对 4 组打补丁后的目录校验全部通过；④ 执行包内 `还原英文.cmd` 4 组全部恢复原始文件字节并通过上游 `check_ready` 与脚本自检。
- 补丁 zip 内容与哈希已与本地汉化产物逐一比对一致，且包内 `使用说明.txt` 指向安装说明无误。
- 未做事项：本仓库构建环境没有用户本机游戏源文件，因此**没有在真实游戏目录上跑完整的 Native Setup 转换与进游戏实测**。建议先用非破坏副本验证或在你的安装目录按 README 方式 B 实测通过后再正式推送发布（本仓库维持本地就绪，等待确认）。
