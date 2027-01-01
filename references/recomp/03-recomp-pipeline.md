# 03 — Technical Pipelines: Static Recompilation & Decompilation

## A. Static Recompilation Pipeline (Core Pattern)

Every major project (`N64Recomp`, `PS2Recomp`, `psxrecomp`, `XenonRecomp`, `gcn-recomp`) follows the same loop:

```text
Legal binary (ROM/ELF/DOL/XEX)
   │  (1) Verify SHA-1 / SHA-256 hash
   ▼
Analyzer (functions, symbols, overlays, indirect jumps)
   │  (2) Generate config (.toml / .yaml)
   ▼
Static recompiler (MIPS / PowerPC → C / C++ / Rust)
   │  (3) Stubs, hooks & system-call patches
   ▼
Native build (CMake + Ninja + Clang/MSVC or Cargo) + Runtime
   │  (4) Smoke test & read first crash log
   ▼
Native PC executable (+ RT64 / D3D11 / D3D12 / Vulkan / OpenGL)
```

### Architecture Details

1. **N64 (`N64Recomp` + `RT64`)**
   - Check endianness (`.z64` big-endian recommended; convert a copy of `.n64`/`.v64` if needed).
   - Identify function symbols/addresses and dynamic overlays.
   - Configure the `N64Recomp` TOML, generate C/C++, link with runtime + `RT64` (D3D12/Vulkan/Metal).
   - Test framerate patches (decouple logic from rendering if the game relies on 20/30 fps ticks).

2. **PS2 (`PS2Recomp`)**
   - Extract the `ELF` from the legal ISO into `work/` (never modify the original ISO).
   - Run `ps2xAnalyzer` on the ELF to detect functions and output the TOML (stubs, skips, patches).
   - Run `ps2xRecomp` to translate MIPS R5900 (EE) into C++.
   - Link and build with `ps2xRuntime` (memory mapping, VU0/MMI SSE/AVX intrinsics, syscalls).
   - Iteratively fix unstubbed calls and boot crashes.

3. **PS1 (`psxrecomp`)**
   - Extract the PS-EXE and overlays from the legal disc image.
   - Translate MIPS R3000A → C with `psxrecomp`.
   - Configure the modular runtime (cached streamed overlays, interpreter fallback for unresolved code, adaptive widescreen).

4. **GameCube / Wii (`gcn-recomp` / `NWiiRecomp` / `GameCubeRecompiled`)**
   - Inspect the extracted `.dol` / `.elf` inside `work/`.
   - Translate PowerPC 750CXe (Gekko) / Broadway → C/C++ (or Rust for `GameCubeRecompiled`).
   - Link runtime layers (CPU context, DVD I/O, audio, GX/TEV → OpenGL/D3D/Vulkan).

5. **PS3 (`ps3recomp` / `PSRecomp-AutoToolkits` / `Loom` + `Spindle`)**
   - Input: already-decrypted legal dump (`PS3_GAME/USRDIR/EBOOT.BIN`, `PARAM.SFO`, `.self`/`.sprx`, `.psarc`) inside `work/`. Never ship game files or keys.
   - **Static C/C++ route (`ps3recomp`)**: parse `.opd` + PPU recursive-descent CFG, lift SPU jobs to SSE/AVX2 SIMD, stub LV2 syscalls & NID imports, translate RSX Cg → Vulkan SPIR-V.
   - **Route B Native Godot route (`Loom` + `Spindle`)**: hash-verify the player's own files, run title conversion steps (`Spindle` → neutral scene → glTF 2.0), compile the lifted code into a native Godot 4.7+ extension with a pinned toolchain (Nix or pinned downloads).
   - **Optional online play**: wire `open-net` (self-hosted rooms, matchmaking, leaderboards, NAT relay) via its Godot add-on or Go server.

6. **Xbox 360 (`XenonRecomp` / `ReXGlue`) & Original Xbox (`xboxrecomp`)**
   - Targets only legitimate `.xex` (Xbox 360) or `.xbe` (Original Xbox) binaries already extracted by the user.
   - `ReXGlue` adds a Vulkan SDK path with **pre-menu shader/pipeline cache manifests** (eliminates first-use hitches) and PGO release builds.
   - Usually requires substantial game-specific stubs and runtime work.

## A2. Route B Local-Build & Fast-Apply Pattern (from `undecuple`)
When building or applying a community recomp port:
1. **Hash-verified local build**: player provides their own decrypted dump; script checks SHA-256 against the port manifest before touching anything.
2. **Derived data stays private**: output generated scenes, shaders, and native binaries into `work/` (gitignored).
3. **Pinned toolchain**: prefer reproducible builds (`clang`/LLVM, CMake, Ninja, Godot 4.7+ / Nix flake where available).
4. **Pre-menu shader warm-up & PGO**: ship a pipeline/shader manifest (text/JSON list of shader hashes, no proprietary blobs) so the first launch compiles caches with a progress screen, then enable PGO for final builds.
5. **Automated plan generation**: run `python scripts/recomp/apply-recomp.py <game-path>` to generate `work/RECOMP_PLAN.json` + a one-click `work/setup_recomp.ps1`/`.sh` launcher.

## B. Matching Decompilation Pipeline (Clean Source Code Goal)

Standard N64/GC/Wii community workflow:
1. **`splat`** (or **`dtk`** for GC/Wii): splits the ROM/binary into `.s`, data, and assets from a YAML config.
2. **`m2c`**: generates an initial readable C draft from assembly.
3. **Compile with the original era compiler**: required for matching optimizations.
4. **`objdiff`**: compares freshly compiled vs. original object files side by side (instructions, registers, offsets).
5. **`decomp-permuter`**: automates C variations to reach a 100% byte match.

## C. Common Pitfalls (Always Check)
- **Wrong revision / region**: USA v1.0 vs. v1.1 vs. EUR have different offsets — always check hashes first.
- **Framerate-tied physics**: jumping from 30 to 60 fps can double game speed without proper delta-time decoupling.
- **Overlays / dynamically loaded code**: don't assume all code lives in the main binary.
- **Indirect jumps / jump tables**: track these explicitly in the TOML/YAML config.
