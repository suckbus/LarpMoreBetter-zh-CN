#!/usr/bin/env python3
"""LarpMoreBetter v0.9.1 简体中文补丁工具（用于已完成 Native Setup 的安装目录）。

适用情况：
- 尚未运行 Native Setup：直接用完整汉化包解压后跑原生设置，或在运行前手动替换
  larp-launcher.exe、tools/larp_runtime.dll、tools/larp_runtime_znver5.dll。
- 已完成 Native Setup：本脚本会把汉化运行时与启动器放入正确位置，并同步更新
  larp-manifest.json / larp-manifest.sha256 / moonshot-setup.json / release-manifest.json
  中的相关哈希，使其满足启动器 check_ready / verify_native 的全部校验。

依赖：仅 Python 3.10+ 标准库（Windows）。
"""
from __future__ import annotations

import argparse
import hashlib
import json
import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

MANIFEST = "larp-manifest.json"
MANIFEST_SHA = "larp-manifest.sha256"
JOURNAL = "moonshot-setup.json"
RELEASE = "release-manifest.json"
LAUNCHER = "larp-launcher.exe"
RUNTIME = "larp_runtime.dll"
ZN5_RUNTIME = "larp_runtime_znver5.dll"
HAL = "larp_hal.dll"
NATIVE_EXE = "larp.exe"
TOOLS = "tools"
BACKUP_DIR = "zh_backup"


def sha256_bytes(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(1024 * 1024), b""):
            h.update(chunk)
    return h.hexdigest()


def atomic_write(path: Path, data: bytes) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    fd, tmp = tempfile.mkstemp(prefix=f".{path.name}.", dir=str(path.parent))
    try:
        with os.fdopen(fd, "wb") as f:
            f.write(data)
        os.replace(tmp, path)
    finally:
        if os.path.exists(tmp):
            os.remove(tmp)


def json_bytes(obj) -> bytes:
    return json.dumps(obj, ensure_ascii=False, indent=2).encode("utf-8")


def running_processes() -> list[str]:
    if os.name != "nt":
        return []
    found = []
    for name in ("larp.exe", "larp-launcher.exe"):
        try:
            out = subprocess.run(
                ["tasklist", "/FI", f"IMAGENAME eq {name}", "/FO", "CSV", "/NH"],
                capture_output=True,
                text=True,
                timeout=15,
            ).stdout
            for line in out.splitlines():
                if line.startswith(f'"{name}"'):
                    found.append(line.split('","')[1])
                    break
        except Exception:
            pass
    return found


def load_manifest(root: Path):
    m_path = root / MANIFEST
    s_path = root / MANIFEST_SHA
    if not m_path.is_file() or not s_path.is_file():
        sys.exit(
            f"错误：{root} 下未找到 {MANIFEST} / {MANIFEST_SHA}。\n"
            "说明该目录尚未完成 Native Setup（原生模式设置）。\n"
            "首次安装请使用完整汉化包，或在运行 Native Setup 前把汉化的 larp-launcher.exe、\n"
            f"{TOOLS}\\{RUNTIME}、{TOOLS}\\{ZN5_RUNTIME} 覆盖到安装包对应位置后再运行设置。"
        )
    raw = m_path.read_bytes()
    recorded = s_path.read_text(encoding="utf-8", errors="replace").split()
    if not recorded or recorded[0].lower() != sha256_bytes(raw):
        sys.exit(f"错误：{MANIFEST} 与 {MANIFEST_SHA} 不一致，文件曾被外部改动。请先恢复官方清单或重新运行设置。")
    manifest = json.loads(raw.decode("utf-8"))
    if manifest.get("schema_version") != 1 or not manifest.get("flags", {}).get("direct_boot"):
        sys.exit(f"错误：{MANIFEST} 不是受支持的 direct_boot 原生安装清单。")
    outputs = manifest.get("output_sha256")
    if not isinstance(outputs, dict) or RUNTIME not in outputs:
        sys.exit(f"错误：{MANIFEST} 的 output_sha256 缺少 {RUNTIME}。")
    return manifest


def is_pe_image(path: Path) -> bool:
    if not path.is_file() or path.stat().st_size < 1_000_000:
        return False
    with open(path, "rb") as f:
        return f.read(2) == b"MZ"


class BackupManager:
    def __init__(self, root: Path):
        self.root = root
        self.dir = root / BACKUP_DIR
        self.files_dir = self.dir / "files"
        self.index_path = self.dir / "backup-index.json"
        if self.index_path.is_file():
            self.index = json.loads(self.index_path.read_text(encoding="utf-8"))
        else:
            self.index = {}

    def backup(self, rel: str) -> None:
        rel_norm = rel.replace("\\", "/")
        if rel_norm in self.index:
            return  # 已有原始备份，重复运行不覆盖
        src = self.root / rel_norm
        if not src.is_file():
            return
        data = src.read_bytes()
        atomic_write(self.files_dir / rel_norm, data)
        self.index[rel_norm] = sha256_bytes(data)
        atomic_write(self.index_path, json_bytes(self.index))

    def restore_all(self) -> list[str]:
        if not self.index_path.is_file():
            sys.exit(f"未找到备份目录 {self.dir}，无法还原。")
        restored = []
        for rel_norm, expected_sha in sorted(self.index.items()):
            bpath = self.files_dir / rel_norm
            if not bpath.is_file() or sha256_file(bpath) != expected_sha:
                sys.exit(f"错误：备份文件损坏或缺失：{bpath}")
            target = self.root / rel_norm
            if target.is_file() and sha256_file(target) == expected_sha:
                continue
            atomic_write(target, bpath.read_bytes())
            restored.append(rel_norm)
        return restored


def verify_ready_like_launcher(root: Path) -> list[str]:
    """按上游 ready.rs check_ready_with_runtime_variant 的等价规则做自检。"""
    checks = []
    manifest = load_manifest(root)
    outputs = manifest["output_sha256"]
    j_path = root / JOURNAL
    journal = json.loads(j_path.read_text(encoding="utf-8")) if j_path.is_file() else None

    for name in (NATIVE_EXE, HAL, RUNTIME):
        p = root / name
        if not p.is_file():
            raise RuntimeError(f"根目录缺少 {name}")
        actual = sha256_file(p)
        if outputs.get(name) != actual:
            raise RuntimeError(f"根目录 {name} 哈希与清单不一致")
    checks.append("根目录 larp.exe / larp_hal.dll / larp_runtime.dll 与清单哈希一致")

    hal_staged = root / TOOLS / HAL
    if hal_staged.is_file() and sha256_file(hal_staged) != outputs.get(HAL):
        raise RuntimeError(f"{TOOLS}\\{HAL} 与清单不一致")

    variant = (journal or {}).get("conversion", {}).get("runtime_variant", "generic")
    if variant not in ("znver5", "generic"):
        variant = "generic"
    staged_runtime = root / TOOLS / (ZN5_RUNTIME if variant == "znver5" else RUNTIME)
    if staged_runtime.is_file() and sha256_file(staged_runtime) != outputs.get(RUNTIME):
        raise RuntimeError(f"暂存运行时 {staged_runtime} 哈希与清单不一致")
    checks.append(f"当前变体 ({variant}) 的暂存运行时与清单哈希一致")

    conv = (journal or {}).get("conversion")
    if conv is not None:
        if (journal or {}).get("pending") is not None:
            raise RuntimeError("安装日志中存在未完成的 pending 操作，请先完成或恢复设置")
        if conv.get("runtime_sha256") != sha256_file(root / RUNTIME):
            raise RuntimeError("安装日志 conversion.runtime_sha256 与当前运行时不一致")
        checks.append("moonshot-setup.json conversion.runtime_sha256 已同步")

    shaders = (journal or {}).get("shaders")
    if isinstance(shaders, dict) and shaders.get("state") == "local-pack":
        key = shaders.get("key", {})
        if key.get("runtime_sha256") != sha256_file(root / RUNTIME):
            raise RuntimeError("shaders.key.runtime_sha256 与当前运行时不一致")
        rel_manifest = root / RELEASE
        if key.get("cache_epoch") is not None and rel_manifest.is_file():
            epoch = json.loads(rel_manifest.read_text(encoding="utf-8")).get("shader_cache_epoch")
            if key["cache_epoch"] != epoch:
                raise RuntimeError(f"着色器缓存 epoch 不一致 ({key['cache_epoch']} != {epoch})")
        pack_dir = root / "cache" / "baked" / "shaders"
        data_f = pack_dir / "shaders.data"
        idx_f = pack_dir / "shaders.index"
        pack_meta = shaders.get("pack", {})
        if not idx_f.is_file() or not data_f.is_file() or data_f.stat().st_size < int(pack_meta.get("data_bytes", 0)):
            raise RuntimeError("本地预烘焙着色器包文件缺失或不完整")
        for path_str, exp_sha in (key.get("input_sha256") or {}).items():
            p = Path(path_str)
            if not p.is_file() or sha256_file(p) != exp_sha:
                raise RuntimeError(f"着色器输入文件已变化：{path_str}")
        checks.append("本地预烘焙着色器包关联校验通过")

    return checks


def apply_patch(root: Path, payload: Path) -> None:
    manifest = load_manifest(root)
    variant = "generic"
    j_path = root / JOURNAL
    if j_path.is_file():
        try:
            j = json.loads(j_path.read_text(encoding="utf-8"))
            if isinstance(j.get("conversion"), dict):
                variant = j["conversion"].get("runtime_variant") or "generic"
        except Exception as e:
            sys.exit(f"错误：无法解析 {JOURNAL}：{e}")

    payload_generic = payload / RUNTIME
    payload_zn5 = payload / ZN5_RUNTIME
    if not is_pe_image(payload_generic):
        sys.exit(f"错误：未在 {payload} 找到有效的汉化 {RUNTIME}（需为编译产出的 PE 文件）。")
    if not is_pe_image(payload_zn5):
        sys.exit(f"错误：未在 {payload} 找到有效的汉化 {ZN5_RUNTIME}（需为编译产出的 PE 文件）。")

    chosen_runtime = payload_zn5 if variant == "znver5" else payload_generic
    pids = running_processes()
    if pids:
        sys.exit(f"检测到 larp 相关进程正在运行（PID: {', '.join(pids)}），请先关闭游戏和启动器再执行。")

    bm = BackupManager(root)
    rel_targets = [
        f"{RUNTIME}",
        f"{TOOLS}/{RUNTIME}",
        f"{TOOLS}/{ZN5_RUNTIME}",
        MANIFEST,
        MANIFEST_SHA,
    ]
    if (payload / LAUNCHER).is_file():
        rel_targets.append(LAUNCHER)
    if j_path.is_file():
        rel_targets.append(JOURNAL)
    if (root / RELEASE).is_file():
        rel_targets.append(RELEASE)

    for rel in rel_targets:
        bm.backup(rel)

    # 1. 放置运行时与启动器
    atomic_write(root / RUNTIME, chosen_runtime.read_bytes())
    shutil.copyfile(payload_generic, root / TOOLS / RUNTIME)
    shutil.copyfile(payload_zn5, root / TOOLS / ZN5_RUNTIME)
    if (payload / LAUNCHER).is_file():
        if not is_pe_image(payload / LAUNCHER):
            sys.exit(f"错误：{payload / LAUNCHER} 不是有效的可执行文件。")
        atomic_write(root / LAUNCHER, (payload / LAUNCHER).read_bytes())

    # 2. 更新 larp-manifest.json 及旁路 sha256
    new_root_sha = sha256_file(root / RUNTIME)
    manifest["output_sha256"][RUNTIME] = new_root_sha
    m_raw = json_bytes(manifest)
    atomic_write(root / MANIFEST, m_raw)
    atomic_write(root / MANIFEST_SHA, (sha256_bytes(m_raw) + "\n").encode("ascii"))

    # 3. 更新 moonshot-setup.json（conversion 与 local-pack shaders.key）
    if j_path.is_file():
        j = json.loads(j_path.read_text(encoding="utf-8"))
        if isinstance(j.get("conversion"), dict) and "runtime_sha256" in j["conversion"]:
            j["conversion"]["runtime_sha256"] = new_root_sha
        sh = j.get("shaders")
        if isinstance(sh, dict) and isinstance(sh.get("key"), dict) and "runtime_sha256" in sh["key"]:
            sh["key"]["runtime_sha256"] = new_root_sha
        atomic_write(j_path, json_bytes(j))

    # 4. 同步 release-manifest.json 的文件哈希表（不改版本号与 shader_cache_epoch）
    r_path = root / RELEASE
    if r_path.is_file():
        try:
            r = json.loads(r_path.read_text(encoding="utf-8"))
            files = r.get("files")
            if isinstance(files, dict):
                for rel in (LAUNCHER, f"{TOOLS}/{RUNTIME}", f"{TOOLS}/{ZN5_RUNTIME}", RUNTIME):
                    target = root / rel
                    if rel in files and target.is_file():
                        if isinstance(files[rel], dict):
                            files[rel]["sha256"] = sha256_file(target)
                            files[rel]["size"] = target.stat().st_size
                        else:
                            files[rel] = sha256_file(target)
                atomic_write(r_path, json_bytes(r))
        except Exception as e:
            print(f"提示：release-manifest.json 文件表未更新（不影响启动校验）：{e}")

    checks = verify_ready_like_launcher(root)
    print("汉化补丁应用完成，自检通过：")
    for c in checks:
        print(f"  - {c}")
    print(f"原始文件已备份至：{root / BACKUP_DIR}")
    print("如需恢复官方英文版，运行：python apply_zh_patch.py --install-dir <同上目录> --restore")


def restore_patch(root: Path) -> None:
    pids = running_processes()
    if pids:
        sys.exit(f"检测到 larp 相关进程正在运行（PID: {', '.join(pids)}），请先关闭再还原。")
    restored = BackupManager(root).restore_all()
    checks = verify_ready_like_launcher(root)
    print(f"已还原 {len(restored)} 个文件，自检通过：")
    for c in checks:
        print(f"  - {c}")


def main() -> None:
    ap = argparse.ArgumentParser(description="LarpMoreBetter v0.9.1 简体中文补丁工具（已完成 Native Setup 的安装目录）")
    ap.add_argument("--install-dir", default=None, help="已完成 Native Setup 的安装根目录（缺省自动使用脚本所在目录）")
    ap.add_argument("--payload-dir", default=None, help="存放汉化 larp_runtime*.dll 与 larp-launcher.exe 的目录（默认与脚本同目录）")
    ap.add_argument("--restore", action="store_true", help="从本目录 zh_backup 备份还原官方文件")
    args = ap.parse_args()

    base_dir = Path(__file__).resolve().parent
    root = Path(args.install_dir).expanduser().resolve() if args.install_dir else base_dir
    if not root.is_dir():
        sys.exit(f"错误：目录不存在：{root}")
    if args.payload_dir:
        payload = Path(args.payload_dir).expanduser().resolve()
    elif (base_dir / "zh_payload" / RUNTIME).is_file():
        payload = base_dir / "zh_payload"
    else:
        payload = base_dir

    if args.restore:
        restore_patch(root)
    else:
        apply_patch(root, payload)


if __name__ == "__main__":
    main()
