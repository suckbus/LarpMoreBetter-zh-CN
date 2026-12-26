#!/usr/bin/env python3
"""校验汉化词典 zh-CN.json 的结构、占位符一致性与 SHA-256。

用法：
  # 默认直接读取仓库内补丁文件里内嵌的 zh-CN.json（无需克隆上游）
  python tools/check_catalog.py

  # 指定 zh-CN.json 路径或已套用补丁的上游源码目录
  python tools/check_catalog.py D:/src/larp-more-better/launcher
  python tools/check_catalog.py path/to/zh-CN.json --expect-sha <sha256>

仅依赖 Python 3.8+ 标准库。退出码 0 表示通过，1 表示校验失败。
"""
from __future__ import annotations

import argparse
import hashlib
import json
import re
import sys
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent.parent
CATALOG_REL = "launcher/locales/zh-CN.json"
PLACEHOLDER = re.compile(r"\{[^{}\s]+\}")


def extract_catalog_from_patch(patch_path: Path) -> bytes:
    """从 unified diff 补丁中提取新增的 zh-CN.json 文件内容。"""
    text = patch_path.read_bytes().decode("utf-8")
    target_header = f"+++ b/{CATALOG_REL}"
    lines = text.splitlines(keepends=True)
    in_file = False
    body: list[str] = []
    for line in lines:
        if line.startswith("diff --git "):
            if in_file:
                break
            continue
        if not in_file:
            if line.strip() == target_header:
                in_file = True
            continue
        if line.startswith("+") and not line.startswith("+++"):
            body.append(line[1:])
    if not body:
        raise FileNotFoundError(f"补丁中未找到 {CATALOG_REL}: {patch_path}")
    return "".join(body).encode("utf-8")


def load_catalog_bytes(source: Path | None) -> tuple[bytes, str]:
    if source is None:
        for ver in sorted(REPO_ROOT.glob("v*"), reverse=True):
            full = ver / "zh-CN.json"
            if full.is_file():
                return full.read_bytes(), str(full.relative_to(REPO_ROOT))
        for ver in sorted(REPO_ROOT.glob("v*"), reverse=True):
            for patch in sorted(ver.glob("*.patch"), reverse=True):
                return extract_catalog_from_patch(patch), str(patch.relative_to(REPO_ROOT))
        raise FileNotFoundError("仓库内未找到补丁文件")
    if source.is_dir():
        p = source / CATALOG_REL
        return p.read_bytes(), str(p)
    return source.read_bytes(), str(source)


def check(source: Path | None, expect_sha: str | None) -> int:
    raw, origin = load_catalog_bytes(source)
    errors: list[str] = []
    # Windows core.autocrlf=true 会把检出的文件写成 CRLF；统一按 LF 计算哈希
    sha = hashlib.sha256(raw.replace(b"\r\n", b"\n")).hexdigest()

    try:
        data = json.loads(raw.decode("utf-8"))
    except Exception as exc:  # noqa: BLE001
        print(f"JSON 解析失败：{exc}", file=sys.stderr)
        return 1

    if not isinstance(data, dict):
        errors.append("顶层不是 JSON 对象")
        messages = {}
    else:
        if data.get("tag") != "zh-CN":
            errors.append(f"tag 应为 'zh-CN'，实际为 {data.get('tag')!r}")
        aliases = data.get("aliases")
        if not isinstance(aliases, list) or not all(isinstance(a, str) for a in aliases):
            errors.append("aliases 应为字符串数组")
        messages = data.get("messages")
        if not isinstance(messages, dict) or not messages:
            errors.append("messages 应为非空对象")
            messages = {}

    for en, zh in messages.items():
        if not isinstance(en, str) or not isinstance(zh, str) or not zh.strip():
            errors.append(f"空或非字符串词条：{en!r} -> {zh!r}")
            continue
        a = set(PLACEHOLDER.findall(en))
        b = set(PLACEHOLDER.findall(zh))
        if a != b:
            errors.append(f"占位符不一致：{en!r} 需要 {sorted(a)}，译文却只有 {sorted(b)}")

    if expect_sha and sha.lower() != expect_sha.lower():
        errors.append(f"SHA-256 不匹配：期望 {expect_sha}，实际 {sha}")

    print(f"来源：{origin}")
    print(f"词条数：{len(messages)}")
    print(f"SHA-256（LF 规范化）：{sha}")
    if errors:
        for err in errors[:30]:
            print(f"[FAIL] {err}", file=sys.stderr)
        print(f"共 {len(errors)} 项错误", file=sys.stderr)
        return 1
    print("校验通过")
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description="校验 LarpMoreBetter 汉化词典")
    parser.add_argument("source", nargs="?", type=Path, help="zh-CN.json 路径、源码目录或留空读取补丁")
    parser.add_argument("--expect-sha", help="期望的 zh-CN.json 文件 SHA-256")
    args = parser.parse_args()
    return check(args.source, args.expect_sha)


if __name__ == "__main__":
    sys.exit(main())
