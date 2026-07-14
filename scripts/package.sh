#!/usr/bin/env bash
# Package becamex-flat-doc for distribution (zip).
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
SKILL_NAME="becamex-flat-doc"
DIST_DIR="$SKILL_ROOT/dist"
STAGING="$DIST_DIR/staging"
ZIP_PATH="$DIST_DIR/${SKILL_NAME}.zip"
DESKTOP_ZIP="${HOME}/Desktop/${SKILL_NAME}.zip"

mkdir -p "$DIST_DIR"
rm -rf "$STAGING" "$ZIP_PATH"
mkdir -p "$STAGING/$SKILL_NAME"

rsync -a \
  --exclude 'dist' \
  --exclude '.git' \
  --exclude '.DS_Store' \
  --exclude 'node_modules' \
  --exclude 'package-lock.json' \
  "$SKILL_ROOT/" "$STAGING/$SKILL_NAME/"

# Ensure frontmatter name matches package name
if [ -f "$STAGING/$SKILL_NAME/SKILL.md" ]; then
  perl -0pi -e 's/^name:\s*.*$/name: becamex-flat-doc/m' "$STAGING/$SKILL_NAME/SKILL.md"
fi

(
  cd "$STAGING"
  zip -r "$ZIP_PATH" "$SKILL_NAME" \
    -x "*.DS_Store"
)

cp "$ZIP_PATH" "$DESKTOP_ZIP"

echo "Created: $ZIP_PATH"
echo "Copied:  $DESKTOP_ZIP"
echo ""
echo "Share the zip. Recipient runs:"
echo "  unzip becamex-flat-doc.zip && cd becamex-flat-doc && bash scripts/install.sh all"
