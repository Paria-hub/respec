---
name: game-triage
description: Automatically diagnoses a game (ROM, ISO, DOL, ELF, XEX, or PC folder), checks its SHA-256 hash and installed tools, then recommends the best GitHub method (existing port, recomp, decomp, engine rewrite, RTX Remix, or remaster wrapper). Use first when the user is a beginner.
---

# `/game-triage` Playbook

Execute these steps in order while speaking plainly to the user:

1. **Ask for the path** to the game if not provided (PC folder or ROM/ISO/DOL/XEX file).
2. **Run the read-only diagnostic script**:
   ```powershell
   powershell -ExecutionPolicy Bypass -File scripts/triage.ps1 -Path "<PATH>"
   ```
   (On Linux/macOS, use equivalent `file`, `sha256sum`, and `ls` commands.)
3. **Cross-check the output with**:
   - `references/shared/02-decision-matrix.md` (which track fits best: `RECOMP` or `REMASTER`?).
   - Load ONLY the matching catalog: `references/recomp/recomp-catalog.md` OR `references/remaster/remaster-catalog.md` (never both).
4. **Verify legality & safety** (`references/shared/06-verification-and-legal.md`):
   - Not an anti-cheat online multiplayer game.
   - Files supplied locally by the user.
5. **Present a concise summary (max 5 lines)**:
   - **Detected game / platform**: ...
   - **SHA-256 hash**: ... (confirms exact region/revision)
   - **Recommended method**: `Existing port` / `Recomp` / `Decomp` / `RTX Remix` / `Wrapper + AI Upscale + ReShade`
   - **Honest difficulty**: Easy / Medium / Hard
   - **Next step**: ask for a simple "OK" to launch `/recomp` or `/remaster`.
