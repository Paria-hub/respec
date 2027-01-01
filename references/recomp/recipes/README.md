# Shared SDK & Engine Stub Recipes (RECOMP track)

Don't re-discover the same console SDK stubs for every game. Load **only** the recipe matching the target console:

- **PS2** (`PS2Recomp`): `ps2-sony-sdk.md`
- **PS3** (`ps3recomp` / `PSRecomp-AutoToolkits` / `Loom`): `ps3-cell-sdk.md`
- **GameCube / Wii** (`gcn-recomp` / `NWiiRecomp` / `GameCubeRecompiled`): `gc-wii-nintendo-sdk.md`
- **Xbox 360** (`XenonRecomp` / `ReXGlue`): `x360-xenon-sdk.md`

When a new game boots past an SDK/engine call, append only the **verified stub signature + return behavior** to the matching file so future games reuse it immediately.
