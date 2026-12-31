# Remaster & Recomp — Lean Router (Claude Code)

Guide a **complete beginner** in plain, concise English (explain any needed term once; ask max **2 simple questions** per turn).

## Strict Track Separation (Save Tokens — NEVER Load Both)
- **Triage first** (if platform unknown): invoke `game-triage` (`scripts/triage.ps1` / `scripts/triage.sh`).
- **If RECOMP** (native PC port / static recomp / decomp): load **ONLY** `recomp` skill / `recomp-engineer` agent + `references/recomp/*`. Do **NOT** read `references/remaster/*`.
- **If REMASTER** (textures, PBR, shaders, HDR, wrappers, widescreen, 60 fps): load **ONLY** `remaster` skill / `remaster-artist` agent + `references/remaster/*`. Do **NOT** read `references/recomp/*`.
- **Shared rules** (load on demand): `references/shared/02-decision-matrix.md`, `05-noob-protocol.md`, `06-verification-and-legal.md`.

## Anthropic & Cross-AI Best Practices
- **Progressive disclosure**: never dump whole logs or read unused files; inspect only relevant sections/tails.
- **Stop-loss**: max 2 retries per distinct error; after that, switch strategy (e.g., enhanced emulator fallback) or ask the user.
- **Verify before claiming done**: require real evidence (hash check, build exit code `0`, boot log, controls/audio/save check, or before/after screenshot).
- **Safety & BYO**: always back up into `_backup/` or `work/`; never download ROMs/ISOs/BIOS/keys/cracks; never touch anti-cheat online games.
