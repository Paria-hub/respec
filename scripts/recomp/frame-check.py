#!/usr/bin/env python3
"""
Visual frame verification helper (RECOMP track).
Checks captured boot screenshots (e.g. t=5s, t=10s, t=15s) for:
  - frozen frames (identical SHA-256 across consecutive captures)
  - black screens / solid-color crashes (when Pillow is installed)
Outputs compact JSON so AI agents spend minimal tokens.
"""
from __future__ import annotations

import hashlib
import json
import sys
from pathlib import Path

try:
    from PIL import Image, ImageStat  # type: ignore
    HAS_PIL = True
except ImportError:
    HAS_PIL = False


def sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(65536), b""):
            h.update(chunk)
    return h.hexdigest()


def analyze_image(path: Path) -> dict:
    info: dict = {
        "file": path.name,
        "bytes": path.stat().st_size,
        "sha256": sha256_file(path),
        "flags": [],
    }
    if info["bytes"] == 0:
        info["flags"].append("EMPTY_FILE")
        return info

    if HAS_PIL:
        try:
            with Image.open(path) as img:
                rgb = img.convert("RGB")
                info["size"] = [rgb.width, rgb.height]
                stat = ImageStat.Stat(rgb)
                mean = [round(v, 2) for v in stat.mean]
                stddev = [round(v, 2) for v in stat.stddev]
                info["mean_rgb"] = mean
                info["stddev_rgb"] = stddev
                if max(mean) < 5.0 and max(stddev) < 5.0:
                    info["flags"].append("BLACK_SCREEN")
                elif max(stddev) < 2.0:
                    info["flags"].append("SOLID_COLOR_CRASH")
        except Exception as exc:
            info["flags"].append("UNREADABLE_IMAGE")
            info["error"] = str(exc)
    else:
        info["pixel_check"] = "SKIPPED_NO_PILLOW (hash/frozen check only)"
    return info


def main(argv: list[str]) -> int:
    if len(argv) < 2:
        print("Usage: python frame-check.py <frame1.png> [frame2.png ...]", file=sys.stderr)
        return 1

    frames = []
    prev_hash = None
    all_frozen = len(argv[1:]) > 1
    issues = []

    for raw in argv[1:]:
        p = Path(raw)
        if not p.exists():
            issues.append(f"MISSING:{raw}")
            frames.append({"file": raw, "flags": ["MISSING"]})
            all_frozen = False
            continue
        info = analyze_image(p)
        if prev_hash is not None and info["sha256"] == prev_hash:
            info["flags"].append("IDENTICAL_TO_PREVIOUS")
        else:
            all_frozen = False
        prev_hash = info["sha256"]
        issues.extend(f"{p.name}:{flag}" for flag in info["flags"])
        frames.append(info)

    if len(argv[1:]) > 1 and all_frozen:
        issues.append("ALL_FRAMES_FROZEN")

    status = "PASS" if not issues else "WARN"
    print(json.dumps({
        "status": status,
        "pillow_available": HAS_PIL,
        "frames": frames,
        "issues": issues,
    }, indent=2))
    return 0 if status == "PASS" else 2


if __name__ == "__main__":
    raise SystemExit(main(sys.argv))
