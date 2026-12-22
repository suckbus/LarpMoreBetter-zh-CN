# Third-party notices

This project is a community Simplified Chinese localization (derivative work) of the LarpMoreBetter desktop launcher, distributed under GPL-3.0 (see `LICENSE`).

## LarpMoreBetter

- Source: [larp-more-better/larp-more-better](https://github.com/larp-more-better/larp-more-better) (GPL-3.0)
- The patch under `v0.8.1/` applies to upstream tag `v0.8.1`; upstream copyright belongs to the LarpMoreBetter project and its contributors.
- Upstream lineage includes [larp-frontier](https://git.gtahub.st/cuddlyblanket/larp-frontier) by CuddlyBlanket (GPL-3.0-or-later) and credits listed in upstream `CREDITS.md` (skodar, Beer, Vodka, RenoDX / clshortfuse, dualsense-ps5-compatibility, SAxense and community contributors).

## Community localization

- The i18n framework (embedded catalog, CJK system-font fallback, CJK line wrapping) and the initial 591 catalog entries are based on upstream pull request #165 by **MCTimeRL** ("launcher: add Simplified Chinese UI localization"), adapted to v0.8.1 in this repository.

## Fonts

- Chinese text is rendered with system fonts loaded at runtime (Microsoft YaHei `msyh.ttc` / `msyhbd.ttc` by default on Windows, with DengXian / SimHei / SimSun / Noto Sans CJK fallbacks). **No font files are bundled or distributed** in this repository, the patch or the binaries.
- The upstream launcher embeds **Inter** (`assets/fonts/Inter-Regular.ttf`, `Inter-SemiBold.ttf`, SIL Open Font License 1.1) from the upstream repository.

## Build tools

Building from source (following upstream's Cargo build instructions in `README.md`) uses Git, Rust / Cargo, MSVC Build Tools and the Windows SDK (`rc.exe`); none of them are distributed with this repository.