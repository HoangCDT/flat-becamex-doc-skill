---
name: becamex-flat-doc
description: >-
  Formats design specs and implementation plans as flat single-page HTML
  (BECAMEX design, scrollable TOC, PDF export button + CLI) instead of Markdown
  or slide decks. Also known as superpowers-visual-docs. Use with brainstorming
  or writing-plans for docs/superpowers/specs or docs/superpowers/plans; when
  user asks for flat BECAMEX HTML, becamex-flat-doc, or PDF from flat HTML.
---

# Becamex Flat Doc

Central reference for **flat HTML** specs and plans (BECAMEX). Alias folder: `superpowers-visual-docs`.

**Announce:** "Using becamex-flat-doc (flat HTML + PDF)."

## When to use

- **brainstorming** → `docs/superpowers/specs/*.html`
- **writing-plans** → `docs/superpowers/plans/*.html`
- **executing-plans** → read either `.html` or `.md`
- User wants **PDF** from a flat BECAMEX HTML doc

## Files in this skill

| File | Purpose |
|------|---------|
| [HUONG-DAN.html](HUONG-DAN.html) | User guide (open in browser; has PDF button) |
| [README.md](README.md) | Install + usage + PDF CLI |
| [plan-html-structure.md](plan-html-structure.md) | Section outline for specs vs plans |
| [flat-doc-base.css](flat-doc-base.css) | Mandatory CSS — paste into every HTML doc (includes print) |
| [plan-scaffold.html](plan-scaffold.html) | Starter template + TOC + **PDF button** |
| [scripts/export-pdf.sh](scripts/export-pdf.sh) | Chrome headless HTML → PDF |

## Design integration

- **BECAMEX** (`becamex-slide` tokens): Mitr, `#DC4405` / `#692A5B`, `.title-badge`
- **Flat, not slides**: one scrollable page, sticky TOC — **no** `100vh` slides, **no** scroll-snap, **no** nav dots
- Every new doc **must** include `#btn-export-pdf` from the scaffold

## Quick workflow

1. Read `plan-html-structure.md`
2. Copy `plan-scaffold.html` → target path
3. Paste **entire** `flat-doc-base.css` into `<style>`
4. Add sections + TOC links
5. `open` file for user review
6. If user asks for PDF:
   - Prefer pointing them to the on-page **PDF** button, **or**
   - Run: `bash ~/.cursor/skills/becamex-flat-doc/scripts/export-pdf.sh <file.html> [out.pdf]`
   - Fallback path if only alias installed: `~/.cursor/skills/superpowers-visual-docs/scripts/export-pdf.sh`

## PDF export (required capability)

| Method | How |
|--------|-----|
| Browser | Click `.doc-export-pdf` → system print → Save as PDF |
| CLI | `bash scripts/export-pdf.sh input.html [output.pdf]` (needs Chrome/Edge) |

Do **not** strip the PDF button or `@media print` rules when generating docs.

## Install / package (distribution)

```bash
bash scripts/install.sh all
bash scripts/package.sh    # → dist/ + ~/Desktop/becamex-flat-doc.zip
```
