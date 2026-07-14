#!/usr/bin/env bash
# Export flat BECAMEX HTML → PDF via Chrome/Chromium headless.
# Usage:
#   bash scripts/export-pdf.sh path/to/doc.html
#   bash scripts/export-pdf.sh path/to/doc.html /path/to/out.pdf
set -euo pipefail

if [ "${1:-}" = "" ] || [ "${1:-}" = "-h" ] || [ "${1:-}" = "--help" ]; then
  cat <<'EOF'
Usage: export-pdf.sh <input.html> [output.pdf]

Converts a flat BECAMEX HTML doc to PDF using Chrome headless.
Requires Google Chrome or Chromium.

Examples:
  bash scripts/export-pdf.sh docs/superpowers/specs/2026-07-14-foo-design.html
  bash scripts/export-pdf.sh ./plan.html ~/Desktop/plan.pdf
EOF
  exit 0
fi

INPUT="$1"
if [ ! -f "$INPUT" ]; then
  echo "Error: file not found: $INPUT" >&2
  exit 1
fi

ABS_INPUT="$(cd "$(dirname "$INPUT")" && pwd)/$(basename "$INPUT")"
OUTPUT="${2:-${ABS_INPUT%.html}.pdf}"
ABS_OUTPUT="$(cd "$(dirname "$OUTPUT")" 2>/dev/null && pwd)/$(basename "$OUTPUT")"
# If output dir does not exist yet, resolve relative to cwd
if [ ! -d "$(dirname "$OUTPUT")" ]; then
  mkdir -p "$(dirname "$OUTPUT")"
  ABS_OUTPUT="$(cd "$(dirname "$OUTPUT")" && pwd)/$(basename "$OUTPUT")"
elif [ "${OUTPUT:0:1}" != "/" ]; then
  ABS_OUTPUT="$(cd "$(dirname "$OUTPUT")" && pwd)/$(basename "$OUTPUT")"
fi

find_chrome() {
  local candidates=(
    "${CHROME_PATH:-}"
    "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
    "/Applications/Chromium.app/Contents/MacOS/Chromium"
    "/Applications/Microsoft Edge.app/Contents/MacOS/Microsoft Edge"
    "google-chrome"
    "chromium"
    "chromium-browser"
    "chrome"
  )
  local c
  for c in "${candidates[@]}"; do
    [ -z "$c" ] && continue
    if [ -x "$c" ]; then
      echo "$c"
      return 0
    fi
    if command -v "$c" >/dev/null 2>&1; then
      command -v "$c"
      return 0
    fi
  done
  return 1
}

CHROME="$(find_chrome)" || {
  echo "Error: Chrome/Chromium not found. Install Google Chrome or set CHROME_PATH." >&2
  exit 1
}

FILE_URL="file://${ABS_INPUT}"
# Encode spaces
FILE_URL="${FILE_URL// /%20}"

echo "Chrome:  $CHROME"
echo "Input:   $ABS_INPUT"
echo "Output:  $ABS_OUTPUT"

"$CHROME" \
  --headless=new \
  --disable-gpu \
  --no-pdf-header-footer \
  --print-to-pdf="$ABS_OUTPUT" \
  --virtual-time-budget=8000 \
  --run-all-compositor-stages-before-draw \
  "$FILE_URL" >/dev/null 2>&1

if [ ! -f "$ABS_OUTPUT" ]; then
  echo "Error: PDF was not created." >&2
  exit 1
fi

echo "Created: $ABS_OUTPUT ($(du -h "$ABS_OUTPUT" | awk '{print $1}'))"
