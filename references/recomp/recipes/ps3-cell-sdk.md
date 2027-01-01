# PS3 Cell BE (PPU / SPU / RSX) SDK & Route B Recipe

Target: `ps3recomp`, `PSRecomp-AutoToolkits` (`ps3-autotoolkit/`), or `Loom` + `Spindle` (native Godot 4.7+ port).

## Priority Stub Groups (Boot Order)
1. **LV2 Kernel & Threading (`sys_ppu_thread`, `sys_mutex`, `sys_lwmutex`, `sys_event_queue`, `sys_timer`)** — map directly to native OS threads/mutexes; verify TLS and `.opd` function descriptor tables first.
2. **NID Import Resolution (`cellSysmodule`, `cellSysutil`)** — resolve imported PRX NIDs via a table; return offline single-player defaults (`sysutil` locale, trophy/np stubs, clean shutdown callbacks).
3. **Filesystem / Archives (`cellFs`, `.psarc`)** — map `/dev_bdvd/PS3_GAME/USRDIR/` and `/dev_hdd0/` to the extracted legal `work/` folder (read-only disc, writable save/cache dirs).
4. **SPU Jobs (`cellSpurs`, `sys_spu`)** — lift SPU tasks ahead of time to native SSE/AVX2 functions (or stub non-critical audio/particle jobs to no-op during initial boot triage).
5. **Input, Audio & Saves (`cellPad`, `cellAudio`, `cellSaveData`)** — return "pad connected / idle" at boot; stub `cellAudio` to silence until title screen works; map saves to `work/saves/`.
6. **Graphics (`cellGcmSys` / RSX)** — hook above the command stream into Vulkan (or Godot's `RenderingDevice` in `Loom`); translate RSX Cg shaders AOT to SPIR-V and warm up a shader/pipeline manifest before the main menu.

## Route B Local-Build Checklist (from `undecuple/loom` & `spindle`)
- **Hash-verify** the player's already-decrypted `EBOOT.BIN` / `PARAM.SFO` before running conversions.
- **No emulation, no bundled assets**: build all derived glTF/SPIR-V/binaries locally inside `work/`.
- **Optional online play**: integrate `open-net` (self-hosted rooms, matchmaking, leaderboards, NAT relay).
- **Test without game data**: keep unit tests on synthetic inputs so CI runs cleanly on Windows (`clang-cl`), Linux (`lavapipe`), and macOS arm64.

## Smart Fallback (if blocked past retry cap)
Configure **RPCS3** with Vulkan, resolution scaling, SPU/PPU LLVM, shader compilation progress, and game-specific patches where safe.
