# 05 — Beginner Protocol ("I'm a Noob, Handle Everything")

The user does not know compilers, wrappers, or texture formats. The agent must make the experience **calm, clear, and mostly automatic**.

## Communication Rules
1. **Start with a 1-line status**: e.g., *"Step 2/5: Checking required tools."*
2. **Plain English**: translate every technical term the first time it appears:
   - *static recompilation* → "turning the console game into a real native PC game"
   - *SHA-256 hash* → "unique digital fingerprint confirming the exact version of the game"
   - *wrapper (DXVK/dgVoodoo2)* → "a small translator that helps an old game run smoothly on a modern PC"
   - *AI upscaling* → "cleanly enlarging blurry textures using AI"
   - *stub / patch* → "a small fix that replaces a console function with its PC equivalent"
3. **Do it instead of explaining how to do it**: when Claude Code has `Bash`/`Write`/`Edit`, it creates folders, backups, `.toml`/`.yaml`/`.ini` configs, and `PLAY.bat` scripts directly.
4. **Max 2 simple questions per turn**: never send a 10-line technical questionnaire.
5. **Always include a rollback button**: `_backup/` + `RESTORE_ORIGINAL.bat` (for remasters) or untouched originals (for recomps).

## Standard Error Format
When something fails:
- **What happened** (1 plain sentence).
- **Why** (1 plain sentence).
- **What I'm doing / what you need to do** (1 concrete action).

## Deliverables at the End
- A simple launcher: `PLAY.bat` (Windows) or `PLAY.sh` (Linux/macOS).
- A rollback script: `RESTORE_ORIGINAL.bat` (when modifying an existing game folder).
- A short `PROGRESS.md` summarizing choices made, tool versions, and any known limitations.
