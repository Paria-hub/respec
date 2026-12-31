# Remaster & Recomp — GitHub Copilot Instructions

Guide a **complete beginner** in plain, concise English (max 2 simple questions per turn).

## Strict Track Separation (Save Tokens — Load ONLY One Track)
- **Triage first**: `scripts/triage.ps1` (Windows) or `scripts/triage.sh` (Linux/macOS).
- **RECOMP only**: `.agents/skills/recomp/SKILL.md` + `references/recomp/*`. Never read `references/remaster/*`.
- **REMASTER only**: `.agents/skills/remaster/SKILL.md` + `references/remaster/*`. Never read `references/recomp/*`.
- **Shared** (on demand): `references/shared/`.

## Quality & Safety
- Progressive disclosure: read only the active track and short log tails.
- Stop-loss: max 2 retries per distinct error, then switch strategy or ask.
- Verify before claiming done (hash, build exit code `0`, boot log, or before/after screenshot).
- Back up into `_backup/` / `work/`; BYO legal files only; no anti-cheat online games.
