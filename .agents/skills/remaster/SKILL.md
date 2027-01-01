---
name: remaster
description: Runs the full game remaster pipeline (DXVK/dgVoodoo2 wrapper, RTX Remix path-tracing, AI texture upscaling via chaiNNer/Upscayl, HDR/frame pacing via SpecialK, ReShade shaders, widescreen, 60 fps, QoL, and modern controls).
---

# `/remaster` Playbook

Read `references/remaster/04-remaster-pipeline.md` (and `references/remaster/remaster-catalog.md` if needed). Do NOT load `references/recomp/*`.

## Sequential Steps
1. **Backup & baseline**:
   - Create `_backup/` holding original configs/files that will be modified (`backup-and-rollback.ps1` / `.sh` cover top-level files/wrappers only; back up any replaced files inside subfolders manually).
   - Record starting resolution, framerate, and visuals (ideally 1–2 "before" screenshots).
2. **Compatibility layer & modern API**:
   - Legacy PC Glide / DX1–DX7: `dgVoodoo2` (→ DX11/12).
   - PC DX8 / DX9: choose between `RTX Remix` (full PBR/path-tracing remaster if compatible) or `DXVK` (→ Vulkan for stability + ReShade).
   - N64 port / `Zelda64Recomp`: configure `RT64` (widescreen, resolution, anti-aliasing, ray tracing if available).
   - Frame pacing / HDR / stuttering: configure `SpecialK` (or a clean framerate cap).
3. **AI texture & UI remaster**:
   - Identify the game's art style (pixel art / stylized / realistic).
   - Dump or extract a **small pilot batch** (10–20 textures) before processing the entire game.
   - Process the batch in `chaiNNer` or `Upscayl` with the right model, preserving alpha and mipmaps.
   - Verify the pilot batch in-game, then process the rest.
4. **Lighting, shaders & post-processing**:
   - Install/configure `ReShade` with a **clean, faithful preset** (avoid overdone bloom/sharpen/saturation).
5. **Modern QoL**:
   - Native resolution, 16:9 / 21:9 (fix stretched HUD where possible).
   - 60 fps / high framerate (verify physics and audio aren't sped up!).
   - Clean controller / mouse-keyboard bindings.
6. **Verification & rollback**:
   - Compare before/after (sharpness, color, HUD, FPS, stability, audio).
   - Provide `PLAY.bat` (remastered version) and `RESTORE_ORIGINAL.bat` (clean rollback to original).
