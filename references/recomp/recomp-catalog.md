# Recomp & Decomp GitHub Catalog (Load ONLY for Recomp tasks)

| Platform | Project | GitHub Repository | Role |
| :--- | :--- | :--- | :--- |
| **N64** (MIPS R4300i) | **N64Recomp** | `https://github.com/N64Recomp/N64Recomp` | Leading MIPS → C++ static recompiler (Mr-Wiseguy). |
| **N64** (Zelda MM / OoT) | **Zelda64Recomp** | `https://github.com/Zelda64Recomp/Zelda64Recomp` | Native PC port built on N64Recomp. |
| **N64** (Renderer) | **RT64** | `https://github.com/rt64/rt64` | D3D12/Vulkan/Metal renderer for N64 ports (widescreen, RT). |
| **Xbox 360** (PowerPC) | **XenonRecomp** | `https://github.com/hedge-dev/XenonRecomp` | Xbox 360 PowerPC → x86-64 static recompiler. |
| **Xbox 360** (SDK / Vulkan) | **ReXGlue** | `https://github.com/rexglue/rexglue-sdk` | Xbox 360 static recomp SDK (used by `HydroThunderPORT` with pre-menu Vulkan shader manifests + PGO). |
| **Xbox 360** | **UnleashedRecomp** | *(hedge-dev / community)* | Flagship Xbox 360 static recomp (*Sonic Unleashed*). |
| **Xbox (Original)** | **enter-the-matrix-recomp / xboxrecomp** | `https://github.com/jeremybris/enter-the-matrix-recomp` | Original Xbox static recomp reference (*Enter the Matrix*, alongside `burnout3`). |
| **PS3** (Cell BE runtime) | **ps3recomp** | `https://github.com/sp00nznet/ps3recomp` | Upstream static recompilation runtime libraries for PS3 (PPU/SPU, LV2/NID stubs, Vulkan backend). |
| **PS1–PS5** (Unified) | **PSRecomp-AutoToolkits** | `https://github.com/Vorlain/PSRecomp-AutoToolkits` | Unified C++20/Python pipeline & auto-detect launcher (PS1, PSP, Vita, PS2, PS3, PS4, PS5). |
| **PS3 → Godot** (Route B) | **Loom** | `https://github.com/undecuple/loom` | Local build toolkit: player's own disc dump → hash check → native Godot 4.7+ extension (no emulation). |
| **Assets → Blender/Godot** | **Spindle** | `https://github.com/undecuple/spindle` | Console game data → neutral scene → editable Blender scene → Godot-ready glTF 2.0 (headless or UI). |
| **Online / Multiplayer** | **open-net** | `https://github.com/undecuple/open-net` | Self-hosted rooms, matchmaking, leaderboards & NAT traversal/relay for recomp ports (Go + Godot add-on). |
| **Rollback Netcode** | **jsp-vs-ex** | `https://github.com/Tsamiuy/jsp-vs-ex` | PS3 fighting-game port (`MIT`) with opt-in **GekkoNet** rollback netcode: fixed-tick determinism, shared PRNG seed, snapshot ring buffer & headless re-simulation. |
| **PS3** (Reference ports) | **project-pyrrhus / helghast / qwarks-awakening** | `https://github.com/undecuple` | Original PS3 static recomp & Route B ports (Killzone 2/3, Ratchet & Clank, Toro! Let's Party!, Elevator Action Deluxe). |
| **PS3** (Discovery feed) | **ps3rc-feed** | `https://github.com/undecuple/ps3rc-feed` | Read-only GitHub activity feed for PS3 recompilation projects. |
| **PS2** (MIPS R5900 EE) | **PS2Recomp** | `https://github.com/ran-j/PS2Recomp` | `ps2xAnalyzer` → TOML → `ps2xRecomp` → `ps2xRuntime` + `ps2xIOP` (C++). |
| **PS2** (Native engine ref) | **TMB_Recomp / BozoEngine** | `https://github.com/TheBozos/TMB_Recomp` | *Twisted Metal: Black* bit-for-bit C++ port replacing IOP/SPU2/GS/VIF/VU interpreters. |
| **SNES / Saturn** | **snesrecomp / SaturnRecomp** | `https://github.com/Xarishark` | Reference mirrors: `MegaManXSNESRecomp` (SNES), `Baroque-SaturnRecomp` (Saturn). |
| **PC DOS** (1:1 verified) | **OpenNighthawk** | `https://github.com/TideGear/OpenNighthawk` | Statically recompiled DOS game verified 1:1 against the original. |
| **Launcher / Hub** | **RecompLauncher** | `https://github.com/elripalda/RecompLauncher` | Cross-platform hub (Win/macOS/Linux/Android) to install, update, and play BYO recomps. |
| **Achievements SDK** | **RecompAchievements** | `https://github.com/elripalda/RecompAchievements` | Zero-server local-pipe C SDK (Native X360, Memory RAM rules, Events, Ranked/Casual). |
| **Shared UI** | **recomp-ui** | `https://github.com/RetroPortingToolKit/recomp-ui` | Shared launcher and in-game settings overlay UI (R.A.I.D. community). |
| **Format Converter** | **Game-Format-Converter-Enhanced** | `https://github.com/Xarishark/Game-Format-Converter-Enhanced` | Portable converter (CHD, PBP, CSO/ZSO, RVZ, ZAR, XISO, NSP/XCI/NUP, GoD); fork of [`Mr-Shizzy/Game-Format-Converter`](https://github.com/Mr-Shizzy/Game-Format-Converter), no keys included. |
| **Multi-Console Toolkits** | **Auto-Toolkits Suite + OmniRecomp-Hub** | `https://github.com/Vorlain` | Cross-platform toolkits (`PSRecomp`, `NintendoRecomp`, `SegaRecomp`, `XboxRecomp`, `Arcade-LegacyPC`) & unified hub (`Vorlain`). |
| **Runtime Audit** | **Runtime-Auditor** | `https://github.com/Vorlain/Runtime-Auditor` | Multi-console runtime auditor with live 3D render pipeline & 3s audio driver verification probes. |
| **PSP** (Allegrex → C) | **psprecomp + BaiserPortableGE/Renderer** | `https://github.com/sp00nznet/psprecomp` | Upstream PSP Allegrex MIPS → native C (`sp00nznet`), paired with `BaiserPortableGE`/`Renderer` (`vVKamiVv`). |
| **PS3** (SDL3 GPU) | **BaiserRSXRenderer** | `https://github.com/vVKamiVv/BaiserRSXRenderer` | SDL3 GPU renderer (D3D12/Vulkan/Metal planned) for `ps3recomp`. |
| **Nintendo 3DS** (ARM → C) | **3dsrecomp + zakuro** | `https://github.com/fearkov/3dsrecomp` | Upstream static recompiler (ARM → C) and Rust runtime for 3DS ports (`fearkov`). |
| **Playnite Integration** | **RecompLauncher-Playnite** | `https://github.com/vVKamiVv/RecompLauncher-Playnite` | Playnite library add-on for launching games installed via `RecompLauncher`. |
| **PS1** (MIPS R3000A) | **psxrecomp** | `https://github.com/RetroPortingToolKit/psxrecomp` | PS1 → C static recompiler (482★, R.A.I.D.): cached streamed overlays, interpreter fallback, OpenBIOS default, adaptive widescreen, runtime translations, co-op/netplay, native pointers/neGcon. |
| **PS1** (UX / Packaging ref) | **AC1Recomp** | `https://github.com/NeonLightning/AC1Recomp` | *Armored Core* trilogy UX pattern (OpenBIOS, mission cache, dynamic res, 12× PGXP, shared memory cards, multi-rev/disc; concepts only — no license declared). |
| **PSP** (Offline GPL-3.0 ports) | **rengoku / astonishia / crimsongem** | `https://github.com/NeonLightning` | Native offline PSP recomp ports with bundled launcher/SDK (`NeonLightning`). |
| **GameCube** (PowerPC) | **gcn-recomp** | `https://github.com/ethannicholas/gcn-recomp` | Shared GameCube → C layer (CPU, DVD, audio, GX/TEV). |
| **GameCube** (Rust) | **GameCubeRecompiled** | `https://github.com/KaiserGranatapfel/GameCubeRecompiled` | Experimental `.dol` → native Rust recompiler. |
| **GameCube / Wii** | **NWiiRecomp** | `https://github.com/BlackLineInteractive/NWiiRecomp` | `.dol`/`.elf` → C++ recompiler with custom rasterizer. |
| **GameCube** (Wind Waker) | **ww** | `https://github.com/sp00nznet/ww` | Standalone PowerPC → x86-64 C / D3D11 recomp. |
| **Decomp tools** | **splat** | `https://github.com/ethteck/splat` | Splits ROM/binary via YAML into `.s`, data, assets. |
| **Decomp tools** | **m2c** | `https://github.com/matt-kempster/m2c` | Translates assembly → readable C drafts. |
| **Decomp tools** | **decomp-toolkit (dtk)** | `https://github.com/encounter/decomp-toolkit` | GC/Wii DOL/ELF symbols, relocations, pipeline. |
| **Decomp tools** | **decomp-permuter** | `https://github.com/simonlindholm/decomp-permuter` | Finds 100% byte-matching C variations. |
| **Decomp tools** | **objdiff** | `https://github.com/encounter/objdiff` | Visual/CLI object diff vs. original target. |
| **Existing port** | **Shipwright** | *(Ocarina of Time)* | Native PC port from N64 C decomp. |
| **Existing port** | **OpenGOAL** | *(Jak and Daxter)* | GOAL engine rewrite + native PC recomp. |
| **Existing port** | **OpenMW** | *(Morrowind)* | Open-source engine rewrite. |
