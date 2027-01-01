# Universal Technical Glossary — Static Game Recompilation (All Consoles)

> Grounded in reference repositories: `N64Recomp`, `RT64`, `psxrecomp`, `PS2Recomp`, `TMB_Recomp` (`BozoEngine`), `ps3recomp`, `psprecomp` (`BaiserPortableGE`/`BaiserRSXRenderer`), `3dsrecomp` (`zakuro`), `PSRecomp-AutoToolkits` (`Vorlain`), `Runtime-Auditor`, `OmniRecomp-Hub`, `Loom`/`Spindle`, `gcn-recomp`, `NWiiRecomp`, `GameCubeRecompiled`, `decomp-toolkit (dtk)`, `XenonRecomp`, `ReXGlue` (`HydroThunderPORT`), `xboxrecomp` (`etmxb`), `snesrecomp`, `SaturnRecomp`, `RecompLauncher`, `RecompAchievements`, `recomp-ui`, `Game-Format-Converter-Enhanced`, `open-net`.

## 1. Console Matrix
| Console | CPU / GPU | Legal Format | Toolkit / Reference |
| :--- | :--- | :--- | :--- |
| **N64** | MIPS `R4300i` / RCP (`RSP`+`RDP`) | `.z64` (big-endian) | `N64Recomp` + `RT64` |
| **PS1** | MIPS `R3000A` / `GTE` (`COP2`) | `.cue`/`.bin`, `.chd`, PS-EXE | `psxrecomp`, `PSRecomp-AutoToolkits`, `AC1Recomp` (UX ref) |
| **PS2** | MIPS `R5900` (EE) + `VU0`/`VU1` / GS + IOP | `ELF`, `SYSTEM.CNF` | `PS2Recomp`, `TMB_Recomp` (`BozoEngine`) |
| **PSP** | MIPS `Allegrex` + `VFPU` / GE | `EBOOT.BIN`, `.prx` | `psprecomp` (`sp00nznet`) + `BaiserPortableGE`/`Renderer` (`vVKamiVv`), `PSRecomp-AutoToolkits`, `rengoku`/`astonishia`/`crimsongem` |
| **Nintendo 3DS** | `ARM11` / `PICA200` | `.cia`, `.3ds` | `3dsrecomp` + `zakuro` (`fearkov`) |
| **PS Vita** | `ARMv7-A` + `NEON` / `SceGxm` | `.vpk`, `FSELF`, `.gxp` | `PSRecomp-AutoToolkits` (`psvita-autotoolkit/`) |
| **PS3** | Cell BE (`PPU` + 6× `SPU`) / `RSX` | `EBOOT.BIN`, `PARAM.SFO`, `.self`, `.sprx`, `.psarc` | `ps3recomp`, `PSRecomp-AutoToolkits`, `Loom` + `Spindle` |
| **PS4 / PS5** | `x86-64` (Jaguar / Zen 2) / `GCN` / `RDNA2` | `SELF`/`ELF`, `ZAR` | `PSRecomp-AutoToolkits` |
| **GameCube / Wii** | PowerPC `Gekko` / `Broadway` / `GX` (`TEV`) | `.dol`, `.elf`, `.rvz` | `gcn-recomp`, `NWiiRecomp`, `GameCubeRecompiled`, `dtk` |
| **Original Xbox** | `x86` Pentium III / `NV2A` | `.xbe`, `.xiso.iso` | `xboxrecomp` (`etmxb`, `burnout3`) |
| **Xbox 360** | PowerPC `Xenon` / `Xenos` | `.xex`, `GoD`, `ZAR` | `XenonRecomp`, `ReXGlue` (`HydroThunderPORT`, `UnleashedRecomp`) |
| **SNES / Saturn** | `65816` / dual `SH-2` | `.sfc`/`.smc`, `.cue`/`.bin` | `snesrecomp`, `SaturnRecomp` |
| **Wii U / Switch** | PowerPC `Espresso` / ARM `Tegra X1` | `.wux`/`.wud`, `.nsp`/`.xci`/`.nup` | Community recomps (e.g., `ZeldaWWHDRecomp`, `super-odyssey-pc-recomp`) |
| **PC DOS / Retro** | `x86` 16-bit / `Z80` | DOS folder, tape | `OpenNighthawk`, `zxrecomp` |

## 2. Core Recompilation Terms
- **Static Recompilation (AOT)**: ahead-of-time translation of machine code into native C/C++/Rust (no emulator/JIT).
- **Lifting / CFG**: translating instructions (MIPS/PPC/ARM/SPU) into host code and mapping branches/loops via recursive descent.
- **Stripped binary & Ghidra**: retail binary with symbols removed; export TOML/CSV maps (e.g., `ExportPS2Functions.java`).
- **Stubs (`handler@0xADDRESS`, `ret0`/`ret1`/`reta0`) / `skip`**: native replacements for SDK calls or triage return stubs.
- **Indirect jump / Jump table**: computed jumps (`jr`, `bctr`, `switch`) declared in config or resolved via `lookupFunction(...)`.
- **Overlay / Dynamic module**: runtime-loaded code (`.ovl`, `.prx`, `.sprx`, `.rel`); `psxrecomp` captures, compiles, and caches streamed overlays with an interpreter fallback.
- **HLE vs LLE**: high-level native API rewrites (fast) vs low-level hardware emulation.
- **`.opd` / `LV2` / `NID` (PS3)**: PPU function descriptors, kernel syscalls, and hashed PRX import IDs.
- **EE / `MMI` / `VU0`/`VU1` / `IOP`/`IRX` (PS2)**: R5900 CPU, 128-bit SIMD, vector units, and I/O processor (`ps2xIOP`).
- **Endianness (N64)**: always convert a copy to `.z64` (big-endian) before analysis.
- **Route B Local Build (`Loom`)**: player brings hash-verified legal dump; zero bundled game assets.
- **Native Engine Migration (`BozoEngine` pattern)**: replace interpreters with bit-for-bit verified C++ on native PC services.
- **Oracle / Differential trace**: compare recomp vs emulator step-by-step via `scripts/recomp/oracle-diff.py`.

## 3. Resolution, 60 FPS, Stability & Ecosystem
- **Resolution & Aspect**: *internal resolution scaling*, *dynamic viewport*, **Hor+** (widens view, not Vert-), *UI anchoring / safe zone*, *scaled render targets*, *borderless fullscreen*, *DPI scaling*.
- **Sharpness & Rendering**: *anisotropic filtering (AF x16)*, *half-pixel offset / sub-pixel precision (PGXP)*, *alpha test/blending*, *CLUT decoding*, `MSAA`/`FXAA`/`SMAA`, `FSR`/`DLSS`/`DLAA`, *Vulkan / D3D12 / Metal*.
- **60 FPS & Timing**: **delta-time decoupling** or **fixed timestep + interpolation**, consistent *frame pacing* (`16.67 ms`), *VSync / VRR*, *FMV/cutscene sync* at native speed.
- **Zero Stutter & Perf**: **pre-menu shader/pipeline manifest** (`ReXGlue` / `HydroThunderPORT`), **mission cache** (progressive per-level code caching, `AC1Recomp`), **dynamic resolution**, **OpenBIOS** (BIOS-free PS1 setup), **shared memory cards / multi-revision single binary**, AOT `SPIR-V`, **PGO**, **LTO**, **SIMD** (`SSE4`/`AVX2`), *adaptive memory / warm-cache*.
- **Ecosystem**: **`RecompLauncher`** (cross-platform BYO hub + **`RecompLauncher-Playnite`**), **`OmniRecomp-Hub`** (unified hub), **`Runtime-Auditor`** (live 3D render + 3s audio probes), **`RecompAchievements`** (local-pipe C SDK: Native/Memory/Events), **`recomp-ui`** (shared overlay UI), **`Game-Format-Converter-Enhanced`** (portable converter, zero keys), **`BaiserRSXRenderer`** (SDL3 GPU for PS3), **`Spindle`** (glTF for Blender/Godot), **`open-net`** (self-hosted online rooms/relay), **rollback netcode / GekkoNet + snapshot ring buffer** (deterministic fixed-tick fighting-game netplay, ref: `Tsamiuy/jsp-vs-ex`).
