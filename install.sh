#!/usr/bin/env bash
# Install Tessera as a skill for one or more agent harnesses.
#
#   ./install.sh                     detect installed harnesses, install there
#   ./install.sh --harness auto      every harness detected on this machine
#   ./install.sh --harness all       every known harness directory
#   ./install.sh --harness claude-code,cursor
#   ./install.sh --list              print the harness table
#
# Paths come from the Agent Skills CLI agent table and each host's own docs.
# Project scope means .agents/skills inside a repo, user scope means your home.
set -euo pipefail

SRC_DIR="$(cd "$(dirname "$0")" && pwd)"
SCOPE="user"
HARNESS="auto"

usage() {
  sed -n '2,9p' "$0" | sed 's/^# \{0,1\}//'
}

list_harnesses() {
  printf '%-12s %-40s %s\n' "harness" "user path" "project path"
  printf '%-12s %-40s %s\n' "hermes" "$HOME/.hermes/skills/creative/tessera" ".hermes/skills/creative/tessera"
  printf '%-12s %-40s %s\n' "agents" "$HOME/.agents/skills/tessera" ".agents/skills/tessera"
  printf '%-12s %-40s %s\n' "claude-code" "$HOME/.claude/skills/tessera" ".claude/skills/tessera"
  printf '%-12s %-40s %s\n' "cursor" "$HOME/.cursor/skills/tessera" ".agents/skills/tessera"
  printf '%-12s %-40s %s\n' "copilot" "$HOME/.copilot/skills/tessera" ".agents/skills/tessera"
  printf '%-12s %-40s %s\n' "gemini-cli" "$HOME/.gemini/skills/tessera" ".agents/skills/tessera"
  printf '%-12s %-40s %s\n' "codex" "$HOME/.agents/skills/tessera" ".agents/skills/tessera"
  printf '%-12s %-40s %s\n' "opencode" "$HOME/.config/opencode/skills/tessera" ".agents/skills/tessera"
}

while [ $# -gt 0 ]; do
  case "$1" in
    --harness) HARNESS="${2:-}"; shift 2 ;;
    --harness=*) HARNESS="${1#*=}"; shift ;;
    --project) SCOPE="project"; shift ;;
    --list) list_harnesses; exit 0 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "unknown argument: $1" >&2; usage; exit 2 ;;
  esac
done

target_for() {
  case "$1" in
    hermes)        if [ "$SCOPE" = project ]; then echo ".hermes/skills/creative/tessera"; else echo "$HOME/.hermes/skills/creative/tessera"; fi ;;
    agents|codex)  if [ "$SCOPE" = project ]; then echo ".agents/skills/tessera"; else echo "$HOME/.agents/skills/tessera"; fi ;;
    claude-code)   if [ "$SCOPE" = project ]; then echo ".claude/skills/tessera"; else echo "$HOME/.claude/skills/tessera"; fi ;;
    cursor)        if [ "$SCOPE" = project ]; then echo ".agents/skills/tessera"; else echo "$HOME/.cursor/skills/tessera"; fi ;;
    copilot)       if [ "$SCOPE" = project ]; then echo ".agents/skills/tessera"; else echo "$HOME/.copilot/skills/tessera"; fi ;;
    gemini-cli|gemini)
                   if [ "$SCOPE" = project ]; then echo ".agents/skills/tessera"; else echo "$HOME/.gemini/skills/tessera"; fi ;;
    opencode)      if [ "$SCOPE" = project ]; then echo ".agents/skills/tessera"; else echo "$HOME/.config/opencode/skills/tessera"; fi ;;
    *) return 1 ;;
  esac
}

detect() {
  found=""
  [ -d "$HOME/.hermes" ] && found="$found hermes"
  [ -d "$HOME/.claude" ] && found="$found claude-code"
  [ -d "$HOME/.cursor" ] && found="$found cursor"
  [ -d "$HOME/.copilot" ] && found="$found copilot"
  [ -d "$HOME/.gemini" ] && found="$found gemini-cli"
  [ -d "$HOME/.codex" ] && found="$found codex"
  [ -d "$HOME/.config/opencode" ] && found="$found opencode"
  [ -d "$HOME/.agents" ] && found="$found agents"
  echo "${found:-agents}"
}

case "$HARNESS" in
  auto) HARNESS="$(detect)" ;;
  all)  HARNESS="hermes agents claude-code cursor copilot gemini-cli codex opencode" ;;
esac

count=0
first=""
for h in $(echo "$HARNESS" | tr ',' ' '); do
  dest="$(target_for "$h")" || { echo "unknown harness: $h" >&2; exit 2; }
  mkdir -p "$dest/references" "$dest/scripts"
  cp "$SRC_DIR/SKILL.md" "$dest/SKILL.md"
  cp "$SRC_DIR"/references/*.md "$dest/references/" 2>/dev/null || true
  cp "$SRC_DIR"/scripts/*.py "$dest/scripts/" 2>/dev/null || true
  cp "$SRC_DIR/LICENSE" "$dest/LICENSE" 2>/dev/null || true
  cp "$SRC_DIR/ACKNOWLEDGEMENTS.md" "$dest/ACKNOWLEDGEMENTS.md" 2>/dev/null || true
  echo "installed $h -> $dest"
  if [ -z "$first" ]; then first="$dest"; fi
  count=$((count + 1))
done

echo
echo "installed for $count harness(es), scope=$SCOPE"

missing=""
for dep in hallmark styleseed unslop; do
  if [ ! -d "$SRC_DIR/../$dep" ] && [ ! -d "$HOME/.hermes/skills/creative/$dep" ] && [ ! -d "$HOME/.agents/skills/$dep" ]; then
    missing="$missing $dep"
  fi
done
if [ -n "$missing" ]; then
  echo "warning: these routed skills were not found:$missing"
  echo "Tessera degrades explicitly on a missing parent, it never silently passes a gate."
fi

echo
echo "verify: python3 \"$first/scripts/validate-skill.py\" \"$first/SKILL.md\""
