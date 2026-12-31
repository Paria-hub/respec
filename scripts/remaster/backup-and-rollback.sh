#!/usr/bin/env bash
# Safe backup and 1-click rollback generator for REMASTER track (Linux / macOS / Steam Deck)
set -euo pipefail

GAME_DIR="${1:-}"
[[ -n "$GAME_DIR" && -d "$GAME_DIR" ]] || { echo "Usage: ./backup-and-rollback.sh <game-dir>" >&2; exit 1; }

BACKUP_DIR="$GAME_DIR/_backup"
mkdir -p "$BACKUP_DIR"

COPIED=0
for pattern in '*.ini' '*.cfg' '*.conf' '*.xml' '*.json' 'd3d8.dll' 'd3d9.dll' 'd3d10.dll' 'd3d11.dll' 'dxgi.dll' 'ddraw.dll' 'opengl32.dll'; do
  for f in "$GAME_DIR"/$pattern; do
    [[ -f "$f" ]] || continue
    base="$(basename "$f")"
    if [[ ! -f "$BACKUP_DIR/$base" ]]; then
      cp -f "$f" "$BACKUP_DIR/$base"
      COPIED=$((COPIED + 1))
    fi
  done
done

RESTORE="$GAME_DIR/RESTORE_ORIGINAL.sh"
cat > "$RESTORE" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
DIR="$(cd "$(dirname "$0")" && pwd)"
[[ -d "$DIR/_backup" ]] || { echo "Error: _backup folder not found." >&2; exit 1; }
cp -rf "$DIR/_backup/." "$DIR/"
echo "Done. Original backed-up files restored."
EOF
chmod +x "$RESTORE"

echo "Backup complete: $COPIED file(s) copied into $BACKUP_DIR"
echo "Rollback script created: $RESTORE"
