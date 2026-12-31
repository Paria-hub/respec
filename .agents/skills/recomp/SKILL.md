---
name: recomp
description: Runs the static recompilation or native PC port pipeline for a legal console game (N64, PS1, PS2, GameCube, Wii, Xbox 360) using N64Recomp, PS2Recomp, psxrecomp, XenonRecomp, gcn-recomp, NWiiRecomp, or decomp-toolkit.
---

# `/recomp` Playbook

Read `references/recomp/03-recomp-pipeline.md` (and `references/recomp/recomp-catalog.md` if needed). Do NOT load `references/remaster/*`.

## Sequential Steps
1. **Preflight check**:
   - Confirm `/game-triage` was run and an original backup exists (`_backup/`).
   - Check required system tools (Git, CMake, Ninja, Clang/MSVC C/C++ compiler or Rust/Cargo, Python). Install only what is missing after user confirmation.
2. **Choose the reference repo**:
   - If the game already has an **established community port** (`Zelda64Recomp`, `Shipwright`, `2Ship2Harkinian`, `UnleashedRecomp`, `OpenGOAL`, `OpenMW`, `Render96`), use it instead of starting from scratch.
   - Otherwise, select the recompiler matching the architecture (see `references/recomp/03-recomp-pipeline.md`).
3. **Extraction & configuration**:
   - Extract binaries/ELF/DOL/XEX/overlays into `work/` (never modify the original).
   - Run the analyzer (e.g., `ps2xAnalyzer`, `splat`, `dtk`) and generate the config file (`.toml` / `.yaml`).
4. **Recompilation & build**:
   - Generate native source code (C/C++/Rust).
   - Configure and build with CMake/Ninja (or Cargo).
   - Read compile/link errors, fix stubs/patches/dependencies, and rebuild.
5. **Smoke test**:
   - Launch the built binary and capture logs.
   - Check: title screen, controls, audio, framerate, save loading.
   - Record any remaining bugs in `work/PROGRESS.md`.
6. **Beginner handoff**:
   - Create a one-click launcher (`PLAY.bat` or `PLAY.ps1`) and explain plainly how to play and how to proceed to `/remaster` for visual upgrades.
