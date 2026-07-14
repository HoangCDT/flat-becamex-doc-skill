#!/usr/bin/env bash
# Export flat BECAMEX HTML → PDF with branded header/footer (logo + page numbers).
# Same pattern as Becamex AI / DMS technical docs (Playwright displayHeaderFooter).
#
# Usage:
#   bash scripts/export-pdf.sh path/to/doc.html
#   bash scripts/export-pdf.sh path/to/doc.html /path/to/out.pdf
#   bash scripts/export-pdf.sh doc.html out.pdf --title "My Spec"
#   PDF_TITLE="..." PDF_ORG="..." bash scripts/export-pdf.sh doc.html
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

if [ "${1:-}" = "" ] || [ "${1:-}" = "-h" ] || [ "${1:-}" = "--help" ]; then
  cat <<'EOF'
Usage: export-pdf.sh <input.html> [output.pdf] [--title "..."] [--org "..."] [--logo path.png]

Exports PDF with:
  • Header: BECAMEX logo + document title (every page)
  • Footer: org line + page N / total

Requires Node.js. First run installs Playwright dependency in the skill folder.

Examples:
  bash scripts/export-pdf.sh docs/superpowers/specs/2026-07-14-foo-design.html
  bash scripts/export-pdf.sh ./plan.html ~/Desktop/plan.pdf --title "IMPORT MISSION · Design Spec"
  PDF_ORG="BECAMEX GROUP · DMS" bash scripts/export-pdf.sh ./api.html
EOF
  exit 0
fi

cd "$SKILL_ROOT"

if [ ! -d node_modules/playwright ]; then
  echo "Installing Playwright (one-time)…"
  npm install --no-fund --no-audit
fi

# Ensure browser binary exists (channel:chrome preferred inside mjs)
if ! node -e "import('playwright').then(()=>{})" 2>/dev/null; then
  echo "Error: playwright package missing after npm install" >&2
  exit 1
fi

exec node "$SCRIPT_DIR/export-pdf.mjs" "$@"
