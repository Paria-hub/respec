#!/usr/bin/env bash
# Selects a small, varied pilot batch of textures for AI upscaling verification (Linux / macOS)
# Uses Python 3 so it works cleanly on macOS Bash 3.2 / BSD find as well as Linux.
set -euo pipefail

SRC="${1:-}"
COUNT="${2:-15}"
[[ -n "$SRC" && -d "$SRC" ]] || { echo "Usage: ./pilot-batch.sh <textures-dir> [count]" >&2; exit 1; }

OUT="$SRC/_pilot_batch"
mkdir -p "$OUT"

python3 - "$SRC" "$OUT" "$COUNT" <<'PY'
import os
import shutil
import sys
from pathlib import Path

src = Path(sys.argv[1]).resolve()
out = Path(sys.argv[2]).resolve()
count = max(1, int(sys.argv[3]))
exts = {".png", ".dds", ".tga", ".bmp", ".jpg", ".jpeg", ".webp"}

files = []
for root, _, names in os.walk(src):
    rp = Path(root).resolve()
    if rp == out or out in rp.parents:
        continue
    for name in names:
        p = rp / name
        if p.suffix.lower() in exts:
            try:
                files.append((p.stat().st_size, str(p), p))
            except OSError:
                continue

files.sort(key=lambda item: (item[0], item[1]))
total = len(files)
if total == 0:
    print(f"No texture images found in: {src}", file=sys.stderr)
    sys.exit(1)

take = min(count, total)
selected = [files[0][2]] if take == 1 else [files[i * (total - 1) // (take - 1)][2] for i in range(take)]
pad = max(2, len(str(take)))

for i, path in enumerate(selected, start=1):
    shutil.copy2(path, out / f"{i:0{pad}d}_{path.name}")

print(f"Pilot batch ready: {take} texture(s) copied from {total} total into {out}")
PY
