# Respec

**Remaster or recompile your legally owned games — even as a complete beginner.**  
Respec is a lean, token-saving agent kit built on top of the most well-known open-source game recompilation and remastering pipelines on GitHub. It works natively with **Claude Code**, **Codex**, **Gemini CLI**, **Antigravity**, **Cursor**, **Windsurf**, **GitHub Copilot**, and **in symbiosis with [Freebuff](https://github.com/CodebuffAI/freebuff)**.

> *"I don't know how to remaster or recompile — I'm a beginner, and Respec handles the pipeline without burning tokens on the wrong track."*

---

## Respec × Freebuff Symbiosis

[Freebuff](https://github.com/CodebuffAI/freebuff) is a free, ad-funded AI coding agent (`npm install -g freebuff` — no API key or credit card required). **Respec** gives Freebuff (or any other AI coding agent) the exact specialized blueprints, strict context separation, and compact JSON tools it lacks out of the box:

| Role | What it provides |
| :--- | :--- |
| **Freebuff** *(or Claude Code / Codex / Cursor)* | Runs commands, edits files, iterates on code (free unlimited on Freebuff) |
| **Respec** | Strict `--mode recomp` vs `--mode remaster` separation (**0 cross-track leaks**), lean routers, compact JSON outputs (`oracle-diff.py`, `frame-check.py`, `hash-lookup.py`), bounded auto-loop (`auto-loop.ps1` / `.sh`), SDK stub recipes, `_backup/` rollback, and BYO legal guardrails |

**Quickest free setup:**
```bash
npm install -g freebuff
git clone https://github.com/Paria-hub/respec.git
cd respec
freebuff
```
Freebuff automatically reads [AGENTS.md](AGENTS.md) and the markdown-only skills under `.agents/skills/` (no executable JS/TS agent files, so no trust prompt is needed).

### Optional Trilogy: Respec × Promptcade × QA Red Team
Respec focuses on console internals and stays lean by default. For full PC ports, it pairs cleanly with two companion kits:

| Companion | Optional role (load only when needed) |
| :--- | :--- |
| **[Promptcade](https://github.com/Paria-hub/promptcade)** | Frames PC polish goals (rendering, HUD/UI, accessibility, online play, architecture/docs) and enforces 100% free tools + credits. |
| **[QA Red Team](https://github.com/Paria-hub/qa-red-team-agent)** | Independent adversarial judge after `auto-loop` / `frame-check` / `oracle-diff`: regression matrix, bug memory, locked features, and evidence-based **GO / RÉSERVE / NO-GO** verdict. |

---

## Install into Any Game Project (Zero Wasted Tokens)

Use `--mode recomp` or `--mode remaster` so your AI **only** loads the track you need:

```bash
# RECOMP ONLY (native PC port / static recomp / decomp)
node install.js "/path/to/my-recomp" --mode recomp --freebuff
node install.js "/path/to/my-recomp" --mode recomp --claude

# REMASTER ONLY (textures, PBR, shaders, HDR, wrappers, widescreen, 60 fps)
node install.js "/path/to/my-remaster" --mode remaster --freebuff
node install.js "/path/to/my-remaster" --mode remaster --claude

# Both tracks + all AI tool configs
node install.js "/path/to/my-project" --mode both --all
```

Available flags: `--freebuff`, `--claude`, `--codex`, `--cursor`, `--windsurf`, `--gemini`, `--copilot`, `--all`, `--force` (overwrites existing files in the target folder; by default existing files are kept).

---

## Required Tools (One-Command Setup)

| Tool | Needed for | Track |
| :--- | :--- | :--- |
| **Git** | Clone recomp repos & auto-checkpoints | Both |
| **Node.js** | Run `install.js` (zero dependencies) | Both |
| **Python 3** (+ **Pillow**) | `oracle-diff.py`, `frame-check.py`, `hash-lookup.py`, `splat`, `m2c` | Recomp |
| **CMake** | Configure C/C++ recompilation builds | Recomp |
| **Ninja** | Fast C/C++ build runner | Recomp |
| **Clang / LLVM** | Compile C/C++ static recompilations | Recomp |
| **Rust / Cargo** | Rust recomps (e.g., `GameCubeRecompiled`) | Recomp (optional) |
| **.NET** | Optional helper tools / Windows ecosystem | Optional |

### Windows (check or auto-install via `winget`)
```powershell
# Check what is installed
powershell -ExecutionPolicy Bypass -File .\scripts\recomp\check-toolchain.ps1

# Auto-install missing core tools via winget
powershell -ExecutionPolicy Bypass -File .\scripts\recomp\check-toolchain.ps1 -Install
```
*(Open a new terminal after installing so Windows refreshes your `PATH`.)*

### Linux / macOS / Steam Deck
```bash
chmod +x ./scripts/recomp/check-toolchain.sh
./scripts/recomp/check-toolchain.sh
```

---

## Supported AI Tools

| Tool | Config Files Used |
| :--- | :--- |
| **Freebuff** ([CodebuffAI/freebuff](https://github.com/CodebuffAI/freebuff)) | `AGENTS.md`, `.agents/skills/` |
| **Claude Code** | `CLAUDE.md`, `.claude/agents/`, `.claude/skills/` |
| **OpenAI Codex CLI** | `AGENTS.md`, `.codex/agents/remaster-recomp.toml` |
| **Gemini CLI / Antigravity** | `GEMINI.md`, `.agents/skills/` |
| **Cursor IDE** | `.cursor/rules/remaster-recomp.mdc` |
| **Windsurf IDE** | `.windsurfrules` |
| **GitHub Copilot** | `.github/copilot-instructions.md` |
| **Aider / OpenCode / Amp / Jules** | `AGENTS.md` |
| **Web Chats** (Claude.ai, ChatGPT, Gemini, DeepSeek) | `PROMPT_CLAUDE_WEB.md` + `references/` |

---

## Project Structure

```text
respec/
├── AGENTS.md                        # Lean router (Freebuff, Codex, Aider, OpenCode)
├── CLAUDE.md                        # Lean router (Claude Code)
├── GEMINI.md                        # Lean router (Gemini CLI / Antigravity)
├── PROMPT_CLAUDE_WEB.md             # System prompt for web chats
├── .windsurfrules                   # Rules for Windsurf IDE
├── install.js                       # Zero-dependency installer (--mode recomp|remaster|both)
├── CONTRIBUTING.md                  # Contribution rules (recipes, isolation, BYO)
├── LICENSE                          # MIT
├── .agents/skills/                  # Markdown-only skills (Freebuff / Gemini / Antigravity)
├── .claude/                         # Claude Code agents, skills & settings
├── .codex/agents/                   # OpenAI Codex CLI subagent TOML
├── .cursor/rules/                   # Cursor IDE rule (.mdc)
├── .github/
│   ├── copilot-instructions.md      # GitHub Copilot instructions
│   └── workflows/checks.yml         # CI: JSON, JS, Python, Bash & mode-isolation checks
├── references/
│   ├── shared/                      # Decision matrix, beginner UX, verification & legal
│   ├── recomp/                      # Recomp catalog, pipeline, auto-loop, SDK stub recipes
│   └── remaster/                    # Remaster catalog & pipeline
└── scripts/
    ├── triage.ps1 / triage.sh       # Read-only game diagnostic (Win / Linux / macOS)
    ├── auto-loop.ps1 / auto-loop.sh # Closed-loop Build -> Boot -> Log -> Revert harness
    ├── recomp/                      # apply-recomp.py, oracle-diff.py, frame-check.py, hash-lookup.py, capture-frames.ps1, patch-adapter.ps1, check-toolchain.ps1/.sh
    └── remaster/                    # backup-and-rollback.ps1/.sh, pilot-batch.ps1/.sh, presets/faithful-remaster.ini
```

## Credits & Acknowledgements

Respec contains **no copied code** from the repositories below; its catalog, recipes, glossary, and design patterns reference these upstream open-source projects (licenses verified via GitHub API — check each repo's `LICENSE` file for full terms):

| Author | Repository | License |
| :--- | :--- | :--- |
| **[sp00nznet](https://github.com/sp00nznet)** | [`ps3recomp`](https://github.com/sp00nznet/ps3recomp), [`psprecomp`](https://github.com/sp00nznet/psprecomp), [`psnr`](https://github.com/sp00nznet/psnr) | `MIT` |
| **[undecuple](https://github.com/undecuple)** | [`loom`](https://github.com/undecuple/loom), [`ps3rc-feed`](https://github.com/undecuple/ps3rc-feed), [`project-pyrrhus`](https://github.com/undecuple/project-pyrrhus), [`project-helghast`](https://github.com/undecuple/project-helghast), [`qwarks-awakening`](https://github.com/undecuple/qwarks-awakening), [`paatii-neko`](https://github.com/undecuple/paatii-neko), [`doormaster`](https://github.com/undecuple/doormaster) | `MIT` |
| **[undecuple](https://github.com/undecuple)** | [`spindle`](https://github.com/undecuple/spindle) | `GPL-3.0` |
| **[undecuple](https://github.com/undecuple)** | [`open-net`](https://github.com/undecuple/open-net) *(builds on `sp00nznet/psnr`)* | `AGPL-3.0` |
| **[monscriser](https://github.com/monscriser/HydroThunderPORT)** | `HydroThunderPORT` | Custom / see `LICENSE` (`NOASSERTION`) |
| **[jeremybris](https://github.com/jeremybris/enter-the-matrix-recomp)** | `enter-the-matrix-recomp` | `MIT` |
| **[elripalda](https://github.com/elripalda)** | [`RecompLauncher`](https://github.com/elripalda/RecompLauncher) | `GPL-3.0` |
| **[elripalda](https://github.com/elripalda)** | [`RecompAchievements`](https://github.com/elripalda/RecompAchievements) | Custom / see `LICENSE` (`NOASSERTION`) |
| **[TheBozos](https://github.com/TheBozos/TMB_Recomp)** | `TMB_Recomp` & `BozoEngine` | Custom / see `LICENSE` (`NOASSERTION`) |
| **[TideGear](https://github.com/TideGear/OpenNighthawk)** | `OpenNighthawk` | `GPL-3.0` |
| **[fearkov](https://github.com/fearkov/3dsrecomp)** | [`3dsrecomp`](https://github.com/fearkov/3dsrecomp), [`zakuro`](https://github.com/fearkov/zakuro) | `MIT` |
| **[Mr-Shizzy](https://github.com/Mr-Shizzy/Game-Format-Converter)** | `Game-Format-Converter` *(original)* | `GPL-3.0` |
| **[Xarishark](https://github.com/Xarishark)** | [`Game-Format-Converter-Enhanced`](https://github.com/Xarishark/Game-Format-Converter-Enhanced) *(fork of `Mr-Shizzy/Game-Format-Converter`)* | `GPL-3.0` |
| **[Vorlain](https://github.com/Vorlain)** | [`PSRecomp-AutoToolkits`](https://github.com/Vorlain/PSRecomp-AutoToolkits), [`Runtime-Auditor`](https://github.com/Vorlain/Runtime-Auditor) | `MIT` |
| **[Vorlain](https://github.com/Vorlain)** | [`OmniRecomp-Hub`](https://github.com/Vorlain/OmniRecomp-Hub) | None declared |
| **[vVKamiVv (TruEKami)](https://github.com/vVKamiVv)** | [`BaiserPortableGE`](https://github.com/vVKamiVv/BaiserPortableGE), [`BaiserPortableRenderer`](https://github.com/vVKamiVv/BaiserPortableRenderer), [`BaiserRSXRenderer`](https://github.com/vVKamiVv/BaiserRSXRenderer) | `MPL-2.0` |
| **[vVKamiVv (TruEKami)](https://github.com/vVKamiVv)** | [`RecompLauncher-Playnite`](https://github.com/vVKamiVv/RecompLauncher-Playnite) | `GPL-3.0` |
| **[NeonLightning](https://github.com/NeonLightning)** | [`AC1Recomp`](https://github.com/NeonLightning/AC1Recomp) *(UX patterns only)* | None declared |
| **[NeonLightning](https://github.com/NeonLightning)** | [`rengoku`](https://github.com/NeonLightning/rengoku), [`astonishia`](https://github.com/NeonLightning/astonishia), [`crimsongem`](https://github.com/NeonLightning/crimsongem) | `GPL-3.0` |
| **[RetroPortingToolKit / mstan](https://github.com/RetroPortingToolKit)** | [`recomp-ui`](https://github.com/RetroPortingToolKit/recomp-ui) | `MIT` |
| **[RetroPortingToolKit / mstan](https://github.com/RetroPortingToolKit/psxrecomp)** | `psxrecomp` | Custom / see `LICENSE` (`NOASSERTION`) |
| **[Tsamiuy](https://github.com/Tsamiuy/jsp-vs-ex)** | `jsp-vs-ex` *(GekkoNet rollback netcode & snapshot ring buffer reference)* | `MIT` |

## Legal Scope (BYO)

Respec **never provides, downloads, or links** copyrighted ROMs, ISOs, BIOS files, console keys, cracks, or proprietary assets. Always use your own files dumped from games you legitimately own. `.gitignore` blocks common ROM/ISO/BIOS extensions, `work/`, `_backup/`, and logs by default.
