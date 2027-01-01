#!/usr/bin/env node
/**
 * Zero-dependency installer for Remaster & Recomp Agent.
 * Supports strict track separation (--mode recomp | remaster | both) so you
 * never load unused context or waste tokens.
 *
 * Keeps .agents/skills/ as the single source of truth and copies skills to
 * .claude/skills/ when installing for --claude.
 *
 * Usage:
 *   node install.js <target-folder> [--mode recomp|remaster|both] [--force] [--all | --claude --freebuff --codex --cursor --windsurf --gemini --copilot]
 */
'use strict';

const fs = require('fs');
const path = require('path');

const SRC = __dirname;
const args = process.argv.slice(2);

if (args.length === 0 || args.includes('-h') || args.includes('--help')) {
  console.log('Usage: node install.js <target-folder> [--mode recomp|remaster|both] [--force] [--all | --claude --freebuff --codex --cursor --windsurf --gemini --copilot]');
  process.exit(0);
}

const VALID_FLAGS = new Set([
  '--all',
  '--force',
  '--claude',
  '--freebuff',
  '--codex',
  '--cursor',
  '--windsurf',
  '--gemini',
  '--copilot',
]);

// Strict argument parsing: fail on missing --mode value or unknown --* flags
let mode = 'both';
let targetArg = null;
const flags = new Set();

for (let i = 0; i < args.length; i++) {
  const arg = args[i];
  if (arg === '--mode') {
    const val = args[i + 1];
    if (!val || val.startsWith('--')) {
      console.error('Error: --mode requires a value (recomp, remaster, or both).');
      process.exit(1);
    }
    mode = val.toLowerCase();
    if (!['recomp', 'remaster', 'both'].includes(mode)) {
      console.error(`Error: invalid --mode "${mode}". Use recomp, remaster, or both.`);
      process.exit(1);
    }
    i++;
  } else if (arg.startsWith('--')) {
    if (!VALID_FLAGS.has(arg)) {
      console.error(`Error: unknown flag "${arg}".`);
      process.exit(1);
    }
    flags.add(arg);
  } else if (targetArg === null) {
    targetArg = arg;
  } else {
    console.error(`Error: unexpected positional argument "${arg}".`);
    process.exit(1);
  }
}

if (!targetArg) {
  console.error('Error: missing <target-folder>.');
  process.exit(1);
}

const TARGET = path.resolve(targetArg);
const forceOverwrite = flags.has('--force');
const toolFlags = [...flags].filter((f) => f !== '--force');
const installAll = toolFlags.length === 0 || flags.has('--all');

// Strict track separation: only copy the selected track's references, skills, agents & scripts
const copies = [
  ['references/shared', 'references/shared'],
  ['scripts/triage.ps1', 'scripts/triage.ps1'],
  ['scripts/triage.sh', 'scripts/triage.sh'],
];

if (mode === 'recomp' || mode === 'both') {
  copies.push(['references/recomp', 'references/recomp']);
  copies.push(['scripts/auto-loop.ps1', 'scripts/auto-loop.ps1']);
  copies.push(['scripts/auto-loop.sh', 'scripts/auto-loop.sh']);
  copies.push(['scripts/recomp', 'scripts/recomp']);
}
if (mode === 'remaster' || mode === 'both') {
  copies.push(['references/remaster', 'references/remaster']);
  copies.push(['scripts/remaster', 'scripts/remaster']);
}

const addClaude = installAll || flags.has('--claude');
const addAgentsSkills = installAll || flags.has('--freebuff') || flags.has('--gemini') || flags.has('--codex') || flags.has('--cursor') || flags.has('--windsurf') || flags.has('--copilot');

if (addClaude) {
  copies.push(['CLAUDE.md', 'CLAUDE.md']);
  copies.push(['.claude/settings.json', '.claude/settings.json']);
  // Copy from single source of truth (.agents/skills/*) into .claude/skills/*
  copies.push(['.agents/skills/game-triage', '.claude/skills/game-triage']);
  if (mode === 'recomp' || mode === 'both') {
    copies.push(['.agents/skills/recomp', '.claude/skills/recomp']);
    copies.push(['.claude/agents/recomp-engineer.md', '.claude/agents/recomp-engineer.md']);
  }
  if (mode === 'remaster' || mode === 'both') {
    copies.push(['.agents/skills/remaster', '.claude/skills/remaster']);
    copies.push(['.claude/agents/remaster-artist.md', '.claude/agents/remaster-artist.md']);
  }
  if (mode === 'both') {
    copies.push(['.claude/agents/remaster-recomp.md', '.claude/agents/remaster-recomp.md']);
  }
}

if (addAgentsSkills) {
  copies.push(['.agents/skills/game-triage', '.agents/skills/game-triage']);
  if (mode === 'recomp' || mode === 'both') copies.push(['.agents/skills/recomp', '.agents/skills/recomp']);
  if (mode === 'remaster' || mode === 'both') copies.push(['.agents/skills/remaster', '.agents/skills/remaster']);
}

if (installAll || flags.has('--freebuff') || flags.has('--codex')) copies.push(['AGENTS.md', 'AGENTS.md']);
if (installAll || flags.has('--codex')) copies.push(['.codex', '.codex']);
if (installAll || flags.has('--cursor')) copies.push(['.cursor', '.cursor']);
if (installAll || flags.has('--windsurf')) copies.push(['.windsurfrules', '.windsurfrules']);
if (installAll || flags.has('--gemini')) copies.push(['GEMINI.md', 'GEMINI.md']);
if (installAll || flags.has('--copilot')) copies.push(['.github/copilot-instructions.md', '.github/copilot-instructions.md']);

const seen = new Set();
function copyEntry(srcRel, dstRel) {
  const key = `${srcRel}=>${dstRel}`;
  if (seen.has(key)) return;
  seen.add(key);
  const srcPath = path.join(SRC, srcRel);
  const dstPath = path.join(TARGET, dstRel);
  if (!fs.existsSync(srcPath)) {
    console.warn(`Skipped (missing in source): ${srcRel}`);
    return;
  }
  fs.mkdirSync(path.dirname(dstPath), { recursive: true });
  if (!forceOverwrite && fs.existsSync(dstPath)) {
    const stat = fs.statSync(srcPath);
    if (!stat.isDirectory()) {
      console.log(`Skipped (exists; use --force to overwrite): ${dstRel}`);
      return;
    }
    fs.cpSync(srcPath, dstPath, { recursive: true, force: false, errorOnExist: false });
    console.log(`Merged (existing files kept): ${dstRel}`);
    return;
  }
  fs.cpSync(srcPath, dstPath, { recursive: true, force: true });
  console.log(`Copied: ${dstRel}`);
}

fs.mkdirSync(TARGET, { recursive: true });
for (const [srcRel, dstRel] of copies) {
  copyEntry(srcRel, dstRel);
}

// Ensure project .gitignore protects game binaries & work/ without overwriting existing rules
const REQUIRED_GITIGNORE = [
  'work/', '_backup/', '_auto_loop_logs/', '_pilot_batch/', 'saves/',
  '*.z64', '*.n64', '*.v64', '*.iso', '*.bin', '*.cue', '*.chd', '*.rvz',
  '*.dol', '*.xex', '*.xbe', '*.elf', '*.pkg', '*.vpk', '*.self', '*.sprx',
  '*.psarc', '*.bios', '*.key',
];
const giPath = path.join(TARGET, '.gitignore');
const existingGi = fs.existsSync(giPath) ? fs.readFileSync(giPath, 'utf8') : '';
const existingLines = new Set(existingGi.split(/\r?\n/).map((l) => l.trim()));
const missingGi = REQUIRED_GITIGNORE.filter((rule) => !existingLines.has(rule));
if (missingGi.length > 0) {
  const prefix = existingGi && !existingGi.endsWith('\n') ? '\n' : '';
  const header = existingGi ? `${prefix}\n# Respec safety (game binaries & logs)\n` : '# Respec safety (game binaries & logs)\n';
  fs.appendFileSync(giPath, header + missingGi.join('\n') + '\n', 'utf8');
  console.log(`Updated: .gitignore (+${missingGi.length} rules)`);
}

console.log(`\nDone. Installed mode="${mode}" into: ${TARGET}`);
console.log('Note: Existing game files were not modified or deleted.');
