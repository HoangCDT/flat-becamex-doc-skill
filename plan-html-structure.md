# Superpowers HTML Plan & Spec Structure

Use this reference when generating design specs (`brainstorming`) or implementation plans (`writing-plans`). Output is **flat single-page HTML** (BECAMEX design + frontend-slides typography rules), not Markdown and **not** paginated slides.

## Output paths

| Document | Path |
|----------|------|
| Design spec | `docs/superpowers/specs/YYYY-MM-DD-<topic>-design.html` |
| Implementation plan | `docs/superpowers/plans/YYYY-MM-DD-<feature-name>.html` |

Create `docs/superpowers/specs/` and `docs/superpowers/plans/` if missing.

## Before generating

1. Read `~/.cursor/skills/superpowers-visual-docs/flat-doc-base.css` — paste **full contents** into `<style>`.
2. Design system: **BECAMEX** (font Mitr, cam `#DC4405`, tím `#692A5B`) — see `becamex-slide` skill tokens.
3. Typography: use `clamp()` for all font sizes and spacing (from `flat-doc-base.css`).
4. Copy `plan-scaffold.html` → target path; fill TOC links + sections.

## HTML file rules

- Single self-contained `.html` file (inline CSS + JS).
- **One scrollable page** — sections stack vertically; **no** `100vh` slides, **no** scroll-snap, **no** nav dots.
- Sticky TOC sidebar (`.toc`) with anchor links to each `<section id="...">`.
- Section headings use `.title-badge` + `.title-chevron` (BECAMEX pattern).
- Code blocks: full code allowed; use `<pre><code>` with horizontal scroll if needed.
- Task checkboxes: `<input type="checkbox" class="task-check" data-task="N-step-1">` plus `<label>` — agents mark done in source when executing.
- Include `prefers-reduced-motion` (from flat-doc-base.css).
- After save: `open docs/superpowers/.../*.html` (macOS) so user can review in browser.

## Required sections — Design spec

1. **Header** — topic, date, status (Draft / Approved)
2. **Goal & success criteria**
3. **Context** — current codebase / constraints (bullet list)
4. **Approaches** — 2–3 options + recommended (table or `.card-grid`)
5. **Architecture** — components, data flow (diagram as HTML/CSS or mermaid in `<pre>`)
6. **Sections per approved design** — one `<section>` per major topic
7. **File map** — files to create/modify
8. **Out of scope / YAGNI**
9. **Next step** — link text: "Approve → implementation plan"

## Required sections — Implementation plan

1. **Header** — feature name, date
2. **Agent banner** — `.meta-banner`: "Use superpowers:subagent-driven-development or executing-plans"
3. **Goal / Architecture / Tech stack** (3 short blocks)
4. **File structure** — table of paths + responsibility
5. **Task N** — one `<section>` per task:
   - Files list
   - Checkbox steps with **full code** and **exact commands**
6. **Self-review checklist** — spec coverage, placeholder scan, type consistency
7. **Execution handoff** — subagent-driven vs inline execution

## Scaffold

Copy `plan-scaffold.html` and replace placeholders:

| Placeholder | Example |
|-------------|---------|
| `REPLACE_TITLE` | Browser tab title |
| `REPLACE_DOC_TYPE` | Spec / Plan |
| `REPLACE_DOC_TITLE` | IMPORT MISSION |
| `REPLACE_DOC_SUBTITLE` | Design Spec · HTML phẳng |
| `REPLACE_ORG_UNIT` | Trung tâm chuyển đổi số |
| `REPLACE_DATE` | 2026-06-15 |
| `REPLACE_FOOTER_LABEL` | BecaTruck · Truck Management |

Add TOC `<a href="#id">` for every section `id`.

## Theme (BECAMEX default)

Defined in `flat-doc-base.css`. Do not swap to generic dark-terminal or AI-slop palettes unless user requests.

## PDF

Every generated HTML **must** keep:

- Scaffold **PDF** button (`#btn-export-pdf`) + print CSS from `flat-doc-base.css`
- `data-pdf-title` and `data-pdf-org` on `<body>` (filled with real subtitle / org)
- Optional: copy `becamex-assets/becamex-logo.png` next to the HTML when distributing standalone

When user asks for a formal PDF (logo header/footer like Becamex AI DMS docs):

```bash
bash ~/.cursor/skills/becamex-flat-doc/scripts/export-pdf.sh <path>.html [out.pdf]
# optional:
#   --title "Document Management System API · Becamex AI"
#   --org "BECAMEX GROUP · Trung tâm chuyển đổi số"
```

## Delivery message

> Spec/plan saved to `<path>.html`. Open in browser (cuộn + TOC). PDF thương hiệu (logo header/footer): `bash scripts/export-pdf.sh <path>.html`. Review, then approve or request changes.
