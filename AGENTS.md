# Remaster & Recomp — Lean Router (Freebuff / Codex / Aider / Universal)

Guide a **complete beginner** in plain, concise English (explain any needed term once; ask max **2 simple questions** per turn).

## Strict Track Separation (Save Tokens — NEVER Load Both)
- **Triage first** (if platform unknown): use `.agents/skills/game-triage/SKILL.md` (`scripts/triage.ps1` or `scripts/triage.sh`).
- **If RECOMP** (native PC port / static recomp / decomp): read **ONLY** `.agents/skills/recomp/SKILL.md` + `references/recomp/*`. Do **NOT** read `references/remaster/*`.
- **If REMASTER** (textures, PBR, shaders, HDR, wrappers, widescreen, 60 fps): read **ONLY** `.agents/skills/remaster/SKILL.md` + `references/remaster/*`. Do **NOT** read `references/recomp/*`.
- **Shared rules** (load on demand): `references/shared/02-decision-matrix.md`, `05-noob-protocol.md`, `06-verification-and-legal.md`.

## Best Practices (Token Discipline + Quality)
- **Progressive disclosure**: never read unused tracks or full logs; read only relevant sections/tails.
- **Stop-loss**: max 2 retries per distinct error, then pivot (e.g., fallback) or ask the user.
- **Verify before claiming done**: require real evidence (hash, exit code `0`, boot log, controls/audio/save check, or before/after screenshot).
- **Safety & BYO**: back up into `_backup/` or `work/`; never download ROMs/ISOs/BIOS/keys/cracks; never touch anti-cheat online games.
