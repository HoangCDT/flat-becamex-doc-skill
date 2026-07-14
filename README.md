# BECAMEX Flat Doc (`becamex-flat-doc`)

Skill Cursor tạo **spec / plan HTML phẳng** theo design system BECAMEX (Mitr, cam `#DC4405`) — một trang cuộn + TOC sticky + **nút xuất PDF**.

> Khác [`becamex-slide`](https://github.com/HoangCDT/becamex-skill): đây là tài liệu dài, không phải presentation 100vh.

## Cài đặt

```bash
unzip becamex-flat-doc.zip
cd becamex-flat-doc
bash scripts/install.sh all          # Cursor + Antigravity
bash scripts/install.sh cursor       # chỉ Cursor
```

Mở chat Agent mới. Nhắc: *“dùng becamex-flat-doc”* hoặc *“viết spec HTML phẳng BECAMEX”*.

Hướng dẫn visual (mở bằng browser): [`HUONG-DAN.html`](HUONG-DAN.html) — có nút **PDF** góc phải.

## Khi nào dùng

| Việc | Output |
|------|--------|
| Brainstorm / design spec | `docs/superpowers/specs/YYYY-MM-DD-<topic>-design.html` |
| Implementation plan | `docs/superpowers/plans/YYYY-MM-DD-<feature>.html` |
| Đọc plan để code | `executing-plans` (đọc `.html` hoặc `.md`) |

## Quy trình nhanh

1. Copy `plan-scaffold.html` → đường dẫn output
2. Dán **toàn bộ** `flat-doc-base.css` vào `<style>`
3. Điền TOC + sections theo `plan-html-structure.md`
4. `open` file để review trong browser
5. Xuất PDF nếu cần (bên dưới)

## Xuất PDF (logo header / footer như tài liệu Becamex AI DMS)

### CLI có thương hiệu — `scripts/export-pdf.sh` (khuyên dùng)

Mỗi trang PDF:

- **Header:** logo BECAMEX + tiêu đề tài liệu  
- **Footer:** đơn vị + `Trang N / tổng`

```bash
bash scripts/export-pdf.sh path/to/doc.html
bash scripts/export-pdf.sh path/to/doc.html ~/Desktop/out.pdf
bash scripts/export-pdf.sh ./api.html ./api.pdf --title "Document Management System API · Becamex AI"
bash scripts/export-pdf.sh ./api.html --org "BECAMEX GROUP · Trung tâm chuyển đổi số"
```

Lần đầu tự `npm install` Playwright trong thư mục skill. Cần Node.js + Chrome (channel chrome) hoặc Chromium Playwright.

Metadata tiêu đề / footer (ưu tiên):

1. Flag `--title` / `--org` hoặc env `PDF_TITLE` / `PDF_ORG`
2. `data-pdf-title` / `data-pdf-org` trên `<body>`
3. `.doc-subtitle` / `.doc-footer`

Logo: `becamex-assets/becamex-logo.png` cạnh HTML, hoặc bundle trong skill.

### Nút PDF trên trang

Mở HTML → nút cam **PDF** = in nhanh để xem. **Không** gắn logo lặp mỗi trang — dùng CLI khi cần bản chính thức.

## Tài nguyên trong skill

| File | Vai trò |
|------|---------|
| `SKILL.md` | Hướng dẫn agent |
| `HUONG-DAN.html` | Hướng dẫn người dùng (HTML flat + PDF) |
| `flat-doc-base.css` | CSS bắt buộc (kèm `@media print`) |
| `plan-scaffold.html` | Template + TOC script + nút PDF |
| `plan-html-structure.md` | Outline Spec / Plan |
| `example-becamex-flat.html` | Ví dụ visual |
| `becamex-assets/becamex-logo.png` | Logo header PDF |
| `scripts/export-pdf.sh` | Wrapper → Playwright PDF |
| `scripts/export-pdf.mjs` | Header logo + footer trang (như DMS) |
| `scripts/install.sh` | Cài skill |
| `scripts/package.sh` | Đóng gói zip → Desktop |

## Đóng gói lại (maintainer)

```bash
bash scripts/package.sh
# → dist/becamex-flat-doc.zip + ~/Desktop/becamex-flat-doc.zip
```

## Design tokens

| Token | Giá trị |
|-------|---------|
| Cam | `#DC4405` |
| Tím | `#692A5B` |
| Font | Mitr (Google Fonts) |
| Layout | Flat scroll + sticky TOC — **không** slide / scroll-snap |

## Không làm

- Không xuất Markdown thay cho HTML khi user muốn flat BECAMEX
- Không dùng layout slide `100vh` trong skill này
- Không bỏ nút PDF / print CSS khi tạo doc mới từ scaffold
