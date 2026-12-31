# Xbox 360 Xenon SDK Stub Recipe

Target: `XenonRecomp` (PowerPC Xenon → x86-64 / C++).

## Priority Stub Groups (Boot Order)
1. **Kernel / Threading (`xboxkrnl`)** — TLS, critical sections, events, worker threads, heap allocation, virtual memory commit.
2. **`XAM` (system services)** — user sign-in status, locale, storage mount, content enumeration (return offline single-player defaults).
3. **File I/O** — map `game:\` paths directly to the extracted legal folder inside `work/`.
4. **Input & Audio** — map `XInput` directly to PC XInput; stub `XAudio2` / `XMA` decode to silence first if audio blocks boot.
5. **Graphics (D3D9 / Xenon shaders)** — translate shaders and render states once CPU boot reaches frame presentation.

## Common Middleware
- **Unreal Engine 2 / 3** — look for shared package loaders, Havok physics, and Bink video (stub FMVs cleanly during boot triage).

## Smart Fallback (if blocked past retry cap)
Configure **Xenia** (Canary if needed) with resolution scaling, FPS patches where safe, and clean controller mapping.
