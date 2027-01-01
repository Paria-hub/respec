#!/usr/bin/env bash
# Read-only diagnostic script for Remaster & Recomp Agent (Linux / macOS / Steam Deck)
# Detects game file type (ROM/ISO/DOL/ELF/XEX/EXE), likely graphics API hints,
# SHA-256 hash (files <= 512 MB by default), and installed build tools.

set -euo pipefail

HASH_LARGE=0
JSON_OUT=0
TARGET=""

for arg in "$@"; do
  case "$arg" in
    --hash-large) HASH_LARGE=1 ;;
    --json) JSON_OUT=1 ;;
    -h|--help)
      echo "Usage: ./scripts/triage.sh <path> [--hash-large] [--json]"
      exit 0
      ;;
    --*)
      echo "Error: unknown flag: $arg" >&2
      exit 1
      ;;
    *) TARGET="$arg" ;;
  esac
done

if [[ -z "$TARGET" || ! -e "$TARGET" ]]; then
  echo "Error: path not found: ${TARGET:-<empty>}" >&2
  exit 1
fi

if [[ "$JSON_OUT" -eq 1 ]]; then
  python3 - "$TARGET" "$HASH_LARGE" <<'PY'
import hashlib, json, os, shutil, sys
from pathlib import Path

PLATFORM_MAP = {
    ".z64": ("Nintendo 64 (Big-Endian)", "Existing port (Zelda64Recomp/Shipwright/Render96) or N64Recomp + RT64"),
    ".n64": ("Nintendo 64 (Little-Endian)", "Convert a copy to .z64 then use N64Recomp + RT64"),
    ".v64": ("Nintendo 64 (Byte-Swapped)", "Convert a copy to .z64 then use N64Recomp + RT64"),
    ".dol": ("GameCube / Wii (PowerPC DOL)", "gcn-recomp / NWiiRecomp / GameCubeRecompiled / decomp-toolkit"),
    ".elf": ("ELF (PS2 / GameCube / Wii / etc.)", "PS2Recomp (if PS2 EE) or NWiiRecomp / dtk (if GC/Wii)"),
    ".rvz": ("GameCube / Wii (RVZ archive)", "Extract .dol/.elf into work/ then use gcn-recomp / NWiiRecomp"),
    ".xex": ("Xbox 360 (PowerPC XEX)", "Existing port (e.g., UnleashedRecomp) or XenonRecomp (very hard)"),
    ".chd": ("Compressed disc image (PS1/PS2/Dreamcast)", "Extract into work/ then use psxrecomp / PS2Recomp or HD emulator"),
    ".cue": ("CUE/BIN disc image (PS1/etc.)", "psxrecomp (beta) or enhanced emulator (DuckStation + PGXP + HD)"),
    ".bin": ("BIN disc image (PS1/etc.)", "psxrecomp (beta) or check matching .cue file"),
    ".iso": ("ISO disc image (PS2/PS1/GC/Wii/PC)", "Inspect contents (SYSTEM.CNF / ELF / DOL) in work/ to choose tool"),
    ".exe": ("PC game (Windows)", "PC remaster (DXVK / dgVoodoo2 / RTX Remix / SpecialK / chaiNNer / ReShade)"),
}

def sha256_file(p: Path, hash_large: bool) -> str:
    size = p.stat().st_size
    if not hash_large and size > 536870912:
        return "SKIPPED (>512 MB, pass --hash-large)"
    h = hashlib.sha256()
    with p.open("rb") as f:
        for chunk in iter(lambda: f.read(65536), b""):
            h.update(chunk)
    return h.hexdigest().upper()

target = Path(sys.argv[1]).resolve()
hash_large = sys.argv[2] == "1"
is_dir = target.is_dir()

files = []
if is_dir:
    for root, dirs, names in os.walk(target):
        depth = len(Path(root).relative_to(target).parts)
        if depth >= 1:
            dirs[:] = []
        for n in names:
            files.append(Path(root) / n)
else:
    files = [target]

has_exe = is_dir and any(f.suffix.lower() == ".exe" for f in files)
cue_bases = {f.stem.lower() for f in files if f.suffix.lower() == ".cue"}

detected = []
for f in files:
    ext = f.suffix.lower()
    if ext == ".bin" and is_dir:
        if f.stem.lower() not in cue_bases and has_exe:
            continue
    if ext in PLATFORM_MAP:
        platform, method = PLATFORM_MAP[ext]
        try:
            sha = sha256_file(f, hash_large)
        except OSError:
            sha = "READ_ERROR"
        detected.append({
            "File": f.name,
            "Path": str(f),
            "SizeMB": round(f.stat().st_size / 1048576, 2),
            "Ext": ext,
            "Platform": platform,
            "Method": method,
            "SHA256": sha,
        })

api_hints = []
if is_dir:
    lower_names = {f.name.lower() for f in files}
    for dll in ("glide.dll","glide2x.dll","glide3x.dll","ddraw.dll","d3d8.dll","d3d9.dll","d3d10.dll","d3d11.dll","d3d12.dll","opengl32.dll","vulkan-1.dll"):
        if dll in lower_names:
            api_hints.append(dll)
    for mod in ("dxvk.conf","reshade.ini","specialk.ini","dgvoodoo.conf","rtx.conf"):
        if mod in lower_names:
            api_hints.append(f"already present: {mod}")

tools = {t: bool(shutil.which(t)) for t in ("git","cmake","ninja","clang","gcc","python3","cargo","dotnet","node")}
print(json.dumps({
    "Target": str(target),
    "IsDirectory": is_dir,
    "DetectedGames": detected,
    "ApiHints": api_hints,
    "Tools": tools,
}, indent=2))
PY
  exit 0
fi

sha256_file() {
  local f="$1"
  local size_bytes
  size_bytes=$(wc -c < "$f" | tr -d ' ')
  if [[ "$HASH_LARGE" -eq 0 && "$size_bytes" -gt 536870912 ]]; then
    echo "SKIPPED (>512 MB, pass --hash-large)"
    return
  fi
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$f" | awk '{print toupper($1)}'
  elif command -v shasum >/dev/null 2>&1; then
    shasum -a 256 "$f" | awk '{print toupper($1)}'
  else
    echo "UNAVAILABLE"
  fi
}

describe_ext() {
  case "$1" in
    z64) echo "Nintendo 64 (Big-Endian)|Existing port (Zelda64Recomp/Shipwright/Render96) or N64Recomp + RT64" ;;
    n64) echo "Nintendo 64 (Little-Endian)|Convert a copy to .z64 then use N64Recomp + RT64" ;;
    v64) echo "Nintendo 64 (Byte-Swapped)|Convert a copy to .z64 then use N64Recomp + RT64" ;;
    dol) echo "GameCube / Wii (PowerPC DOL)|gcn-recomp / NWiiRecomp / GameCubeRecompiled / decomp-toolkit" ;;
    elf) echo "ELF (PS2 / GameCube / Wii / etc.)|PS2Recomp (if PS2 EE) or NWiiRecomp / dtk (if GC/Wii)" ;;
    rvz) echo "GameCube / Wii (RVZ archive)|Extract .dol/.elf into work/ then use gcn-recomp / NWiiRecomp" ;;
    xex) echo "Xbox 360 (PowerPC XEX)|Existing port (UnleashedRecomp/HydroThunderPORT) or ReXGlue / XenonRecomp" ;;
    xbe) echo "Xbox Original (x86 XBE)|xboxrecomp (e.g., etmxb / burnout3 reference)" ;;
    self) echo "PlayStation SELF (PS3/Vita/PS4/PS5)|ps3recomp / PSRecomp-AutoToolkits / Loom (Route B local build)" ;;
    sprx) echo "PlayStation PRX/SPRX module (PS3/Vita/PS4)|ps3recomp / PSRecomp-AutoToolkits (NID/LV2 stubs)" ;;
    sfo) echo "PlayStation PARAM.SFO (PS3/PSP/Vita/PS4)|Inspect TITLE_ID then match ps3recomp / Loom / PSRecomp-AutoToolkits" ;;
    pkg) echo "PlayStation Package (PS3/Vita/PS4/PS5)|Extract your own legal pkg into work/ then use PSRecomp-AutoToolkits / ps3recomp" ;;
    vpk) echo "PS Vita Package (ARMv7 VPK)|PSRecomp-AutoToolkits (psvita-autotoolkit)" ;;
    psarc) echo "PS3/PS4 Archive (PSARC)|Extract into work/ for ps3recomp / Loom / Spindle asset readers" ;;
    chd) echo "Compressed disc image (PS1/PS2/Dreamcast)|Extract into work/ then use psxrecomp / PS2Recomp or HD emulator" ;;
    cue) echo "CUE/BIN disc image (PS1/etc.)|psxrecomp (beta) or enhanced emulator (DuckStation + PGXP + HD)" ;;
    bin) echo "BIN disc image (PS1/PS3 EBOOT.BIN/etc.)|Check if EBOOT.BIN (PS3/PSP: ps3recomp/Loom/PSRecomp-AutoToolkits) or PS1 disc (psxrecomp)" ;;
    iso) echo "ISO disc image (PS2/PS1/GC/Wii/PC)|Inspect contents (SYSTEM.CNF / ELF / DOL) in work/ to choose tool" ;;
    exe) echo "PC game (Windows)|PC remaster (DXVK / dgVoodoo2 / RTX Remix / SpecialK / chaiNNer / ReShade)" ;;
    *) echo "" ;;
  esac
}

echo "=== REMASTER & RECOMP DIAGNOSTIC (READ-ONLY) ==="
echo "Target: $TARGET"
echo ""

FOUND=0
FILES=()
if [[ -d "$TARGET" ]]; then
  while IFS= read -r -d '' f; do
    FILES+=("$f")
  done < <(find "$TARGET" -maxdepth 2 -type f -print0 2>/dev/null)
else
  FILES+=("$TARGET")
fi

HAS_EXE=0
if [[ -d "$TARGET" ]]; then
  for f in "${FILES[@]}"; do
    base="$(basename "$f")"
    ext="$(echo "${base##*.}" | tr '[:upper:]' '[:lower:]')"
    [[ "$ext" == "exe" ]] && HAS_EXE=1
  done
fi

has_matching_cue() {
  local stem_lc="$1"
  for cf in "${FILES[@]}"; do
    local cbase="$(basename "$cf")"
    local cext="$(echo "${cbase##*.}" | tr '[:upper:]' '[:lower:]')"
    if [[ "$cext" == "cue" ]]; then
      local cstem="$(echo "${cbase%.*}" | tr '[:upper:]' '[:lower:]')"
      [[ "$cstem" == "$stem_lc" ]] && return 0
    fi
  done
  return 1
}

echo "Detected files:"
for f in "${FILES[@]}"; do
  base="$(basename "$f")"
  ext="${base##*.}"
  ext="$(echo "$ext" | tr '[:upper:]' '[:lower:]')"
  if [[ "$ext" == "bin" && -d "$TARGET" ]]; then
    stem_lc="$(echo "${base%.*}" | tr '[:upper:]' '[:lower:]')"
    if [[ "$HAS_EXE" -eq 1 ]] && ! has_matching_cue "$stem_lc"; then
      continue
    fi
  fi
  info="$(describe_ext "$ext")"
  if [[ -n "$info" ]]; then
    FOUND=1
    platform="${info%%|*}"
    method="${info#*|}"
    size_mb=$(awk -v b="$(wc -c < "$f" | tr -d ' ')" 'BEGIN {printf "%.2f", b/1048576}')
    hash="$(sha256_file "$f")"
    echo "  - $base ($size_mb MB)"
    echo "    Platform: $platform"
    echo "    Method  : $method"
    echo "    SHA-256 : $hash"
  fi
done

if [[ "$FOUND" -eq 0 ]]; then
  echo "  No known binary/ROM/ISO/EXE detected at root (depth 1)."
fi

if [[ -d "$TARGET" ]]; then
  HINTS=()
  for f in "${FILES[@]}"; do
    name="$(basename "$f" | tr '[:upper:]' '[:lower:]')"
    case "$name" in
      glide.dll|glide2x.dll|glide3x.dll|ddraw.dll|d3d8.dll|d3d9.dll|d3d10.dll|d3d11.dll|d3d12.dll|opengl32.dll|vulkan-1.dll)
        HINTS+=("$name") ;;
      dxvk.conf|reshade.ini|specialk.ini|dgvoodoo.conf|rtx.conf)
        HINTS+=("already present: $name") ;;
    esac
  done
  if [[ "${#HINTS[@]}" -gt 0 ]]; then
    echo ""
    echo "API / Wrapper hints: ${HINTS[*]}"
  fi
fi

echo ""
echo "Available tools:"
for t in git cmake ninja clang gcc python3 cargo dotnet node; do
  if command -v "$t" >/dev/null 2>&1; then
    printf "  %-8s : OK\n" "$t"
  else
    printf "  %-8s : missing\n" "$t"
  fi
done
echo ""
echo "Note: No files were modified."
