---
name: recomp
description: Runs the static recompilation or native PC port pipeline for a legal console game (N64, PS1, PS2, PSP, PS Vita, PS3, PS4/PS5, GameCube, Wii, Xbox, Xbox 360) using N64Recomp, PS2Recomp, psxrecomp, ps3recomp, PSRecomp-AutoToolkits, Loom/Spindle, ReXGlue, XenonRecomp, xboxrecomp, gcn-recomp, NWiiRecomp, or decomp-toolkit.
---

# `/recomp` Playbook

Read `references/recomp/03-recomp-pipeline.md` (and `references/recomp/recomp-catalog.md` if needed). Do NOT load `references/remaster/*`.

## Sequential Steps
1. **Preflight & fast-apply plan**:
   - Confirm `/game-triage` was run and an original backup exists (`_backup/`).
   - Run `python scripts/recomp/apply-recomp.py <game-path>` to generate a compact `work/RECOMP_PLAN.json` + one-click `work/setup_recomp.ps1`/`.sh` for supported profiles (`n64`, `ps1`, `ps2`, `ps3`, `ps3-godot`, `vita`, `gc-wii`, `xbox`, `x360`; pass `--platform <key>` for ambiguous formats like `.cue`, `.elf`, `.pkg`, `.self`, `.psarc`, or `EBOOT.BIN`). For other platforms (`PSP`, `PS4/PS5`, `3DS`, `SNES`, `Saturn`, `Wii U`, `Switch`), pick the toolkit manually from `references/recomp/recomp-catalog.md`.
   - Check required system tools (Git, CMake, Ninja, Clang/MSVC C/C++ compiler or Rust/Cargo, Python; Godot 4.7+ / Blender 4.2+ only for `Loom` + `Spindle`). Install only what is missing after user confirmation.
2. **Choose the reference repo**:
   - If the game already has an **established community port** (`Zelda64Recomp`, `Shipwright`, `2Ship2Harkinian`, `UnleashedRecomp`, `HydroThunderPORT`, `project-pyrrhus`, `project-helghast`, `qwarks-awakening`, `OpenGOAL`, `OpenMW`, `Render96`), use its **Route B local build** instead of starting from scratch.
   - Otherwise, select the recompiler matching the architecture (see `references/recomp/03-recomp-pipeline.md` and `references/recomp/recipes/`).
3. **Extraction & configuration**:
   - Extract binaries/ELF/DOL/XEX/XBE/EBOOT.BIN/PARAM.SFO/overlays into `work/` (never modify the original).
   - Hash-verify inputs against the port manifest before running conversions.
   - Run the analyzer (e.g., `ps2xAnalyzer`, `splat`, `dtk`, or `Spindle` reader) and generate the config file (`.toml` / `.yaml`).
4. **Recompilation & build**:
   - Generate native source code (C/C++/Rust or Godot extension via `Loom`).
   - Configure and build with CMake/Ninja (or Cargo); enable PGO only for final release builds.
   - Read compile/link errors, fix stubs/patches/dependencies using the matching `references/recomp/recipes/*.md`, and rebuild (with `scripts/auto-loop.ps1`/`.sh`).
5. **Smoke test & polish**:
   - Launch the built binary and capture logs. Warm up a pre-menu Vulkan shader/pipeline manifest if supported to avoid first-use hitches.
   - Check: title screen, controls, audio, framerate, save loading (and `open-net` if multiplayer is requested).
   - Record any remaining bugs in `work/PROGRESS.md`.
6. **Beginner handoff**:
   - Create a one-click launcher (`PLAY.bat` or `PLAY.ps1`) and explain plainly how to play and how to proceed to `/remaster` for visual upgrades.
