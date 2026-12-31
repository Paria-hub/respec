#!/usr/bin/env bash
# Checks Linux / macOS / Steam Deck tools required for Respec static recompilation builds.
set -euo pipefail

MISSING=0
echo "=== RESPEC RECOMP TOOLCHAIN CHECK ==="
for t in git cmake ninja clang python3 cargo node; do
  if command -v "$t" >/dev/null 2>&1; then
    printf "  %-8s OK\n" "$t"
  else
    printf "  %-8s MISSING\n" "$t"
    MISSING=$((MISSING + 1))
  fi
done

if [[ "$MISSING" -eq 0 ]]; then
  echo ""
  echo "All core Respec recomp tools are installed."
  exit 0
fi

echo ""
echo "Missing $MISSING tool(s). Install using your package manager:"
echo "  Ubuntu/Debian : sudo apt install git cmake ninja-build clang python3 python3-pil nodejs && curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh"
echo "  macOS (brew)  : brew install git cmake ninja llvm python rust node"
exit 2
