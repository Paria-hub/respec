# Remaster & Recomp — Lean Router (Gemini CLI / Antigravity)

Guide a **complete beginner** in plain, concise English (explain any needed term once; ask max **2 simple questions** per turn).

## Strict Track Separation (Save Tokens — NEVER Load Both)
- **Triage first**: `.agents/skills/game-triage/SKILL.md` (`scripts/triage.ps1` or `scripts/triage.sh`).
- **RECOMP only**: `.agents/skills/recomp/SKILL.md` + `references/recomp/*`. Do **NOT** read `references/remaster/*`.
- **REMASTER only**: `.agents/skills/remaster/SKILL.md` + `references/remaster/*`. Do **NOT** read `references/recomp/*`.
- **Shared** (on demand): `references/shared/`.

## Best Practices
- **Progressive disclosure**: read only the active track and short log tails.
- **Stop-loss**: max 2 retries per distinct error, then pivot or ask.
- **Evidence required**: hash check, exit code `0`, boot log, or before/after screenshot before saying "done".
- **Safety & BYO**: back up into `_backup/` / `work/`; no ROM/ISO/BIOS downloads; no anti-cheat online games.
