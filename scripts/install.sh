#!/usr/bin/env bash
# Install becamex-flat-doc (superpowers-visual-docs) into Cursor / Antigravity.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_SRC="$(cd "$SCRIPT_DIR/.." && pwd)"
SKILL_NAME="becamex-flat-doc"

AGENT="${1:-all}"

install_to() {
  local dest="$1"
  local label="$2"
  local dest_dir
  dest_dir="$(cd "$(dirname "$dest")" && pwd)"
  local src_dir
  src_dir="$(cd "$SKILL_SRC" && pwd)"

  if [ "$dest_dir" = "$src_dir" ] && [ "$(basename "$dest")" = "$(basename "$src_dir")" ]; then
    echo "Skip $label: destination is the source skill directory."
    return 0
  fi

  echo "Installing $SKILL_NAME for $label..."
  echo "  From: $SKILL_SRC"
  echo "  To:   $dest"
  mkdir -p "$(dirname "$dest")"
  rm -rf "$dest"
  mkdir -p "$dest"
  # Copy skill files; exclude dist artifacts
  rsync -a --exclude 'dist' --exclude '.git' --exclude '.DS_Store' --exclude 'node_modules' --exclude 'package-lock.json' "$SKILL_SRC/" "$dest/"
  # Ensure install name is becamex-flat-doc even if source folder differs
  if [ -f "$dest/SKILL.md" ]; then
    # keep SKILL.md name field as becamex-flat-doc (already set in packaged copy)
    :
  fi
  echo "  Done: $dest"

  # Compat alias for existing personal skills that point at superpowers-visual-docs
  local alias_dest
  alias_dest="$(dirname "$dest")/superpowers-visual-docs"
  if [ "$alias_dest" != "$dest" ] && [ "$alias_dest" != "$src_dir" ]; then
    echo "  Alias: $alias_dest"
    rm -rf "$alias_dest"
    cp -R "$dest" "$alias_dest"
  fi
}

case "$AGENT" in
  cursor)
    install_to "${CURSOR_SKILLS_DIR:-$HOME/.cursor/skills}/$SKILL_NAME" "Cursor"
    echo ""
    echo "Restart Cursor or open a new Agent chat to use the skill."
    ;;
  antigravity)
    install_to "${ANTIGRAVITY_SKILLS_DIR:-$HOME/.agent/skills}/$SKILL_NAME" "Antigravity"
    echo ""
    echo "Restart Antigravity or open a new chat to use the skill."
    ;;
  all)
    install_to "${CURSOR_SKILLS_DIR:-$HOME/.cursor/skills}/$SKILL_NAME" "Cursor"
    install_to "${ANTIGRAVITY_SKILLS_DIR:-$HOME/.agent/skills}/$SKILL_NAME" "Antigravity"
    echo ""
    echo "Restart Cursor/Antigravity or open a new chat to use the skill."
    ;;
  *)
    echo "Usage: $0 [cursor|antigravity|all]" >&2
    exit 1
    ;;
esac

echo "See README.md / HUONG-DAN.html for usage."
echo "PDF tool: bash scripts/export-pdf.sh path/to/doc.html"
