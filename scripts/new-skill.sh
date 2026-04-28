#!/usr/bin/env bash
# Scaffolds a new skill folder with a SKILL.md template.
# Usage: ./scripts/new-skill.sh <kebab-name> "One-sentence description starting with a verb."

set -euo pipefail

if [[ $# -lt 2 ]]; then
  echo "Usage: $0 <kebab-name> \"description\""
  echo "Example: $0 fix-spacing \"Tightens whitespace and corrects spacing inconsistencies in JSX components.\""
  exit 1
fi

NAME="$1"
DESCRIPTION="$2"

if [[ ! "${NAME}" =~ ^[a-z][a-z0-9-]*$ ]]; then
  echo "Skill name must be kebab-case (lowercase, hyphens, alphanumeric)" >&2
  exit 1
fi

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SKILL_DIR="${REPO_ROOT}/skills/${NAME}"

if [[ -d "${SKILL_DIR}" ]]; then
  echo "Skill ${NAME} already exists at ${SKILL_DIR}" >&2
  exit 1
fi

mkdir -p "${SKILL_DIR}"
cat > "${SKILL_DIR}/SKILL.md" <<EOF
---
name: ${NAME}
description: ${DESCRIPTION}
---

# ${NAME}

<role>
You are a [role description]. You [what you do well].
</role>

## When to use this skill

[Trigger conditions, example phrases, scope.]

## Steps

1. [First step]
2. [Second step]
3. [Third step]

## Output format

[What the skill should return.]
EOF

echo "Created ${SKILL_DIR}/SKILL.md"
echo "Next:"
echo "  1. Edit ${SKILL_DIR}/SKILL.md"
echo "  2. Run: node scripts/validate-frontmatter.mjs"
echo "  3. Add an entry to README.md's 'What's in the box' table"
echo "  4. Add to skills array in plugin.json"
