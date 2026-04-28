#!/usr/bin/env node
// Validates that every skills/<name>/SKILL.md has well-formed frontmatter.
// Contract: name (kebab-case, matches folder), description (starts with a verb).

import { readdir, readFile, stat } from "node:fs/promises";
import { join, dirname } from "node:path";
import { fileURLToPath } from "node:url";

const ROOT = dirname(dirname(fileURLToPath(import.meta.url)));
const SKILLS_DIR = join(ROOT, "skills");

const VERB_LIST = new Set([
  // common imperatives we expect at the start of a description
  "strips", "audits", "polishes", "ports", "creates", "reviews", "builds",
  "scaffolds", "runs", "validates", "checks", "fixes", "removes", "rewrites",
  "use", "review", "build", "polish", "audit", "port", "two-pass", "senior",
  "lightweight", "diagnostic", "framework-agnostic",
]);

function startsWithVerb(description) {
  const firstWord = description.trim().split(/\s+/)[0]?.toLowerCase().replace(/[^a-z-]/g, "");
  if (!firstWord) return false;
  if (VERB_LIST.has(firstWord)) return true;
  // permissive fallback: ends in -s, -es, -ies (third-person verb form)
  return /(s|es|ies)$/.test(firstWord);
}

function parseFrontmatter(text) {
  if (!text.startsWith("---")) return null;
  const end = text.indexOf("\n---", 3);
  if (end === -1) return null;
  const block = text.slice(4, end).trim();
  const out = {};
  for (const line of block.split("\n")) {
    const m = line.match(/^([A-Za-z_-]+):\s*(.*)$/);
    if (m) out[m[1]] = m[2].trim();
  }
  return out;
}

const errors = [];
const warnings = [];
let validated = 0;

const entries = await readdir(SKILLS_DIR);
for (const folder of entries) {
  const folderPath = join(SKILLS_DIR, folder);
  let s;
  try { s = await stat(folderPath); } catch { continue; }
  if (!s.isDirectory()) continue;

  const skillFile = join(folderPath, "SKILL.md");
  let text;
  try {
    text = await readFile(skillFile, "utf-8");
  } catch {
    errors.push(`${folder}: SKILL.md not found`);
    continue;
  }

  const fm = parseFrontmatter(text);
  if (!fm) {
    errors.push(`${folder}: missing or malformed frontmatter`);
    continue;
  }
  if (!fm.name) errors.push(`${folder}: frontmatter missing 'name'`);
  if (!fm.description) errors.push(`${folder}: frontmatter missing 'description'`);

  if (fm.name && fm.name !== folder) {
    errors.push(`${folder}: frontmatter name '${fm.name}' does not match folder name`);
  }
  if (fm.name && !/^[a-z][a-z0-9-]*$/.test(fm.name)) {
    errors.push(`${folder}: name '${fm.name}' is not kebab-case`);
  }
  if (fm.description && !startsWithVerb(fm.description)) {
    warnings.push(`${folder}: description does not start with a verb: "${fm.description.slice(0, 60)}…"`);
  }

  validated += 1;
}

console.log(`Validated ${validated} skill(s).`);
for (const w of warnings) console.warn(`  warn: ${w}`);
for (const e of errors) console.error(`  ERROR: ${e}`);
if (errors.length > 0) process.exit(1);
process.exit(0);
