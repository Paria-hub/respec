#!/usr/bin/env node
/**
 * Zero-dependency installer for Remaster & Recomp Agent.
 * Supports strict track separation (--mode recomp | remaster | both) so you
 * never load unused context or waste tokens.
 *
 * Usage:
 *   node install.js <target-folder> [--mode recomp|remaster|both] [--all | --claude --freebuff --codex --cursor --windsurf --gemini --copilot]
 */
'use strict';

const fs = require('fs');
const path = require('path');

const SRC = __dirname;
const args = process.argv.slice(2);

if (args.length === 0 || args.includes('-h') || args.includes('--help')) {
  console.log('Usage: node install.js <target-folder> [--mode recomp|remaster|both] [--all | --claude --freebuff --codex --cursor --windsurf --gemini --copilot]');
  process.exit(0);
}

// Parse --mode
let mode = 'both';
const modeIdx = args.indexOf('--mode');
if (modeIdx !== -1 && args[modeIdx + 1]) {
  mode = args[modeIdx + 1].toLowerCase();
  if (!['recomp', 'remaster', 'both'].includes(mode)) {
    console.error(`Error: invalid --mode "${mode}". Use recomp, remaster, or both.`);
    process.exit(1);
  }
}

const skipIndices = new Set(modeIdx !== -1 ? [modeIdx, modeIdx + 1] : []);
const cleanArgs = args.filter((_, i) => !skipIndices.has(i));
const targetArg = cleanArgs.find((a) => !a.startsWith('--'));
if (!targetArg) {
  console.error('Error: missing <target-folder>.');
  process.exit(1);
}

const TARGET = path.resolve(targetArg);
const flags = new Set(cleanArgs.filter((a) => a.startsWith('--')));
const installAll = flags.size === 0 || flags.has('--all');

// Strict track separation: only copy the selected track's references, skills, agents & scripts
const toCopy = new Set(['references/shared', 'scripts/triage.ps1', 'scripts/triage.sh']);

if (mode === 'recomp' || mode === 'both') {
  toCopy.add('references/recomp');
  toCopy.add('scripts/auto-loop.ps1');
  toCopy.add('scripts/auto-loop.sh');
  toCopy.add('scripts/recomp');
}
if (mode === 'remaster' || mode === 'both') {
  toCopy.add('references/remaster');
  toCopy.add('scripts/remaster');
}

const addClaude = installAll || flags.has('--claude');
const addFreebuffOrGemini = installAll || flags.has('--freebuff') || flags.has('--gemini');

if (addClaude) {
  toCopy.add('CLAUDE.md');
  toCopy.add('.claude/settings.json');
  toCopy.add('.claude/skills/game-triage');
  if (mode === 'recomp' || mode === 'both') {
    toCopy.add('.claude/skills/recomp');
    toCopy.add('.claude/agents/recomp-engineer.md');
  }
  if (mode === 'remaster' || mode === 'both') {
    toCopy.add('.claude/skills/remaster');
    toCopy.add('.claude/agents/remaster-artist.md');
  }
  if (mode === 'both') {
    toCopy.add('.claude/agents/remaster-recomp.md');
  }
}

if (addFreebuffOrGemini) {
  toCopy.add('.agents/skills/game-triage');
  if (mode === 'recomp' || mode === 'both') toCopy.add('.agents/skills/recomp');
  if (mode === 'remaster' || mode === 'both') toCopy.add('.agents/skills/remaster');
}

if (installAll || flags.has('--freebuff') || flags.has('--codex')) toCopy.add('AGENTS.md');
if (installAll || flags.has('--codex')) toCopy.add('.codex');
if (installAll || flags.has('--cursor')) toCopy.add('.cursor');
if (installAll || flags.has('--windsurf')) toCopy.add('.windsurfrules');
if (installAll || flags.has('--gemini')) toCopy.add('GEMINI.md');
if (installAll || flags.has('--copilot')) toCopy.add('.github/copilot-instructions.md');

function copyEntry(relPath) {
  const srcPath = path.join(SRC, relPath);
  const dstPath = path.join(TARGET, relPath);
  if (!fs.existsSync(srcPath)) {
    console.warn(`Skipped (missing in source): ${relPath}`);
    return;
  }
  fs.mkdirSync(path.dirname(dstPath), { recursive: true });
  fs.cpSync(srcPath, dstPath, { recursive: true, force: true });
  console.log(`Copied: ${relPath}`);
}

fs.mkdirSync(TARGET, { recursive: true });
for (const entry of toCopy) {
  copyEntry(entry);
}

console.log(`\nDone. Installed mode="${mode}" into: ${TARGET}`);
console.log('Note: Existing game files were not modified or deleted.');
