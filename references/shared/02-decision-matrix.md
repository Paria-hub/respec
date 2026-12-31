# 02 — Decision Matrix (Which Method for My Game?)

The agent uses this tree to pick **the simplest, safest, and most faithful** approach.

## Step 0: Does an open-source port / remaster already exist?
- **YES** (e.g., *Ocarina of Time* → `Shipwright` / `Zelda64Recomp`, *Majora's Mask* → `Zelda64Recomp`, *Super Mario 64* → `Render96`, *Jak and Daxter* → `OpenGOAL`, *Morrowind* → `OpenMW`, *Sonic Unleashed X360* → `UnleashedRecomp`):
  → **Always use the existing project** and guide the user through supplying their legal files and enabling HD / widescreen / 60 fps options. **Difficulty: Easy.**
- **NO** → Use the table below.

## Table by Platform / Format

| Format / Platform | Best Method | Primary Tools | Realistic Difficulty |
| :--- | :--- | :--- | :--- |
| **N64** (`.z64`, `.n64`, `.v64`) | Static recompilation | `N64Recomp` + `RT64` | Medium (easier if a config exists) |
| **PS1** (`.bin/.cue`, `.chd`, `.iso`) | Static recomp (beta) or enhanced emulator | `psxrecomp` (or fallback: DuckStation + PGXP + HD packs) | Medium to Hard |
| **PS2** (`.iso`, `.elf`) | Static recompilation | `PS2Recomp` (`ps2xAnalyzer` → `ps2xRecomp` → `ps2xRuntime`) | Hard (stubs/patches needed) |
| **GameCube / Wii** (`.dol`, `.elf`, `.iso`, `.rvz`) | Static recomp or decomp | `gcn-recomp`, `NWiiRecomp`, `GameCubeRecompiled`, `dtk` | Hard |
| **Xbox 360** (`.xex`) | Static recompilation | `XenonRecomp` | Very hard (best for targeted games or major projects) |
| **Legacy PC (Glide / DX1–DX7)** | Wrapper + AI Upscale + ReShade | `dgVoodoo2` + `chaiNNer`/`Upscayl` + `ReShade` | Easy to Medium |
| **PC DX8 / DX9 (fixed-function)** | PBR / Path Tracing **or** Wrapper | `RTX Remix` (if compatible) or `DXVK` + `SpecialK` + `ReShade` | Medium |
| **PC DX9 (shaders) / DX10 / DX11** | Stability + HDR + Upscale + Shaders | `DXVK` (optional) + `SpecialK` + `chaiNNer` + `ReShade` | Easy to Medium |
| **2D / Pixel Art** | Crisp preservation (no blurry AI!) | Integer scaling / nearest-neighbor / optional `xBRZ` + subtle CRT `ReShade` | Easy |

## Honesty Rule for Beginners
If the user asks to statically recompile a PS2, GameCube, or Xbox 360 game from scratch **with no existing config**, say so clearly:
> *"This kind of recompilation is a real engineering project (often days or weeks of fixing stubs and testing). I can start the analysis and buildable base with you, or set up a much faster alternative (graphics remaster / HD 60 fps emulator config). Which would you prefer?"*
