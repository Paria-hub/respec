# Remaster & Recomp Agent (Claude)

A turnkey Claude agent for **remastering** and **recompiling** video games, modeled on the most well-known open-source GitHub pipelines (`N64Recomp`, `Zelda64Recomp`, `RT64`, `XenonRecomp`, `UnleashedRecomp`, `PS2Recomp`, `psxrecomp`, `gcn-recomp`, `Shipwright`, `OpenGOAL`, `OpenMW`, `Render96`, `RTX Remix`, `ReShade`, `SpecialK`, `DXVK`, `dgVoodoo2`, `chaiNNer`, `Upscayl`).

> **Core idea**: *"I don't know how to remaster or recompile — I'm a complete beginner, and the agent handles the technical work step by step using my own legal game files."*

---

## Supported AI Tools

| Tool | Config Files Used |
| :--- | :--- |
| **Claude Code** | `CLAUDE.md`, `.claude/agents/`, `.claude/skills/` |
| **Freebuff** ([CodebuffAI/freebuff](https://github.com/CodebuffAI/freebuff)) | `AGENTS.md`, `.agents/skills/` |
| **OpenAI Codex CLI** | `AGENTS.md`, `.codex/agents/remaster-recomp.toml` |
| **Gemini CLI / Antigravity** | `GEMINI.md`, `.agents/skills/` |
| **Cursor IDE** | `.cursor/rules/remaster-recomp.mdc` |
| **Windsurf IDE** | `.windsurfrules` |
| **GitHub Copilot** | `.github/copilot-instructions.md` |
| **Aider / OpenCode / Amp / Jules** | `AGENTS.md` |
| **Web Chats** (Claude.ai, ChatGPT, Gemini, DeepSeek) | `PROMPT_CLAUDE_WEB.md` + `references/` |

## Install into Any Game Project (Zero Wasted Tokens)

Use `--mode recomp` or `--mode remaster` so your AI only sees the track you actually need:

```powershell
# RECOMP ONLY (native PC port / static recomp / decomp)
node install.js "C:\path\to\my-recomp" --mode recomp --claude

# REMASTER ONLY (textures, PBR, shaders, HDR, wrappers, widescreen, 60 fps)
node install.js "C:\path\to\my-remaster" --mode remaster --freebuff

# Everything (all AI tools + both tracks)
node install.js "C:\path\to\my-project" --mode both --all
```

Flags: `--claude`, `--freebuff`, `--codex`, `--cursor`, `--windsurf`, `--gemini`, `--copilot`, `--all`.

## Quick Start

### Option A — Claude Code (recommended: the agent runs commands directly)
1. Open this folder in Claude Code (or run `node install.js <folder> --claude`).
2. Tell Claude:
   - `I want to remaster / recompile my game: <path to folder or file>. I'm a beginner, handle everything.`
   - Or run the skills directly:
     - `/game-triage` — inspects your game and picks the best GitHub method.
     - `/recomp` — runs the static recompilation / native PC port pipeline.
     - `/remaster` — runs the visual, audio, PBR, and QoL remaster pipeline.

### Option B — Any Web Chat (Claude.ai / ChatGPT / Gemini / DeepSeek)
1. Create a new Project / Custom GPT / Gem.
2. Paste [PROMPT_CLAUDE_WEB.md](PROMPT_CLAUDE_WEB.md) into the System Instructions.
3. Upload all files from `references/` to the Project Knowledge.

### Option C — Freebuff (free, ad-funded unlimited CLI / Desktop)
Runs the same agent using [CodebuffAI/freebuff](https://github.com/CodebuffAI/freebuff) (no API key or credit card required):
```bash
npm install -g freebuff
cd remaster-recomp-agent
freebuff
```
Freebuff automatically reads [AGENTS.md](AGENTS.md) and the markdown-only skills under `.agents/skills/` (no executable agent JS/TS files, so no extra trust prompt is needed).

---

## Structure

```text
remaster-recomp-agent/
├── AGENTS.md                        # Universal rules (Freebuff, Codex, Aider, OpenCode)
├── CLAUDE.md                        # Project memory & rules for Claude Code
├── GEMINI.md                        # Project rules for Gemini CLI / Antigravity
├── PROMPT_CLAUDE_WEB.md             # Ready-to-paste prompt for web chats
├── .windsurfrules                   # Rules for Windsurf IDE
├── install.js                       # Zero-dependency multi-tool installer
├── README.md                        # This guide
├── .agents/skills/                  # Markdown-only skills (Freebuff / Gemini / Antigravity)
├── .claude/                         # Claude Code agents, skills & settings
├── .codex/agents/                   # OpenAI Codex CLI subagent TOML
├── .cursor/rules/                   # Cursor IDE rule (.mdc)
├── .github/copilot-instructions.md  # GitHub Copilot instructions
├── references/
│   ├── shared/                      # Decision matrix, beginner UX, legal/verification
│   ├── recomp/                      # Recomp catalog, pipeline, auto-loop, SDK recipes
│   └── remaster/                    # Remaster catalog & pipeline
└── scripts/
    ├── triage.ps1 / triage.sh       # Read-only game diagnostic (Win / Linux / macOS)
    ├── auto-loop.ps1                # Closed-loop Build -> Boot -> Log -> Revert harness
    ├── recomp/                      # oracle-diff.py, frame-check.py, capture-frames.ps1, patch-adapter.ps1, check-toolchain.ps1
    └── remaster/                    # backup-and-rollback.ps1, pilot-batch.ps1, presets/faithful-remaster.ini
```

## Built-in Diagnostic Tool

Windows (PowerShell):
```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\triage.ps1 -Path "C:\path\to\my_game"
```

Linux / macOS / Steam Deck (Bash):
```bash
chmod +x ./scripts/triage.sh
./scripts/triage.sh "/path/to/my_game"
```

This script is **100% read-only**: it detects game formats (N64 ROM, ISO/BIN/CUE, DOL/ELF, XEX, Windows EXE + likely graphics API), computes SHA-256 (to confirm exact region/revision), and lists already-installed tools (`git`, `cmake`, `ninja`, `clang`, `python`, `cargo`, `dotnet`, `node`).

## Legal Scope

This agent **never provides, downloads, or redistributes** copyrighted ROMs, ISOs, BIOS files, console keys, or proprietary assets. You must supply your own files dumped from games you legitimately own.
