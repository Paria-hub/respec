# 04 — Technical Pipelines: Visual, Audio & QoL Remastering

Goal: give an older game a **clean, modern, and faithful** presentation without breaking its art direction.

## A. Standard PC Remaster Pipeline (No Recompilation)

```text
_backup/ + "Before" baseline
   │  (1) Modern API wrapper: dgVoodoo2 (Glide/DX1-7) or DXVK (DX8-11 → Vulkan)
   ▼
(2) Stability & HDR: SpecialK (frame pacing, FPS cap, AutoHDR)
   │  (3) Asset remaster: pilot dump → chaiNNer / Upscayl → reinject (DDS/PNG + mipmaps + alpha)
   ▼
(4) Lighting & shaders: RTX Remix (if DX8/DX9 compatible) OR ReShade (clean preset)
   │  (5) Modern QoL: native resolution, 16:9 / 21:9, unstretched HUD, safe 60 fps, controller
   ▼
Before/after verification + PLAY.bat + RESTORE_ORIGINAL.bat
```

## B. When to Use Each Tool

- **`dgVoodoo2`**: late-'90s / early-2000s games (Glide, DirectDraw, DX1–DX7). Enables native resolution, anisotropic filtering, anti-aliasing, and ReShade hooking.
- **`DXVK`**: DX8 / DX9 / DX10 / DX11 games suffering stutters or bugs on modern GPUs. Translates to Vulkan and often stabilizes ReShade injection.
- **`RTX Remix`**: DX8 / DX9 fixed-function games. Enables **PBR** asset replacement (albedo, normal, roughness, metallic), modern lights, **path tracing**, and **DLSS**.
- **`SpecialK`**: rock-solid frame pacing, AutoHDR / native HDR, stutter fixes, and texture management.
- **`ReShade`**: subtle, faithful tuning:
  - Recommended: soft `SMAA` / `FXAA`, light `Ambient Occlusion` (if depth buffer works), mild gamma/contrast polish, gentle `CAS` sharpening (0.1–0.25).
  - Avoid: radioactive bloom, over-saturation, and harsh sharpening halos.
- **`chaiNNer`**: pro batch AI upscaling (node-based, fine ESRGAN model selection, separate alpha handling, normal map generation, DDS/mipmap export).
- **`Upscayl`**: fast, beginner-friendly AI upscaling for 2D backgrounds, pre-rendered scenes, UI, and smaller texture packs.

## C. Upscaling Rules by Art Style

| Game Style | Recommended Texture Approach | Strictly Avoid |
| :--- | :--- | :--- |
| **Pixel art / pure 2D** | Integer scaling, nearest-neighbor, or dedicated pixel-art model | Blurry AI smoothing / photoreal models |
| **Pre-rendered backgrounds (PS1/GC/PC)** | `Upscayl` / `chaiNNer` (faithful illustration model) + light denoise | Over-sharpening that destroys grain |
| **Stylized 3D (N64/PS2/GC)** | Clean 2x–4x upscale, 16x anisotropic filtering, perspective correction (`RT64` / `PGXP`) | Replacing stylized faces with mismatched photorealism |
| **Realistic 3D (DX8/DX9/PC)** | `chaiNNer` 4x + PBR (`normal` + `roughness` if `RTX Remix`) | Breaking the alpha channel or dropping mipmaps |

## D. The Pilot Batch Rule (Mandatory)
Before processing 5,000 textures:
1. Pick **10–20 varied textures** (a wall, a face, UI text, and a transparent texture like foliage).
2. Upscale them and verify **in-game**: no black borders on transparency, readable text, no shimmering (mipmaps!).
3. Confirm the model, then run the full batch.

## E. QoL Checklist
- Native monitor resolution.
- 16:9 / 21:9 aspect ratio without stretched image or UI.
- Stable framerate (30/60/120 depending on game physics — **verify animation and audio speed**).
- Clean audio (no clipping, balanced voice/music/SFX).
- Modern XInput controller + clean mouse/keyboard support.
