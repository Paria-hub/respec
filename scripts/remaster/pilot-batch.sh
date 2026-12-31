#!/usr/bin/env bash
# Selects a small, varied pilot batch of textures for AI upscaling verification (Linux / macOS)
set -euo pipefail

SRC="${1:-}"
COUNT="${2:-15}"
[[ -n "$SRC" && -d "$SRC" ]] || { echo "Usage: ./pilot-batch.sh <textures-dir> [count]" >&2; exit 1; }

OUT="$SRC/_pilot_batch"
mkdir -p "$OUT"

mapfile -t FILES < <(find "$SRC" -type f -not -path "$OUT/*" \( -iname '*.png' -o -iname '*.dds' -o -iname '*.tga' -o -iname '*.bmp' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.webp' \) -printf '%s\t%p\n' | sort -n | cut -f2-)
TOTAL="${#FILES[@]}"
[[ "$TOTAL" -gt 0 ]] || { echo "No texture images found in: $SRC" >&2; exit 1; }

TAKE="$COUNT"
[[ "$TOTAL" -lt "$TAKE" ]] && TAKE="$TOTAL"

for ((i=0; i<TAKE; i++)); do
  if [[ "$TAKE" -eq 1 ]]; then
    IDX=0
  else
    IDX=$(( i * (TOTAL - 1) / (TAKE - 1) ))
  fi
  cp -f "${FILES[$IDX]}" "$OUT/"
done

echo "Pilot batch ready: $TAKE texture(s) copied from $TOTAL total into $OUT"
