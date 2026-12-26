# Third-party notices

This project is a community Simplified Chinese localization (derivative work) of the LarpMoreBetter desktop launcher and in-game UI runtime, distributed under GPL-3.0 (see `LICENSE`). Upstream source repository links are intentionally omitted in this repository's public docs; obtain upstream source from its official releases/tags.

## LarpMoreBetter

- LarpMoreBetter (GPL-3.0). The patch under `v0.9.1/` applies to upstream tag `v0.9.1` (commit `8e9044a0`), and the historical patch under `v0.8.1/` applies to upstream tag `v0.8.1`. Upstream copyright belongs to the LarpMoreBetter project and its contributors.
- Upstream lineage includes larp-frontier by CuddlyBlanket (GPL-3.0-or-later) and credits listed in upstream `CREDITS.md` (skodar, Beer, Vodka, RenoDX / clshortfuse, dualsense-ps5-compatibility, SAxense and community contributors).

## Community localization

- The i18n framework (embedded catalog, CJK system-font fallback, CJK line wrapping) and the initial 591 launcher catalog entries are based on upstream pull request #165 by **MCTimeRL** ("launcher: add Simplified Chinese UI localization"), adapted to v0.8.1 and v0.9.1 in this repository with additional translations.

## Fonts

- Chinese text is rendered with system fonts loaded at runtime (Microsoft YaHei `msyh.ttc` / `msyhbd.ttc` by default on Windows, with DengXian / SimHei / SimSun / Noto Sans CJK fallbacks). **No font files are bundled or distributed** in this repository, the patch or the binaries.
- The upstream launcher embeds **Inter** (`assets/fonts/Inter-Regular.ttf`, `Inter-SemiBold.ttf`, SIL Open Font License 1.1) from the upstream repository.

## Build tools

Building from source (following upstream's Cargo build instructions in `CREDITS.md` and `launcher/README.md`) uses Git, Rust / Cargo, MSVC Build Tools and the Windows SDK (`rc.exe`, `dxc.exe`); none of them are distributed with this repository.

## 致谢 / Acknowledgements

感谢 LarpMoreBetter 项目及其贡献者，以及上游致谢（`CREDITS.md`）列出的基础项目与贡献者（larp-frontier by CuddlyBlanket、skodar、Beer、Vodka、RenoDX / clshortfuse、SAxense 等）、社区汉化 PR #165 作者 MCTimeRL。Thanks to the LarpMoreBetter project and its contributors, and to the community contributors.
