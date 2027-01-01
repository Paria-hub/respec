# 07 — Autonomous Self-Healing Loop ("Make It Feel Like Magic")

Manual recomp debugging is slow because a human runs a build, launches the game, reads a crash, finds the missing stub, edits a TOML/C++ file, and repeats. This architecture turns that cycle into a **closed, self-healing loop** that an AI agent (`Claude Code`, `Freebuff`, `Codex`, `Gemini CLI`, etc.) can drive automatically.

## The 5 Building Blocks

### 1. Closed-Loop Runner (`scripts/auto-loop.ps1`)
```text
Build → Pass? ──No──▶ Extract compiler errors → AI patches code/TOML ─┐
   │ Yes                                                              │
   ▼                                                                  │
Boot (15s timeout) → Crash/Exit? ──Yes──▶ Capture stderr/log ─────────┘
   │ Alive at timeout (or clean exit)
   ▼
Checkpoint + Visual Check (title screen / non-black frame)
```
The runner enforces a hard `-MaxIterations` cap so it never burns tokens or loops forever. It outputs structured `state.json` + logs on every pass so any agent can read the exact failure instead of guessing.

### 2. Golden Oracle (`scripts/recomp/oracle-diff.py`)
Compare the recompiled executable against a headless reference emulator (`PCSX2`, `Dolphin`, `Xenia`, `DuckStation`):
```powershell
python .\scripts\recomp\oracle-diff.py .\work\oracle.jsonl .\work\recomp.jsonl
```
Returns **only** the exact first diverging step, function address, and differing fields (JSON), keeping AI token usage tiny.

### 3. Visual Frame Verification (`scripts/recomp/frame-check.py`)
Capture frames at fixed timestamps (`t=5s`, `t=10s`, `t=15s`) and run:
```powershell
python .\scripts\recomp\frame-check.py frame_5s.png frame_10s.png frame_15s.png
```
Detects **frozen frames** (zero deps via SHA-256) and **black screens / solid-color crashes** (when Pillow is installed).
For deeper runtime verification (inspired by `Vorlain/Runtime-Auditor`), pair frame checks with a **live 3D render pipeline check** and a **3-second audio driver probe** before marking a port playable.

### 4. Shared SDK & Engine Stub Recipes (`references/recomp/recipes/`)
Load **only** the matching console recipe:
- `ps2-sony-sdk.md` (`libkernel`, `libcdvd`, `libpad`, `libgs`, `libdma`, RenderWare)
- `gc-wii-nintendo-sdk.md` (`OS`, `DVD`, `GX`, `PAD`, `AI`, `VI`, `CARD`)
- `x360-xenon-sdk.md` (kernel threads, `XAM`, `XAudio2`, `XInput`, Unreal 2/3)

### 5. Git Checkpoints + Auto-Revert + Smart Fallback
- Pass `-GitCheckpoint` to `scripts/auto-loop.ps1` to auto-commit milestones (`BOOT_TIMEOUT_ALIVE` / `BOOT_EXITED_CLEAN`).
- Pass `-RevertOnRegress` to automatically roll back if a subsequent iteration breaks the build.
- When `-MaxIterations` is reached, `state.json` emits `status: "FALLBACK_RECOMMENDED"` so the agent offers the playable emulator HD fallback (`PCSX2` / `Dolphin` / `Xenia`).

## Example Usage (`scripts/auto-loop.ps1`)

```powershell
# Basic build + 15s boot smoke test (no auto-patch hook)
powershell -ExecutionPolicy Bypass -File .\scripts\auto-loop.ps1 `
  -WorkDir ".\work\my_game" `
  -BuildCommand "cmake --build build --config Release" `
  -RunCommand ".\build\Release\my_game.exe" `
  -TimeoutSeconds 15 `
  -MaxIterations 5

# Optional: wire an agent CLI as -PatchCommand to close the loop automatically
# The script sets $env:RR_STATE_JSON to the latest state.json path before calling it.
```

## Honest Limit
The loop dramatically cuts manual toil, **but** it still depends on real ground truth (compilers, logs, emulator traces, screenshots). Always verify the final playable result per `references/shared/06-verification-and-legal.md`.
