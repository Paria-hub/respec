# PS2 Sony SDK & Common Engine Stub Recipe

Target: `PS2Recomp` (Ghidra `ExportPS2Functions.java` → TOML/CSV for stripped retail ELFs, or `ps2xAnalyzer` fallback → `ps2xRecomp` → `ps2xRuntime` + `ps2xIOP`).

## Priority Stub Groups (Boot Order)
1. **`libkernel` (threads & memory)** — thread creation, semaphores, timers, heap init, syscall dispatch (`handleSyscall` / `$v1` fallback). Return success on non-blocking init calls first to get past early boot.
2. **`libcdvd` (disc I/O)** — map `sceCdRead` / file opens directly to the extracted legal `work/` folder (never modify the original ISO). Use `handler@0xADDRESS` (or `ret0`/`ret1`/`reta0` for triage) on stripped games.
3. **`libdma` / `libgs` / `libvif` (graphics path)** — watch DMA packets to GS/VU1; stub debug/sync waits only after verifying no infinite loop on completion flags.
4. **`libpad` / `libmc` (input & memory card)** — return "controller connected / no buttons pressed" at boot; map memory card saves to a local `saves/` folder.
5. **Audio (`libsd` / `ADX` / `CRI`)** — stub safely to silence during initial boot debugging so audio doesn't block reaching the title screen.

## Post-Boot Native Evolution (`BozoEngine` pattern)
Once the game boots, hot routines can be decompiled/verified bit-for-bit in C++ and moved onto native PC services (as in `TMB_Recomp` / `BozoEngine`), removing IOP/SPU2/GS/VIF/VU interpreters entirely for rock-solid 60 FPS and multi-resolution scaling.

## Common Middleware
- **RenderWare (RW3)** — look for `RwEngineInit` / `RpWorld` / `RwCamera`; many PS2 titles share near-identical boot sequences.
- **CRI Sofdec / ADX** — skip FMV cutscenes cleanly first if video decode blocks reaching the menu.

## Smart Fallback (if blocked past retry cap)
Configure **PCSX2** with internal resolution scaling, widescreen patch, 60 fps patch (if physics-safe), HD texture replacement folder, and `ReShade`.
