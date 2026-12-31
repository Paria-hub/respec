# GameCube / Wii Nintendo SDK Stub Recipe

Target: `gcn-recomp` / `NWiiRecomp` / `GameCubeRecompiled` / `decomp-toolkit`.

## Priority Stub Groups (Boot Order)
1. **`OS` (core init)** — `OSInit`, arenas (`OSSetArenaLo`/`Hi`), threads, interrupts, alarms, time ticks.
2. **`DVD` (disc I/O)** — redirect `DVDOpen` / `DVDReadPrio` to extracted legal disc files inside `work/`.
3. **`VI` & `GX` (video & TEV shaders)** — stub `VIWaitForRetrace` to avoid infinite wait loops; translate `GX` display lists and `TEV` stages to OpenGL/D3D/Vulkan.
4. **`PAD` / `WPAD` (input)** — return neutral controller state at boot; bind XInput / keyboard later.
5. **`AI` / `DSP` / `AX` (audio)** — stub DSP mail/ACK flags cleanly during boot triage so audio doesn't hang the main thread.
6. **`CARD` (saves)** — map memory card calls to a local `saves/` directory.

## Smart Fallback (if blocked past retry cap)
Configure **Dolphin** with high internal resolution, widescreen/HUD fixes, HD texture pack (`Load/Textures`), and optional `ReShade` / Vulkan backend.
