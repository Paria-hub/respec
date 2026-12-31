#!/usr/bin/env bash
# Read-only diagnostic script for Remaster & Recomp Agent (Linux / macOS / Steam Deck)
# Detects game file type (ROM/ISO/DOL/ELF/XEX/EXE), likely graphics API hints,
# SHA-256 hash (files <= 512 MB by default), and installed build tools.

set -euo pipefail

HASH_LARGE=0
TARGET=""

for arg in "$@"; do
  case "$arg" in
    --hash-large) HASH_LARGE=1 ;;
    -h|--help)
      echo "Usage: ./scripts/triage.sh <path> [--hash-large]"
      exit 0
      ;;
    *) TARGET="$arg" ;;
  esac
done

if [[ -z "$TARGET" || ! -e "$TARGET" ]]; then
  echo "Error: path not found: ${TARGET:-<empty>}" >&2
  exit 1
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
    xex) echo "Xbox 360 (PowerPC XEX)|Existing port (e.g., UnleashedRecomp) or XenonRecomp (very hard)" ;;
    chd) echo "Compressed disc image (PS1/PS2/Dreamcast)|Extract into work/ then use psxrecomp / PS2Recomp or HD emulator" ;;
    cue) echo "CUE/BIN disc image (PS1/etc.)|psxrecomp (beta) or enhanced emulator (DuckStation + PGXP + HD)" ;;
    bin) echo "BIN disc image (PS1/etc.)|psxrecomp (beta) or check matching .cue file" ;;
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

echo "Detected files:"
for f in "${FILES[@]}"; do
  base="$(basename "$f")"
  ext="${base##*.}"
  ext="$(echo "$ext" | tr '[:upper:]' '[:lower:]')"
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
