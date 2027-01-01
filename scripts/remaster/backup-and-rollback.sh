#!/usr/bin/env bash
# Safe backup and 1-click rollback generator for REMASTER track (Linux / macOS / Steam Deck)
set -euo pipefail

GAME_DIR="${1:-}"
[[ -n "$GAME_DIR" && -d "$GAME_DIR" ]] || { echo "Usage: ./backup-and-rollback.sh <game-dir>" >&2; exit 1; }

BACKUP_DIR="$GAME_DIR/_backup"
mkdir -p "$BACKUP_DIR"

MANIFEST="$BACKUP_DIR/premod_manifest.txt"
if [[ ! -f "$MANIFEST" ]]; then
  : > "$MANIFEST"
  for f in "$GAME_DIR"/*; do
    [[ -f "$f" ]] || continue
    base="$(basename "$f")"
    [[ "$base" == "RESTORE_ORIGINAL.sh" || "$base" == "RESTORE_ORIGINAL.bat" ]] && continue
    echo "$base" >> "$MANIFEST"
  done
  sort -u -o "$MANIFEST" "$MANIFEST"
fi

COPIED=0
for f in "$GAME_DIR"/*; do
  [[ -f "$f" ]] || continue
  base="$(basename "$f")"
  lower="$(printf '%s' "$base" | tr '[:upper:]' '[:lower:]')"
  case "$lower" in
    *.ini|*.cfg|*.conf|*.xml|*.json|d3d8.dll|d3d9.dll|d3d10.dll|d3d11.dll|d3d12.dll|dxgi.dll|ddraw.dll|opengl32.dll|dinput8.dll|winmm.dll|version.dll)
      if [[ ! -f "$BACKUP_DIR/$base" ]]; then
        cp -f "$f" "$BACKUP_DIR/$base"
        COPIED=$((COPIED + 1))
      fi
      ;;
  esac
done

RESTORE="$GAME_DIR/RESTORE_ORIGINAL.sh"
cat > "$RESTORE" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
DIR="$(cd "$(dirname "$0")" && pwd)"
[[ -d "$DIR/_backup" ]] || { echo "Error: _backup folder not found." >&2; exit 1; }
MANIFEST="$DIR/_backup/premod_manifest.txt"

for f in "$DIR"/*; do
  [[ -f "$f" ]] || continue
  base="$(basename "$f")"
  lower="$(printf '%s' "$base" | tr '[:upper:]' '[:lower:]')"
  case "$lower" in
    d3d8.dll|d3d9.dll|d3d10.dll|d3d11.dll|d3d12.dll|dxgi.dll|ddraw.dll|opengl32.dll|dinput8.dll|winmm.dll|version.dll|reshade.ini|dxvk.conf|dgvoodoo.conf|specialk.ini|rtx.conf)
      if [[ ! -f "$MANIFEST" ]] || ! grep -Fixq "$base" "$MANIFEST"; then
        rm -f "$f"
        echo "Removed added wrapper: $base"
      fi
      ;;
  esac
done

for f in "$DIR/_backup"/*; do
  [[ -f "$f" ]] || continue
  base="$(basename "$f")"
  [[ "$base" == "premod_manifest.txt" ]] && continue
  cp -f "$f" "$DIR/$base"
done
echo "Done. Original files restored and added wrappers removed."
EOF
chmod +x "$RESTORE"

echo "Backup complete: $COPIED file(s) copied into $BACKUP_DIR"
echo "Pre-mod manifest: $MANIFEST"
echo "Rollback script created: $RESTORE"
echo "Note: Only top-level files/wrappers are backed up automatically. Back up modified subfolder files manually."
