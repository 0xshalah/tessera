#!/usr/bin/env bash
# Install Tessera into a Hermes profile.
set -euo pipefail

SKILL_DIR="${HERMES_SKILLS_DIR:-$HOME/.hermes/skills}/creative/tessera"
SRC_DIR="$(cd "$(dirname "$0")" && pwd)"

mkdir -p "$SKILL_DIR"
cp "$SRC_DIR/SKILL.md" "$SKILL_DIR/SKILL.md"
mkdir -p "$SKILL_DIR/references"
cp "$SRC_DIR"/references/*.md "$SKILL_DIR/references/" 2>/dev/null || true
mkdir -p "$SKILL_DIR/scripts"
cp "$SRC_DIR"/scripts/*.py "$SKILL_DIR/scripts/" 2>/dev/null || true

echo "installed: $SKILL_DIR"

missing=()
for dep in hallmark styleseed unslop; do
  [ -d "$HOME/.hermes/skills/creative/$dep" ] || missing+=("$dep")
done
[ -d "$HOME/.hermes/vendor/design/a11y-agents" ] || missing+=("a11y-agents (vendor/design)")

if [ ${#missing[@]} -gt 0 ]; then
  echo
  echo "warning: these routes will degrade without:"
  for m in "${missing[@]}"; do echo "  - $m"; done
fi

echo
echo "verify with: python3 $SKILL_DIR/scripts/validate-skill.py $SKILL_DIR/SKILL.md"
