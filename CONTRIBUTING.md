# Contributing

Contributions are welcome — especially **verified SDK stub recipes** under `references/recomp/recipes/`, better remaster presets under `scripts/remaster/presets/`, and bug fixes.

## Strict Rules
1. **No copyrighted files ever** — never commit ROMs, ISOs, BIOS files, console keys, game assets, or commercial textures.
2. **Keep tracks strictly isolated**:
   - Recomp-only files go in `references/recomp/` or `scripts/recomp/`.
   - Remaster-only files go in `references/remaster/` or `scripts/remaster/`.
   - Shared docs go in `references/shared/`.
3. **Save tokens**: keep router files (`CLAUDE.md`, `AGENTS.md`, `GEMINI.md`) lean; put deep detail in the matching track folder.
4. **Verify before opening a PR**:
   - `node --check install.js`
   - `python -m py_compile scripts/recomp/oracle-diff.py scripts/recomp/frame-check.py scripts/recomp/hash-lookup.py scripts/recomp/apply-recomp.py`
   - Confirm `node install.js <tmp> --mode recomp --claude` has zero remaster leaks and `--mode remaster --claude` has zero recomp leaks.
5. **Adding a stub recipe**: include only the verified SDK/engine name, stub signature, return behavior, and fallback note.
