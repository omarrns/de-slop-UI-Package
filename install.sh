#!/usr/bin/env bash
# de-slop-UI-Package installer — symlinks (or copies) skills into ~/.claude/skills/
# Usage:
#   ./install.sh                  # interactive: pick which skills
#   ./install.sh --all            # install everything
#   ./install.sh devibe refine    # install named skills only
#   ./install.sh --link           # symlink mode (default; updates auto-pull on git pull)
#   ./install.sh --copy           # hard-copy (isolation)
#   ./install.sh --help

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILLS_DIR="${REPO_ROOT}/skills"
TARGET_DIR="${HOME}/.claude/skills"
MODE="link"
SELECTED=()
INSTALL_ALL=false

# Parse args
while [[ $# -gt 0 ]]; do
  case "$1" in
    --help|-h)
      sed -n '2,11p' "${BASH_SOURCE[0]}"
      exit 0
      ;;
    --all)
      INSTALL_ALL=true
      shift
      ;;
    --link)
      MODE="link"
      shift
      ;;
    --copy)
      MODE="copy"
      shift
      ;;
    --*)
      echo "Unknown flag: $1" >&2
      exit 1
      ;;
    *)
      SELECTED+=("$1")
      shift
      ;;
  esac
done

# Discover available skills
mapfile -t AVAILABLE < <(find "${SKILLS_DIR}" -mindepth 1 -maxdepth 1 -type d -exec basename {} \; | sort)

if [[ ${#AVAILABLE[@]} -eq 0 ]]; then
  echo "No skills found in ${SKILLS_DIR}" >&2
  exit 1
fi

# Determine the install set
if [[ "${INSTALL_ALL}" == true ]]; then
  SELECTED=("${AVAILABLE[@]}")
elif [[ ${#SELECTED[@]} -eq 0 ]]; then
  # Interactive picker
  echo "de-slop-UI-Package — select skills to install"
  echo "Mode: ${MODE} (use --copy to hard-copy instead)"
  echo
  for i in "${!AVAILABLE[@]}"; do
    printf "  [%d] %s\n" "$((i+1))" "${AVAILABLE[$i]}"
  done
  echo "  [a] all"
  echo "  [q] quit"
  echo
  read -r -p "Selection (numbers space-separated, or 'a'): " input

  case "${input}" in
    q|Q) echo "Aborted."; exit 0 ;;
    a|A) SELECTED=("${AVAILABLE[@]}") ;;
    *)
      for n in ${input}; do
        idx=$((n-1))
        if [[ ${idx} -lt 0 || ${idx} -ge ${#AVAILABLE[@]} ]]; then
          echo "Invalid selection: ${n}" >&2
          exit 1
        fi
        SELECTED+=("${AVAILABLE[${idx}]}")
      done
      ;;
  esac
fi

if [[ ${#SELECTED[@]} -eq 0 ]]; then
  echo "Nothing selected. Aborting."
  exit 0
fi

# Ensure target dir
mkdir -p "${TARGET_DIR}"

# Install loop
INSTALLED=0
SKIPPED=0
for skill in "${SELECTED[@]}"; do
  src="${SKILLS_DIR}/${skill}"
  dst="${TARGET_DIR}/${skill}"

  if [[ ! -d "${src}" ]]; then
    echo "  ✗ ${skill} — not found in ${SKILLS_DIR}" >&2
    continue
  fi

  if [[ -e "${dst}" || -L "${dst}" ]]; then
    # Already exists — diff and prompt
    existing_target=""
    if [[ -L "${dst}" ]]; then
      existing_target="$(readlink "${dst}")"
    fi

    if [[ "${existing_target}" == "${src}" ]]; then
      echo "  • ${skill} — already linked to ${src}, skipping"
      SKIPPED=$((SKIPPED + 1))
      continue
    fi

    echo
    echo "  ! ${skill} already exists at ${dst}"
    if [[ -n "${existing_target}" ]]; then
      echo "    (current: symlink → ${existing_target})"
    else
      echo "    (current: directory)"
    fi
    read -r -p "    [s]kip / [o]verwrite / [b]ackup-and-overwrite / [d]iff (default s): " action
    case "${action}" in
      o|O)
        rm -rf "${dst}"
        ;;
      b|B)
        backup="${dst}.bak.$(date +%s)"
        mv "${dst}" "${backup}"
        echo "    Backed up to ${backup}"
        ;;
      d|D)
        if command -v diff >/dev/null; then
          diff -r "${dst}" "${src}" || true
        fi
        SKIPPED=$((SKIPPED + 1))
        continue
        ;;
      *)
        echo "    Skipped."
        SKIPPED=$((SKIPPED + 1))
        continue
        ;;
    esac
  fi

  if [[ "${MODE}" == "link" ]]; then
    ln -s "${src}" "${dst}"
    echo "  ✓ ${skill} → symlinked"
  else
    cp -R "${src}" "${dst}"
    echo "  ✓ ${skill} → copied"
  fi
  INSTALLED=$((INSTALLED + 1))
done

echo
echo "Installed ${INSTALLED} skill(s) to ${TARGET_DIR}. Skipped ${SKIPPED}."
if [[ ${INSTALLED} -gt 0 ]]; then
  echo "Try /devibe or /refine in any project."
fi
