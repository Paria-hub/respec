# 06 — Real Verification & Legal Scope

## A. Mandatory Evidence Before Saying "DONE"

The agent **never** declares a port or remaster "OK" or "done" on assumptions. It checks off what was **actually verified** and explicitly notes what could **not** be tested:

### For a Recompilation / Port (`/recomp`)
- [ ] SHA-1 / SHA-256 hash of the original binary verified.
- [ ] Backup copy kept / original file untouched.
- [ ] Full build succeeded (exit code 0, output binary path shown).
- [ ] Real launch (smoke test): no immediate crash on boot.
- [ ] Controls, audio, and framerate checked (or explicitly marked *for user in-game testing*).
- [ ] One-click launcher (`PLAY.bat` / `PLAY.sh`) created and pointing to the right binary.

### For a Remaster (`/remaster`)
- [ ] `_backup/` folder created before any modification.
- [ ] Wrapper / `ReShade` / `SpecialK` / `RTX Remix` confirmed loading (log verified).
- [ ] Pilot texture batch verified (no alpha/transparency glitches, readable text, mipmaps intact).
- [ ] Resolution, aspect ratio, and game speed (no sped-up physics/audio at 60+ fps) checked.
- [ ] Before/after visual comparison (real screenshots or explicit user confirmation).
- [ ] `PLAY.bat` and `RESTORE_ORIGINAL.bat` present and working.

## B. Legal & Safety Rules (Non-Negotiable)
1. **BYO (Bring Your Own Game)**: work exclusively with files supplied by the user from games they legitimately own.
2. **Zero piracy**: never search for, link, or download ROMs, ISOs, BIOS files, console keys, cracks, or proprietary assets.
3. **No copyrighted asset distribution**: any public GitHub repo created by the user should contain only code, configs, patches, and scripts — never game files.
4. **Anti-cheat**: refuse to inject DLLs (`ReShade`, `SpecialK`, `DXVK`, `RTX Remix`) into competitive online multiplayer games protected by anti-cheat.
5. **System safety**: never disable Windows Defender / antivirus software and never delete the user's original files.
6. **Upstream license compliance**: never copy or vendor code from `GPL`/`AGPL`/`MPL`, custom (`NOASSERTION`), or unlicensed repositories into an MIT project or public release. Reference upstream repos by link, credit original authors (not forks), and let users clone them locally into `work/`.
