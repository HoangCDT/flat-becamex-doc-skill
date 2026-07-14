#!/usr/bin/env node
/**
 * Xuất PDF tài liệu flat BECAMEX — cùng pattern DMS / Becamex AI:
 * - Header mỗi trang: logo BECAMEX + tiêu đề tài liệu
 * - Footer: đơn vị + số trang
 *
 * Usage:
 *   node scripts/export-pdf.mjs <input.html> [output.pdf]
 *   node scripts/export-pdf.mjs doc.html out.pdf --title "My Spec" --org "BECAMEX GROUP · TT CĐS"
 *
 * Env:
 *   PDF_TITLE, PDF_ORG — override title / footer left text
 */
import { chromium } from "playwright";
import fs from "fs";
import path from "path";
import { fileURLToPath } from "url";

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const SKILL_ROOT = path.resolve(__dirname, "..");
const DEFAULT_LOGO = path.join(SKILL_ROOT, "becamex-assets", "becamex-logo.png");

function usage(exit = 1) {
  console.log(`Usage: export-pdf.mjs <input.html> [output.pdf] [--title "..."] [--org "..."] [--logo path.png]

Header: BECAMEX logo + document title
Footer: org line + page N / total
`);
  process.exit(exit);
}

function parseArgs(argv) {
  const args = { positional: [], title: process.env.PDF_TITLE || "", org: process.env.PDF_ORG || "", logo: "" };
  for (let i = 0; i < argv.length; i++) {
    const a = argv[i];
    if (a === "-h" || a === "--help") usage(0);
    if (a === "--title") {
      args.title = argv[++i] || "";
      continue;
    }
    if (a === "--org") {
      args.org = argv[++i] || "";
      continue;
    }
    if (a === "--logo") {
      args.logo = argv[++i] || "";
      continue;
    }
    if (a.startsWith("--")) {
      console.error("Unknown flag:", a);
      usage(1);
    }
    args.positional.push(a);
  }
  return args;
}

function resolveLogo(htmlDir, logoFlag) {
  const candidates = [
    logoFlag,
    path.join(htmlDir, "becamex-assets", "becamex-logo.png"),
    DEFAULT_LOGO,
  ].filter(Boolean);
  for (const c of candidates) {
    if (fs.existsSync(c)) return path.resolve(c);
  }
  return null;
}

function escapeHtml(s) {
  return String(s)
    .replace(/&/g, "&amp;")
    .replace(/</g, "&lt;")
    .replace(/>/g, "&gt;")
    .replace(/"/g, "&quot;");
}

const args = parseArgs(process.argv.slice(2));
if (!args.positional[0]) usage(1);

const htmlPath = path.resolve(args.positional[0]);
if (!fs.existsSync(htmlPath)) {
  console.error("Error: file not found:", htmlPath);
  process.exit(1);
}

const pdfPath = path.resolve(
  args.positional[1] || htmlPath.replace(/\.html?$/i, "") + ".pdf"
);
const htmlDir = path.dirname(htmlPath);
const logoPath = resolveLogo(htmlDir, args.logo);
if (!logoPath) {
  console.error("Error: becamex-logo.png not found. Expected at:", DEFAULT_LOGO);
  process.exit(1);
}

const logoB64 = fs.readFileSync(logoPath).toString("base64");

let browser;
try {
  browser = await chromium.launch({ channel: "chrome", headless: true });
} catch {
  browser = await chromium.launch({ headless: true });
}

const page = await browser.newPage();
await page.goto("file://" + htmlPath, { waitUntil: "networkidle", timeout: 120000 });
await page.evaluate(() => document.fonts.ready);
await page.waitForTimeout(800);

// Prefer CLI → data attributes → subtitle / title → filename
const meta = await page.evaluate(() => {
  const body = document.body;
  const root = document.documentElement;
  const pick = (...sels) => {
    for (const s of sels) {
      const el = document.querySelector(s);
      if (el?.textContent?.trim()) return el.textContent.trim().replace(/\s+/g, " ");
    }
    return "";
  };
  return {
    dataTitle:
      body.getAttribute("data-pdf-title") ||
      root.getAttribute("data-pdf-title") ||
      "",
    dataOrg:
      body.getAttribute("data-pdf-org") ||
      root.getAttribute("data-pdf-org") ||
      "",
    subtitle: pick(".doc-subtitle"),
    titleTag: document.title || "",
    footerLabel: pick(".doc-footer > span:first-child"),
    metaLine: pick(".doc-meta"),
  };
});

const docTitle =
  args.title ||
  meta.dataTitle ||
  meta.subtitle ||
  meta.titleTag ||
  path.basename(htmlPath, path.extname(htmlPath));

const orgLine =
  args.org ||
  meta.dataOrg ||
  meta.footerLabel ||
  (meta.metaLine ? meta.metaLine.split("·")[0].trim() + " · Trung tâm chuyển đổi số" : "") ||
  "BECAMEX GROUP · Trung tâm chuyển đổi số";

const headerTemplate = `
<div style="width:100%; margin:0 10mm; padding-bottom:2mm; border-bottom:0.5pt solid rgba(220,68,5,0.35);
  display:flex; align-items:center; justify-content:space-between; font-size:8px; -webkit-print-color-adjust:exact;">
  <img src="data:image/png;base64,${logoB64}" style="height:28px; width:auto;" alt="BECAMEX GROUP" />
  <span style="font-family:Mitr,sans-serif; font-size:8px; color:#692a5b;">${escapeHtml(docTitle)}</span>
</div>`;

const footerTemplate = `
<div style="width:100%; margin:0 10mm; padding-top:2mm; border-top:0.5pt solid rgba(220,68,5,0.2);
  display:flex; justify-content:space-between; font-family:Mitr,sans-serif; font-size:7px; color:#989898;">
  <span>${escapeHtml(orgLine)}</span>
  <span>Trang <span class="pageNumber"></span> / <span class="totalPages"></span></span>
</div>`;

await page.pdf({
  path: pdfPath,
  format: "A4",
  printBackground: true,
  displayHeaderFooter: true,
  headerTemplate,
  footerTemplate,
  margin: { top: "22mm", right: "10mm", bottom: "16mm", left: "10mm" },
});

await browser.close();

const sizeKb = (fs.statSync(pdfPath).size / 1024).toFixed(0);
console.log("Logo:   ", logoPath);
console.log("Title:  ", docTitle);
console.log("Org:    ", orgLine);
console.log("PDF:    ", pdfPath, `(${sizeKb} KB)`);
