#!/usr/bin/env python3
"""
Fast-apply planner for legal static recompilation & Route B local builds.
Zero external dependencies; never modifies or downloads game files.

Outputs a compact JSON plan (work/RECOMP_PLAN.json) and optional one-click
setup scripts (work/setup_recomp.ps1 / work/setup_recomp.sh) that clone the
recommended open-source toolkit and remind the user of missing prerequisites.

Usage:
    python scripts/recomp/apply-recomp.py <game-path> [--out-dir work] [--godot] [--online] [--write-launcher] [--hash-large]
"""
from __future__ import annotations

import argparse
import hashlib
import json
import os
import shlex
import shutil
import sys
from pathlib import Path

MAX_HASH_BYTES = 512 * 1024 * 1024

PROFILES: dict[str, dict] = {
    "n64": {
        "platform": "Nintendo 64 (MIPS R4300i)",
        "toolkit": "N64Recomp + RT64",
        "repo": "https://github.com/N64Recomp/N64Recomp",
        "extra_repos": ["https://github.com/rt64/rt64"],
        "recipe": None,
        "route": "static-recomp",
        "fallback": "RMG / Ares / Mupen64Plus-Next",
        "tools": ["git", "cmake", "ninja", "clang"],
        "tips": [
            "Ensure ROM copy is big-endian (.z64) before analysis.",
            "Check community ports first (Zelda64Recomp, Shipwright, Render96).",
        ],
    },
    "ps1": {
        "platform": "PlayStation 1 (MIPS R3000A)",
        "toolkit": "psxrecomp",
        "repo": "https://github.com/RetroPortingToolKit/psxrecomp",
        "extra_repos": ["https://github.com/Vorlain/PSRecomp-AutoToolkits"],
        "recipe": None,
        "route": "static-recomp",
        "fallback": "DuckStation (PGXP + HD)",
        "tools": ["git", "cmake", "ninja", "clang", "python"],
        "tips": ["Extract PS-EXE and overlays into work/ without modifying the disc image."],
    },
    "ps2": {
        "platform": "PlayStation 2 (MIPS R5900 EE)",
        "toolkit": "PS2Recomp",
        "repo": "https://github.com/ran-j/PS2Recomp",
        "extra_repos": ["https://github.com/Vorlain/PSRecomp-AutoToolkits"],
        "recipe": "references/recomp/recipes/ps2-sony-sdk.md",
        "route": "static-recomp",
        "fallback": "PCSX2 (HD + widescreen/60fps patches)",
        "tools": ["git", "cmake", "ninja", "clang", "python"],
        "tips": ["Run ps2xAnalyzer on the extracted ELF to generate the stub TOML."],
    },
    "ps3": {
        "platform": "PlayStation 3 (Cell BE: PPU/SPU/RSX)",
        "toolkit": "ps3recomp",
        "repo": "https://github.com/sp00nznet/ps3recomp",
        "extra_repos": ["https://github.com/Vorlain/PSRecomp-AutoToolkits"],
        "recipe": "references/recomp/recipes/ps3-cell-sdk.md",
        "route": "static-recomp",
        "fallback": "RPCS3 (Vulkan + LLVM)",
        "tools": ["git", "cmake", "ninja", "clang", "python"],
        "tips": [
            "Use your own already-decrypted EBOOT.BIN / PARAM.SFO inside work/.",
            "Warm up a pre-menu Vulkan shader/pipeline manifest to avoid first-use hitches.",
            "Check https://github.com/undecuple for original Route B ports (Killzone 2/3, Ratchet & Clank, Toro!, Elevator Action Deluxe).",
        ],
    },
    "ps3-godot": {
        "platform": "PlayStation 3 -> Native Godot 4.7+ (Route B)",
        "toolkit": "Loom + Spindle",
        "repo": "https://github.com/undecuple/loom",
        "extra_repos": ["https://github.com/undecuple/spindle"],
        "recipe": "references/recomp/recipes/ps3-cell-sdk.md",
        "route": "route-b-godot",
        "fallback": "RPCS3 (Vulkan + LLVM)",
        "tools": ["git", "clang", "python", "godot", "blender"],
        "tips": [
            "Hash-verify your own decrypted disc dump before running conversion steps.",
            "Spindle exports validated glTF 2.0 scenes headless for Godot 4.7+.",
            "Keep all derived assets private inside work/ (never commit game files).",
        ],
    },
    "vita": {
        "platform": "PS Vita (ARMv7-A / NEON / SceGxm)",
        "toolkit": "PSRecomp-AutoToolkits (psvita-autotoolkit)",
        "repo": "https://github.com/Vorlain/PSRecomp-AutoToolkits",
        "extra_repos": [],
        "recipe": None,
        "route": "static-recomp",
        "fallback": "Vita3K",
        "tools": ["git", "cmake", "ninja", "clang", "python"],
        "tips": ["Feed your own legal VPK/FSELF dump into psvita-autotoolkit."],
    },
    "gc-wii": {
        "platform": "GameCube / Wii (PowerPC Gekko/Broadway)",
        "toolkit": "gcn-recomp / NWiiRecomp",
        "repo": "https://github.com/ethannicholas/gcn-recomp",
        "extra_repos": [
            "https://github.com/BlackLineInteractive/NWiiRecomp",
            "https://github.com/encounter/decomp-toolkit",
        ],
        "recipe": "references/recomp/recipes/gc-wii-nintendo-sdk.md",
        "route": "static-recomp",
        "fallback": "Dolphin (HD + widescreen)",
        "tools": ["git", "cmake", "ninja", "clang", "python"],
        "tips": ["Extract .dol/.elf from legal RVZ/ISO into work/ first."],
    },
    "xbox": {
        "platform": "Xbox Original (x86 XBE)",
        "toolkit": "xboxrecomp (reference: enter-the-matrix-recomp)",
        "repo": "https://github.com/jeremybris/enter-the-matrix-recomp",
        "extra_repos": [],
        "recipe": None,
        "route": "static-recomp",
        "fallback": "xemu",
        "tools": ["git", "cmake", "ninja", "clang"],
        "tips": ["Use your own extracted legal XBE inside work/."],
    },
    "x360": {
        "platform": "Xbox 360 (PowerPC Xenon)",
        "toolkit": "ReXGlue / XenonRecomp",
        "repo": "https://github.com/rexglue/rexglue-sdk",
        "extra_repos": ["https://github.com/hedge-dev/XenonRecomp"],
        "recipe": "references/recomp/recipes/x360-xenon-sdk.md",
        "route": "static-recomp",
        "fallback": "Xenia Canary",
        "tools": ["git", "cmake", "ninja", "clang"],
        "tips": [
            "Check established ports first (UnleashedRecomp, HydroThunderPORT).",
            "For Vulkan releases, generate a pre-menu shader/pipeline manifest and consider PGO.",
        ],
    },
}

EXT_TO_KEY = {
    ".z64": "n64",
    ".n64": "n64",
    ".v64": "n64",
    ".vpk": "vita",
    ".dol": "gc-wii",
    ".rvz": "gc-wii",
    ".xbe": "xbox",
    ".xex": "x360",
}

AMBIGUOUS_EXTS = {".sfo", ".cue", ".elf", ".pkg", ".self", ".psarc", ".sprx"}


def sha256_file(path: Path, hash_large: bool) -> str:
    size = path.stat().st_size
    if not hash_large and size > MAX_HASH_BYTES:
        return "SKIPPED (>512 MB, pass --hash-large)"
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(1024 * 1024), b""):
            h.update(chunk)
    return h.hexdigest().upper()


def quote_ps_single(value: str) -> str:
    # PowerShell treats ASCII ' and Unicode smart single quotes as delimiters.
    for ch in ("'", "\u2018", "\u2019", "\u201a", "\u201b"):
        value = value.replace(ch, ch * 2)
    return value


def detect_from_system_cnf(path: Path) -> str | None:
    try:
        text = path.read_text(encoding="utf-8", errors="ignore").upper()
    except OSError:
        return None
    if "BOOT2" in text:
        return "ps2"
    if "BOOT" in text:
        return "ps1"
    return None


def detect_profile_key(target: Path, prefer_godot: bool) -> tuple[str | None, list[Path]]:
    files = [target] if target.is_file() else sorted(
        p for p in target.rglob("*") if p.is_file() and len(p.relative_to(target).parts) <= 4
    )
    matched: list[Path] = []
    chosen: str | None = None

    for p in files:
        name = p.name.lower()
        ext = p.suffix.lower()
        parts_lower = {part.lower() for part in p.parts}
        if name == "system.cnf":
            matched.append(p)
            sys_key = detect_from_system_cnf(p)
            if sys_key:
                chosen = sys_key
        elif "ps3_game" in parts_lower and (name in ("eboot.bin", "param.sfo") or ext in (".self", ".sprx", ".psarc")):
            matched.append(p)
            chosen = "ps3-godot" if prefer_godot else "ps3"
        elif name in ("eboot.bin", "param.sfo") or ext in AMBIGUOUS_EXTS:
            # Ambiguous across consoles without PS3_GAME/ or --platform
            matched.append(p)
        elif ext in EXT_TO_KEY:
            matched.append(p)
            chosen = chosen or EXT_TO_KEY[ext]

    if not chosen and any(p.suffix.lower() == ".iso" for p in files):
        matched.extend(p for p in files if p.suffix.lower() == ".iso")

    return chosen, matched[:10]


def check_tools(names: list[str]) -> dict[str, bool]:
    res: dict[str, bool] = {}
    for t in names:
        if t == "python":
            res[t] = bool(shutil.which("python") or shutil.which("python3"))
        else:
            res[t] = bool(shutil.which(t))
    return res


def write_launchers(out_dir: Path, plan: dict) -> list[str]:
    repo = plan["repo"]
    repo_name = repo.rstrip("/").split("/")[-1]
    extra_repos = plan.get("extra_repos", [])
    created = []
    ps_work = quote_ps_single(out_dir.as_posix())
    sh_work = shlex.quote(out_dir.as_posix())

    ps_lines = [
        "# Generated by Respec apply-recomp.py (BYO: never downloads game files)",
        "$ErrorActionPreference = 'Stop'",
        f"$work = '{ps_work}'",
        "New-Item -ItemType Directory -Force -Path $work | Out-Null",
        f"if (-not (Test-Path \"$work/{repo_name}\")) {{ git clone --depth 1 {repo} \"$work/{repo_name}\" }}",
    ]
    sh_lines = [
        "#!/usr/bin/env bash",
        "# Generated by Respec apply-recomp.py (BYO: never downloads game files)",
        "set -euo pipefail",
        f"WORK={sh_work}",
        "mkdir -p \"$WORK\"",
        f"[[ -d \"$WORK/{repo_name}\" ]] || git clone --depth 1 {repo} \"$WORK/{repo_name}\"",
    ]
    for er in extra_repos:
        er_name = er.rstrip("/").split("/")[-1]
        ps_lines.append(f"if (-not (Test-Path \"$work/{er_name}\")) {{ git clone --depth 1 {er} \"$work/{er_name}\" }}")
        sh_lines.append(f"[[ -d \"$WORK/{er_name}\" ]] || git clone --depth 1 {er} \"$WORK/{er_name}\"")

    ps_lines.append("Write-Host 'Toolkit cloned into work/. Follow work/RECOMP_PLAN.json next.' -ForegroundColor Green")
    sh_lines.append("echo 'Toolkit cloned into work/. Follow work/RECOMP_PLAN.json next.'")

    ps_path = out_dir / "setup_recomp.ps1"
    sh_path = out_dir / "setup_recomp.sh"
    ps_path.write_text("\n".join(ps_lines) + "\n", encoding="utf-8-sig")
    sh_path.write_text("\n".join(sh_lines) + "\n", encoding="utf-8")
    try:
        os.chmod(sh_path, 0o755)
    except OSError:
        pass
    created.extend([str(ps_path), str(sh_path)])
    return created


def main() -> int:
    parser = argparse.ArgumentParser(description="Generate a compact recomp plan (BYO, read-only on game files).")
    parser.add_argument("game_path", help="Path to legal game binary or extracted folder")
    parser.add_argument("--out-dir", default="work", help="Output directory for RECOMP_PLAN.json (default: work)")
    parser.add_argument("--platform", choices=sorted(PROFILES.keys()), help="Explicitly override console profile (e.g., ps1, ps2, ps3)")
    parser.add_argument("--godot", action="store_true", help="Prefer Route B native Godot port (Loom + Spindle) for PS3")
    parser.add_argument("--online", action="store_true", help="Include open-net self-hosted multiplayer setup note")
    parser.add_argument("--write-launcher", action="store_true", help="Also emit setup_recomp.ps1 and setup_recomp.sh")
    parser.add_argument("--hash-large", action="store_true", help="Compute SHA-256 even for files > 512 MB")
    args = parser.parse_args()

    target = Path(args.game_path).resolve()
    if not target.exists():
        print(json.dumps({"error": f"Path not found: {target}"}))
        return 1

    key, matched = detect_profile_key(target, args.godot)
    if args.platform:
        key = args.platform
    elif key == "ps3" and args.godot:
        key = "ps3-godot"
    out_dir = Path(args.out_dir).resolve()
    out_dir.mkdir(parents=True, exist_ok=True)

    if not key:
        plan = {
            "status": "NEEDS_INSPECTION",
            "target": str(target),
            "matched_files": [str(p) for p in matched],
            "next_step": "Inspect ISO/archive contents (SYSTEM.CNF, ELF, DOL, EBOOT.BIN, XEX, XBE) into work/ and re-run.",
        }
        (out_dir / "RECOMP_PLAN.json").write_text(json.dumps(plan, indent=2) + "\n", encoding="utf-8")
        print(json.dumps(plan, indent=2))
        return 0

    profile = PROFILES[key]
    tools = check_tools(profile["tools"])
    missing = [t for t, ok in tools.items() if not ok]

    hashes = {}
    for p in matched[:3]:
        if p.is_file():
            hashes[p.name] = sha256_file(p, args.hash_large)

    extra_repos = list(profile["extra_repos"])
    tips = list(profile["tips"])
    if args.online:
        extra_repos.append("https://github.com/undecuple/open-net")
        tips.append("Online play: wire open-net (self-hosted rooms, matchmaking, leaderboards, NAT relay).")

    plan = {
        "status": "READY" if not missing else "MISSING_TOOLS",
        "target": str(target),
        "profile": key,
        "platform": profile["platform"],
        "route": profile["route"],
        "toolkit": profile["toolkit"],
        "repo": profile["repo"],
        "extra_repos": extra_repos,
        "recipe": profile["recipe"],
        "fallback_emulator": profile["fallback"],
        "matched_files": [p.name for p in matched],
        "sha256": hashes,
        "tools": tools,
        "missing_tools": missing,
        "tips": tips,
    }

    if args.write_launcher:
        plan["launchers"] = write_launchers(out_dir, plan)

    plan_path = out_dir / "RECOMP_PLAN.json"
    plan_path.write_text(json.dumps(plan, indent=2) + "\n", encoding="utf-8")
    print(json.dumps(plan, indent=2))
    return 0


if __name__ == "__main__":
    sys.exit(main())
