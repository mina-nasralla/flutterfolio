#!/usr/bin/env python3
"""
Styled Executive PDF Report & Diagram Renderer for FlutterFolio (v1.3.0)
Converts all generated Markdown (.md) reports, inventories, case studies, and
Mermaid (.mmd) flow diagrams into beautifully formatted A4 PDF documents alongside originals.

Features:
- Zero external Python Markdown packages required (built-in GFM Markdown parser)
- Accent-colored headings (H1/H2/H3), callout cards, and syntax-highlighted code blocks
- Styled GFM tables with dark headers, alternating row shading, and clean page-break guards
- Real vector SVG rendering of Mermaid diagrams (both embedded ```mermaid and standalone .mmd)
- Automatic relative image embedding (screenshots, responsive comparisons)
- Bidirectional Arabic RTL + English LTR typography support via Chromium HarfBuzz
"""

import os
import re
import sys
import html
import json
import base64
import argparse
import tempfile
import urllib.request
from pathlib import Path
from datetime import datetime

ARABIC_RE = re.compile(r'[\u0600-\u06FF\u0750-\u077F\u08A0-\u08FF]')
MERMAID_CDN = "https://cdn.jsdelivr.net/npm/mermaid@11/dist/mermaid.min.js"
MERMAID_FALLBACK_CDN = "https://cdn.jsdelivr.net/npm/mermaid@10/dist/mermaid.min.js"
MERMAID_CACHE = Path(tempfile.gettempdir()) / "flutterfolio_mermaid_v11.min.js"
MERMAID_CACHE_V10 = Path(tempfile.gettempdir()) / "flutterfolio_mermaid_v10.min.js"


def get_mermaid_script_tag():
    """Return an inline <script> containing cached mermaid.js, downloading once if needed."""
    for cache_path in (MERMAID_CACHE, MERMAID_CACHE_V10):
        if cache_path.exists() and cache_path.stat().st_size > 100000:
            try:
                js = cache_path.read_text(encoding="utf-8")
                return f"<script>{js}</script>"
            except Exception:
                pass
    for cdn_url, cache_path in ((MERMAID_CDN, MERMAID_CACHE), (MERMAID_FALLBACK_CDN, MERMAID_CACHE_V10)):
        try:
            req = urllib.request.Request(cdn_url, headers={"User-Agent": "FlutterFolio/1.3.0"})
            with urllib.request.urlopen(req, timeout=12) as resp:
                js = resp.read().decode("utf-8")
                cache_path.write_text(js, encoding="utf-8")
                return f"<script>{js}</script>"
        except Exception:
            continue
    # Offline graceful fallback to CDN script tag (no-op if offline)
    return f'<script src="{MERMAID_CDN}"></script>'


def has_arabic(text):
    return bool(ARABIC_RE.search(text or ""))


def is_mostly_arabic(text):
    if not text:
        return False
    ar_count = len(ARABIC_RE.findall(text))
    latin_count = len(re.findall(r'[A-Za-z]', text))
    return ar_count > latin_count


def resolve_image_src(src_raw, base_dir):
    """Resolve local image path to base64 data URI so Chromium PDF never drops images."""
    src = src_raw.strip().split()[0]
    if src.startswith("http://") or src.startswith("https://") or src.startswith("data:"):
        return src
    clean_src = src.replace("file:///", "").replace("file://", "")
    # Strip #anchor or ?query
    clean_src = clean_src.split("#")[0].split("?")[0]
    candidate = Path(clean_src) if os.path.isabs(clean_src) else (base_dir / clean_src).resolve()
    if candidate.exists() and candidate.is_file():
        ext = candidate.suffix.lower().lstrip(".")
        mime = {
            "png": "image/png",
            "jpg": "image/jpeg",
            "jpeg": "image/jpeg",
            "gif": "image/gif",
            "webp": "image/webp",
            "svg": "image/svg+xml",
        }.get(ext, "image/png")
        try:
            b64 = base64.b64encode(candidate.read_bytes()).decode("ascii")
            return f"data:{mime};base64,{b64}"
        except Exception:
            return candidate.as_uri()
    return src_raw


def format_inline(text, base_dir, in_table=False):
    """Convert inline Markdown formatting (images, links, code, bold, italic) to HTML."""
    code_slots = []
    tag_slots = []

    def _stash_code(m):
        code_slots.append(f"<code>{html.escape(m.group(1))}</code>")
        return f"@@CODE_{len(code_slots) - 1}@@"

    def _img_sub(m):
        alt = html.escape(m.group(1))
        uri = resolve_image_src(m.group(2), base_dir)
        cap = f'<div class="img-caption">{alt}</div>' if alt else ""
        cls = "cell-img-wrap" if in_table else "img-card"
        tag_slots.append(f'<div class="{cls}"><img src="{html.escape(uri)}" alt="{alt}">{cap}</div>')
        return f"@@TAG_{len(tag_slots) - 1}@@"

    def _link_sub(m):
        label = html.escape(m.group(1))
        raw_url = m.group(2).strip()
        if raw_url and not re.match(r'^(https?://|mailto:|tel:|file://|#)', raw_url, re.IGNORECASE):
            try:
                clean = raw_url.split("#")[0].split("?")[0]
                resolved = (Path(clean) if os.path.isabs(clean) else (base_dir / clean)).resolve()
                if resolved.exists():
                    raw_url = resolved.as_uri()
            except Exception:
                pass
        url = html.escape(raw_url)
        tag_slots.append(f'<a href="{url}">{label}</a>')
        return f"@@TAG_{len(tag_slots) - 1}@@"

    text = re.sub(r'`([^`]+)`', _stash_code, text)
    text = re.sub(r'!\[([^\]]*)\]\(([^)]+)\)', _img_sub, text)
    text = re.sub(r'\[([^\]]+)\]\(([^)]+)\)', _link_sub, text)

    text = html.escape(text)

    # Bold & Italic
    text = re.sub(r'\*\*([^*]+)\*\*', r'<strong>\1</strong>', text)
    text = re.sub(r'__([^_]+)__', r'<strong>\1</strong>', text)
    text = re.sub(r'(?<!\*)\*([^*]+)\*(?!\*)', r'<em>\1</em>', text)

    # Status pill highlights (e.g. PASS, FAIL, VERIFIED, 0 Overflows)
    text = re.sub(r'\b(PASS|PASSED|VERIFIED|SUCCESS|0 OVERFLOWS)\b', r'<span class="badge-pass">\1</span>', text)
    text = re.sub(r'\b(FAIL|FAILED|ERROR|BLOCKED)\b', r'<span class="badge-fail">\1</span>', text)

    # Restore code and tag slots
    for i, c_html in enumerate(code_slots):
        text = text.replace(f"@@CODE_{i}@@", c_html)
    for i, t_html in enumerate(tag_slots):
        text = text.replace(f"@@TAG_{i}@@", t_html)

    return text


def parse_table_row(line):
    stripped = line.strip()
    if stripped.startswith("|"):
        stripped = stripped[1:]
    if stripped.endswith("|"):
        stripped = stripped[:-1]
    return [cell.strip() for cell in stripped.split("|")]


def is_table_separator(line):
    cells = parse_table_row(line)
    if not cells:
        return False
    return all(re.match(r'^:?-{1,}:?$', c.replace(" ", "")) for c in cells if c or len(cells) == 1)


def parse_alignments(sep_line):
    aligns = []
    for c in parse_table_row(sep_line):
        c = c.replace(" ", "")
        if c.startswith(":") and c.endswith(":"):
            aligns.append("center")
        elif c.endswith(":"):
            aligns.append("right")
        elif c.startswith(":"):
            aligns.append("left")
        else:
            aligns.append("start")
    return aligns


def markdown_to_html(md_text, base_dir, strip_leading_h1=True):
    """Convert GFM Markdown (with Mermaid blocks, tables, alerts, lists, images) into clean HTML."""
    # Strip optional outer <div dir="rtl"> / </div> wrapper tags while preserving RTL awareness
    md_text = re.sub(r'</?div(?:\s+dir=["\'](?:rtl|ltr)["\'])?\s*>', '', md_text, flags=re.IGNORECASE)
    lines = md_text.splitlines()
    out = []
    i = 0
    n = len(lines)
    first_h1_skipped = False

    while i < n:
        line = lines[i]
        stripped = line.strip()

        # Blank line
        if not stripped:
            i += 1
            continue

        # Fenced Code Block or Mermaid Diagram
        if stripped.startswith("```"):
            lang = stripped[3:].strip().lower()
            i += 1
            code_lines = []
            while i < n and not lines[i].strip().startswith("```"):
                code_lines.append(lines[i])
                i += 1
            i += 1  # consume closing ```
            raw_code = "\n".join(code_lines)
            if lang == "mermaid":
                out.append(
                    f'<div class="diagram-card">'
                    f'<div class="diagram-badge">Flow &amp; Architecture Diagram</div>'
                    f'<div class="mermaid">\n{html.escape(raw_code)}\n</div>'
                    f'</div>'
                )
            else:
                lang_badge = f'<div class="code-lang">{html.escape(lang or "text")}</div>'
                out.append(
                    f'<div class="code-wrap">{lang_badge}<pre><code>{html.escape(raw_code)}</code></pre></div>'
                )
            continue

        # Horizontal Rule
        if re.match(r'^(\*{3,}|-{3,}|_{3,})$', stripped):
            out.append('<hr class="section-divider">')
            i += 1
            continue

        # Headings (# .. ####)
        hm = re.match(r'^(#{1,4})\s+(.+)$', stripped)
        if hm:
            level = len(hm.group(1))
            if strip_leading_h1 and level == 1 and not out and not first_h1_skipped:
                first_h1_skipped = True
                i += 1
                continue
            title_html = format_inline(hm.group(2), base_dir)
            dir_attr = ' dir="rtl"' if has_arabic(hm.group(2)) else ' dir="auto"'
            out.append(f'<h{level}{dir_attr}>{title_html}</h{level}>')
            i += 1
            continue

        # GFM Table (header + separator + rows)
        if "|" in stripped and i + 1 < n and "|" in lines[i + 1] and is_table_separator(lines[i + 1]):
            headers = parse_table_row(line)
            aligns = parse_alignments(lines[i + 1])
            i += 2
            rows = []
            while i < n and "|" in lines[i] and lines[i].strip():
                rows.append(parse_table_row(lines[i]))
                i += 1

            th_html = "".join(
                f'<th style="text-align:{aligns[idx] if idx < len(aligns) else "start"}">{format_inline(h, base_dir, in_table=True)}</th>'
                for idx, h in enumerate(headers)
            )
            tr_html = []
            has_img_cells = False
            for row in rows:
                cell_parts = []
                for idx in range(len(headers)):
                    cell_html = format_inline(row[idx] if idx < len(row) else "", base_dir, in_table=True)
                    if "<img " in cell_html:
                        has_img_cells = True
                    cell_parts.append(
                        f'<td style="text-align:{aligns[idx] if idx < len(aligns) else "start"}">{cell_html}</td>'
                    )
                tr_html.append(f'<tr>{"".join(cell_parts)}</tr>')
            wrap_cls = "table-wrap table-images" if has_img_cells else ("table-wrap table-wide" if len(headers) >= 6 else "table-wrap")
            table_has_ar = any(has_arabic(h) for h in headers) or any(has_arabic(c) for r in rows for c in r)
            table_dir = 'rtl' if table_has_ar else 'ltr'
            out.append(
                f'<div class="{wrap_cls}" dir="{table_dir}"><table dir="{table_dir}"><thead><tr>{th_html}</tr></thead><tbody>{"".join(tr_html)}</tbody></table></div>'
            )
            continue

        # Blockquote / Alert Callout
        if stripped.startswith(">"):
            bq_lines = []
            while i < n and lines[i].strip().startswith(">"):
                bq_lines.append(re.sub(r'^>\s?', '', lines[i].strip()))
                i += 1
            alert_type = "note"
            first_line = bq_lines[0] if bq_lines else ""
            am = re.match(r'^\[!(NOTE|TIP|IMPORTANT|WARNING|CAUTION)\]\s*(.*)$', first_line, re.IGNORECASE)
            if am:
                alert_type = am.group(1).lower()
                bq_lines[0] = am.group(2)
            bq_raw = "\n".join(bq_lines)
            bq_dir = 'rtl' if has_arabic(bq_raw) else 'ltr'
            body_html = "<br>".join(format_inline(l, base_dir) for l in bq_lines if l)
            out.append(f'<div class="callout callout-{alert_type}" dir="{bq_dir}">{body_html}</div>')
            continue

        # Lists (Unordered * / - or Ordered 1.)
        if re.match(r'^(\*|-|\d+\.)\s+', stripped):
            is_ordered = bool(re.match(r'^\d+\.\s+', stripped))
            tag = "ol" if is_ordered else "ul"
            items = []
            list_has_ar = False
            while i < n:
                cur = lines[i].strip()
                if is_ordered and re.match(r'^\d+\.\s+', cur):
                    content = re.sub(r'^\d+\.\s+', '', cur)
                    if has_arabic(content):
                        list_has_ar = True
                    li_dir = 'rtl' if has_arabic(content) else 'ltr'
                    items.append(f'<li dir="{li_dir}">{format_inline(content, base_dir)}</li>')
                    i += 1
                elif not is_ordered and re.match(r'^(\*|-)\s+', cur):
                    content = re.sub(r'^(\*|-)\s+', '', cur)
                    if has_arabic(content):
                        list_has_ar = True
                    li_dir = 'rtl' if has_arabic(content) else 'ltr'
                    items.append(f'<li dir="{li_dir}">{format_inline(content, base_dir)}</li>')
                    i += 1
                else:
                    break
            list_dir = 'rtl' if list_has_ar else 'ltr'
            out.append(f'<{tag} dir="{list_dir}">{"".join(items)}</{tag}>')
            continue

        # Paragraph
        para_lines = []
        while i < n:
            cur = lines[i].strip()
            if not cur or cur.startswith("#") or cur.startswith("```") or cur.startswith(">") or re.match(r'^(\*|-|\d+\.)\s+', cur) or re.match(r'^(\*{3,}|-{3,}|_{3,})$', cur):
                break
            if "|" in cur and i + 1 < n and is_table_separator(lines[i + 1]):
                break
            para_lines.append(cur)
            i += 1
        para_raw = " ".join(para_lines)
        if re.fullmatch(r'(?:\s*!\[[^\]]*\]\([^)]+\)\s*)+', para_raw):
            out.append(format_inline(para_raw, base_dir))
        else:
            dir_attr = ' dir="rtl"' if has_arabic(para_raw) else ' dir="auto"'
            out.append(f'<p{dir_attr}>{format_inline(para_raw, base_dir)}</p>')

    return "\n".join(out)


def build_styled_html_document(title, app_name, body_html, is_rtl=False, doc_subtitle="Flutter Engineering Portfolio Deliverable"):
    mermaid_script = get_mermaid_script_tag()
    dir_mode = "rtl" if is_rtl else "auto"
    date_str = datetime.now().strftime("%Y-%m-%d")

    return f"""<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<title>{html.escape(title)}</title>
{mermaid_script}
<style>
  @page {{
    size: A4;
    margin: 14mm 12mm 14mm 12mm;
  }}
  * {{ box-sizing: border-box; margin: 0; padding: 0; }}
  body {{
    font-family: "Segoe UI", Tahoma, -apple-system, BlinkMacSystemFont, Roboto, "Helvetica Neue", Arial, sans-serif;
    color: #1e293b;
    background: #ffffff;
    font-size: 10pt;
    line-height: 1.58;
    direction: {dir_mode};
  }}
  /* Cover Header Banner (no box-shadow/overflow clip to avoid Skia PDF rasterization) */
  .doc-banner {{
    background: linear-gradient(135deg, #0f172a 0%, #1e293b 100%);
    color: #f8fafc;
    border-radius: 10px;
    padding: 14px 18px;
    margin-bottom: 14px;
    border-top: 4px solid #38bdf8;
    direction: ltr;
    break-inside: avoid;
    page-break-inside: avoid;
  }}
  .banner-top {{
    display: flex;
    justify-content: space-between;
    align-items: center;
    margin-bottom: 6px;
  }}
  .app-pill {{
    background: rgba(56, 189, 248, 0.18);
    color: #38bdf8;
    border: 1px solid rgba(56, 189, 248, 0.35);
    padding: 2px 9px;
    border-radius: 999px;
    font-size: 8pt;
    font-weight: 700;
    letter-spacing: 0.3px;
  }}
  .doc-date {{
    color: #94a3b8;
    font-size: 8pt;
    font-family: Consolas, monospace;
  }}
  .doc-banner h1.cover-title {{
    color: #ffffff;
    font-size: 17pt;
    font-weight: 800;
    margin: 0 0 3px 0;
    padding: 0;
    border: none;
    background: none;
  }}
  .doc-banner p.cover-sub {{
    color: #cbd5e1;
    font-size: 9pt;
    margin: 0;
  }}

  /* Colored Executive Typography */
  h1 {{
    font-size: 14.5pt;
    font-weight: 800;
    color: #0f172a;
    margin: 16px 0 8px 0;
    padding: 5px 12px;
    background: #f0f9ff;
    border-inline-start: 4px solid #0284c7;
    border-radius: 4px;
    break-after: avoid;
    page-break-after: avoid;
  }}
  h2 {{
    font-size: 12.2pt;
    font-weight: 700;
    color: #0369a1;
    margin: 14px 0 7px 0;
    padding-bottom: 4px;
    border-bottom: 2px solid #e0f2fe;
    break-after: avoid;
    page-break-after: avoid;
  }}
  h3 {{
    font-size: 10.8pt;
    font-weight: 700;
    color: #4338ca;
    margin: 11px 0 5px 0;
    break-after: avoid;
    page-break-after: avoid;
  }}
  h4 {{
    font-size: 10pt;
    font-weight: 700;
    color: #0f766e;
    margin: 9px 0 4px 0;
    break-after: avoid;
    page-break-after: avoid;
  }}
  p {{
    margin-bottom: 8px;
    color: #334155;
  }}
  strong {{ color: #0f172a; font-weight: 700; }}
  a {{ color: #0284c7; text-decoration: none; border-bottom: 1px dotted #38bdf8; }}

  ul, ol {{
    margin: 6px 0 10px 0;
    padding-inline-start: 20px;
  }}
  li {{
    margin-bottom: 4px;
    color: #334155;
  }}
  code {{
    background: #f1f5f9;
    color: #be185d;
    padding: 1px 5px;
    border-radius: 4px;
    font-family: Consolas, "Courier New", monospace;
    font-size: 8.8pt;
    direction: ltr;
    unicode-bidi: isolate;
  }}

  /* Code Blocks */
  .code-wrap {{
    margin: 10px 0 13px 0;
    border-radius: 6px;
    border: 1px solid #1e293b;
    background: #0f172a;
    break-inside: avoid;
    page-break-inside: avoid;
    direction: ltr;
  }}
  .code-lang {{
    background: #1e293b;
    color: #38bdf8;
    font-size: 7.8pt;
    font-weight: 700;
    text-transform: uppercase;
    padding: 4px 10px;
    font-family: Consolas, monospace;
    border-bottom: 1px solid #334155;
  }}
  pre {{
    padding: 10px 12px;
    color: #e2e8f0;
    font-family: Consolas, "Courier New", monospace;
    font-size: 8.3pt;
    line-height: 1.48;
    white-space: pre-wrap;
    word-break: break-word;
  }}
  pre code {{
    background: transparent;
    color: inherit;
    padding: 0;
    font-size: inherit;
  }}

  /* Styled Tables (no box-shadow/overflow:hidden so inner PNGs stay native lossless XObjects) */
  .table-wrap {{
    margin: 10px 0 14px 0;
    border: 1px solid #cbd5e1;
    border-radius: 6px;
  }}
  table {{
    width: 100%;
    border-collapse: collapse;
    font-size: 9pt;
    table-layout: auto;
  }}
  .table-images table {{
    table-layout: auto;
  }}
  .table-wide table {{
    table-layout: fixed;
    font-size: 7.6pt;
  }}
  .table-wide th, .table-wide td {{
    padding: 5px 6px;
    overflow-wrap: anywhere;
    word-break: break-word;
  }}
  thead {{
    display: table-header-group;
  }}
  thead tr {{
    background: #0f172a;
    color: #f8fafc;
    border-bottom: 2px solid #38bdf8;
  }}
  th {{
    padding: 7px 9px;
    font-weight: 700;
    text-align: left;
  }}
  td {{
    padding: 7px 9px;
    border-bottom: 1px solid #e2e8f0;
    border-inline-end: 1px solid #f1f5f9;
    color: #334155;
    vertical-align: top;
  }}
  td:last-child {{
    border-inline-end: none;
  }}
  .table-images td {{
    padding: 5px 5px;
    vertical-align: middle;
    text-align: center;
  }}
  tbody tr:nth-child(even) {{
    background: #f8fafc;
  }}
  tbody tr {{
    break-inside: avoid;
    page-break-inside: avoid;
  }}

  /* Callouts */
  .callout {{
    margin: 10px 0;
    padding: 9px 12px;
    border-radius: 6px;
    font-size: 9.2pt;
    break-inside: avoid;
    page-break-inside: avoid;
    border-inline-start: 4px solid #0284c7;
    background: #f0f9ff;
    color: #0c4a6e;
  }}
  .callout-important {{ border-inline-start-color: #7c3aed; background: #f5f3ff; color: #4c1d95; }}
  .callout-warning, .callout-caution {{ border-inline-start-color: #d97706; background: #fffbeb; color: #78350f; }}
  .callout-tip {{ border-inline-start-color: #059669; background: #ecfdf5; color: #064e3b; }}

  /* Status Badges */
  .badge-pass {{
    background: #dcfce7;
    color: #166534;
    padding: 1px 6px;
    border-radius: 4px;
    font-weight: 700;
    font-size: 8.2pt;
  }}
  .badge-fail {{
    background: #fee2e2;
    color: #991b1b;
    padding: 1px 6px;
    border-radius: 4px;
    font-weight: 700;
    font-size: 8.2pt;
  }}

  /* Modern Mermaid Diagram Cards */
  .diagram-card {{
    margin: 10px 0 14px 0;
    padding: 12px 14px;
    background: #f8fafc;
    border: 1px solid #cbd5e1;
    border-top: 3px solid #4f46e5;
    border-radius: 10px;
    break-inside: avoid;
    page-break-inside: avoid;
    text-align: center;
    direction: ltr;
  }}
  .diagram-badge {{
    display: inline-block;
    background: #e0e7ff;
    color: #3730a3;
    font-size: 7.8pt;
    font-weight: 700;
    letter-spacing: 0.25px;
    padding: 2px 10px;
    border-radius: 999px;
    margin-bottom: 8px;
  }}
  .mermaid {{
    display: flex;
    justify-content: center;
    align-items: center;
  }}
  .mermaid svg {{
    max-width: 100% !important;
    display: block;
    margin: 0 auto;
  }}
  .mermaid .node rect,
  .mermaid .node polygon {{
    rx: 10px !important;
    ry: 10px !important;
    stroke-width: 1.75px !important;
  }}
  .mermaid .cluster rect {{
    rx: 12px !important;
    ry: 12px !important;
    fill: #ffffff !important;
    stroke: #cbd5e1 !important;
    stroke-dasharray: 4 3;
  }}
  .mermaid .edgePath .path {{
    stroke: #64748b !important;
    stroke-width: 1.7px !important;
  }}
  .mermaid .edgeLabel {{
    background-color: #ffffff !important;
    border-radius: 4px;
    padding: 1px 4px;
    font-weight: 600;
    font-size: 11px;
    color: #334155 !important;
  }}
  .mermaid .nodeLabel {{
    font-weight: 600;
    line-height: 1.35;
  }}

  /* Crisp Lossless Embedded Screenshots (zero CSS clip/filter/shadow triggers) */
  img {{
    image-rendering: high-quality;
  }}
  .img-card {{
    margin: 10px 0 14px 0;
    padding: 8px;
    background: #f8fafc;
    border: 1px solid #cbd5e1;
    border-radius: 6px;
    text-align: center;
    break-inside: avoid;
    page-break-inside: avoid;
  }}
  .img-card img {{
    max-width: 100%;
    max-height: 540px;
    width: auto;
    height: auto;
    border: 1px solid #cbd5e1;
    border-radius: 6px;
    display: block;
    margin: 0 auto;
  }}
  .cell-img-wrap {{
    margin: 0;
    padding: 2px;
    text-align: center;
    break-inside: avoid;
    page-break-inside: avoid;
  }}
  .cell-img-wrap img {{
    width: auto;
    max-width: 100%;
    max-height: 280px;
    height: auto;
    border: 1px solid #cbd5e1;
    border-radius: 6px;
    display: block;
    margin: 0 auto;
  }}
  .img-caption {{
    margin-top: 4px;
    font-size: 8pt;
    color: #475569;
    font-weight: 600;
  }}

  hr.section-divider {{
    border: none;
    height: 1.5px;
    background: linear-gradient(90deg, #38bdf8, #e2e8f0);
    margin: 12px 0;
  }}
  .chapter-break {{
    page-break-before: always;
  }}
</style>
</head>
<body>
  <div class="doc-banner">
    <div class="banner-top">
      <span class="app-pill">{html.escape(app_name)} &#8226; v1.3.0</span>
      <span class="doc-date">{date_str}</span>
    </div>
    <h1 class="cover-title">{html.escape(title)}</h1>
    <p class="cover-sub">{html.escape(doc_subtitle)}</p>
  </div>

  <main>
    {body_html}
  </main>

  <script>
    (async () => {{
      if (typeof mermaid !== 'undefined') {{
        try {{
          mermaid.initialize({{
            startOnLoad: false,
            theme: 'base',
            flowchart: {{
              curve: 'basis',
              padding: 14,
              nodeSpacing: 34,
              rankSpacing: 34,
              htmlLabels: true,
              useMaxWidth: true
            }},
            sequence: {{
              mirrorActors: false,
              boxMargin: 10,
              actorMargin: 40,
              useMaxWidth: true
            }},
            themeVariables: {{
              primaryColor: '#eef2ff',
              primaryTextColor: '#0f172a',
              primaryBorderColor: '#4f46e5',
              lineColor: '#475569',
              secondaryColor: '#f0f9ff',
              secondaryBorderColor: '#0284c7',
              tertiaryColor: '#ecfdf5',
              tertiaryBorderColor: '#10b981',
              edgeLabelBackground: '#ffffff',
              clusterBkg: '#ffffff',
              clusterBorder: '#cbd5e1',
              fontFamily: '"Segoe UI", Tahoma, sans-serif',
              fontSize: '14px'
            }}
          }});
          await mermaid.run({{ querySelector: '.mermaid' }});
          // Deterministically scale vector SVGs so .diagram-card never splits or overflows a single page
          const cards = document.querySelectorAll('.diagram-card');
          cards.forEach((card, idx) => {{
            const svg = card.querySelector('svg');
            if (!svg) return;
            const vb = svg.viewBox && svg.viewBox.baseVal;
            const maxH = idx === 0 ? 540 : 580;
            if (vb && vb.width > 0 && vb.height > 0) {{
              const availW = (card.clientWidth ? card.clientWidth - 28 : 620);
              const scale = Math.min(availW / vb.width, maxH / vb.height, 1.2);
              svg.setAttribute('width', String(Math.round(vb.width * scale)));
              svg.setAttribute('height', String(Math.round(vb.height * scale)));
              svg.style.maxWidth = '100%';
              svg.style.height = 'auto';
            }} else {{
              svg.style.maxHeight = maxH + 'px';
              svg.style.width = 'auto';
            }}
          }});
        }} catch (e) {{
          // Ignore mermaid runtime errors gracefully
        }}
      }}
      window.__MERMAID_DONE__ = true;
    }})();
  </script>
</body>
</html>"""


def render_html_to_pdf(page, html_str, output_pdf_path, title, app_name):
    temp_html = Path(tempfile.gettempdir()) / f"pdf_render_{os.getpid()}.html"
    temp_html.write_text(html_str, encoding="utf-8")
    try:
        page.goto(temp_html.as_uri(), wait_until="load")
        # Wait briefly for Mermaid SVGs if any diagrams exist
        try:
            page.wait_for_function("() => window.__MERMAID_DONE__ === true", timeout=6000)
        except Exception:
            pass
        page.wait_for_timeout(250)

        header_tpl = f'<div style="font-size:8px; color:#64748b; width:100%; padding:0 14mm; display:flex; justify-content:space-between; font-family:Segoe UI, sans-serif;"><span>{html.escape(app_name)}</span><span>{html.escape(title)}</span></div>'
        footer_tpl = '<div style="font-size:8px; color:#64748b; width:100%; padding:0 14mm; display:flex; justify-content:space-between; font-family:Segoe UI, sans-serif;"><span>Generated by FlutterFolio</span><span>Page <span class="pageNumber"></span> / <span class="totalPages"></span></span></div>'

        Path(output_pdf_path).parent.mkdir(parents=True, exist_ok=True)
        page.pdf(
            path=str(output_pdf_path),
            format="A4",
            print_background=True,
            display_header_footer=True,
            header_template=header_tpl,
            footer_template=footer_tpl,
            margin={"top": "14mm", "bottom": "14mm", "left": "12mm", "right": "12mm"},
        )
    finally:
        temp_html.unlink(missing_ok=True)


def infer_app_name(root_dir):
    cfg = Path(root_dir) / "interactive_demo" / "demo_config.json"
    if cfg.exists():
        try:
            d = json.loads(cfg.read_text(encoding="utf-8-sig"))
            if d.get("appName"):
                return str(d["appName"])
        except Exception:
            pass
    return "FlutterFolio"


def discover_source_files(root_dir):
    """Discover all .md and .mmd files inside portfolio_assets excluding dist/web build dirs."""
    root = Path(root_dir).resolve()
    skip_dirs = {"dist_gh_pages", "web", ".git", "node_modules"}
    targets = []
    for p in sorted(root.rglob("*")):
        if any(part in skip_dirs for part in p.relative_to(root).parts):
            continue
        if p.is_file() and p.suffix.lower() in {".md", ".mmd"}:
            targets.append(p)
    return targets


def format_doc_title(path):
    stem = path.stem.replace("_", " ").replace("-", " ")
    if stem.lower() == "readme":
        stem = path.parent.name.replace("_", " ") + " Overview"
    return stem.title()


def convert_all(root_dir, app_name=None, include_combined=True):
    root = Path(root_dir).resolve()
    app_name = app_name or infer_app_name(root)
    files = discover_source_files(root)
    if not files:
        print(f"[INFO] No .md or .mmd files found inside {root}")
        return 0

    from playwright.sync_api import sync_playwright
    combined_sections = []
    generated_count = 0

    with sync_playwright() as p:
        browser = p.chromium.launch(headless=True)
        page = browser.new_page(viewport={"width": 1280, "height": 900}, device_scale_factor=2)

        for src in files:
            raw_text = src.read_text(encoding="utf-8-sig")
            doc_title = format_doc_title(src)
            is_rtl = is_mostly_arabic(raw_text)
            if src.suffix.lower() == ".mmd":
                body_html = (
                    f'<div class="diagram-card">'
                    f'<div class="diagram-badge">Mermaid User Flow Diagram ({html.escape(src.name)})</div>'
                    f'<div class="mermaid">\n{html.escape(raw_text)}\n</div>'
                    f'</div>'
                )
            else:
                # Extract H1 as doc title if present (banner already displays it, so strip leading # H1)
                h1_match = re.search(r'^#\s+(.+)$', raw_text, flags=re.MULTILINE)
                if h1_match:
                    doc_title = re.sub(r'[*`]', '', h1_match.group(1)).strip()
                body_html = markdown_to_html(raw_text, src.parent, strip_leading_h1=True)

            out_pdf = src.with_suffix(".pdf")
            full_html = build_styled_html_document(doc_title, app_name, body_html, is_rtl=is_rtl)
            render_html_to_pdf(page, full_html, out_pdf, doc_title, app_name)
            generated_count += 1
            print(f"[PDF] {src.relative_to(root)} -> {out_pdf.relative_to(root)}")

            if include_combined:
                combined_sections.append(f'<section class="{"chapter-break" if combined_sections else ""}"><h2>{html.escape(doc_title)}</h2>{body_html}</section>')

        if include_combined and combined_sections:
            master_pdf = root / "Portfolio_Complete_Dossier.pdf"
            master_html = build_styled_html_document(
                f"{app_name} — Complete Engineering Portfolio Dossier",
                app_name,
                "\n".join(combined_sections),
                is_rtl=False,
                doc_subtitle="Unified Analysis, Flows, Responsive Audit, Case Study & Execution Reports",
            )
            render_html_to_pdf(page, master_html, master_pdf, f"{app_name} Complete Dossier", app_name)
            generated_count += 1
            print(f"[PDF MASTER] Portfolio_Complete_Dossier.pdf generated ({master_pdf.stat().st_size} bytes)")

        browser.close()

    print(f"[SUCCESS] Generated {generated_count} executive PDF document(s).")
    return generated_count


def main():
    parser = argparse.ArgumentParser(description="Styled Executive PDF Generator for Markdown & Mermaid")
    parser.add_argument("--root", default=".", help="Path to portfolio_assets directory")
    parser.add_argument("--app-name", default="", help="Override application display name")
    parser.add_argument("--no-combined", action="store_true", help="Skip creating Portfolio_Complete_Dossier.pdf")
    args = parser.parse_args()

    convert_all(args.root, app_name=args.app_name or None, include_combined=not args.no_combined)


if __name__ == "__main__":
    main()
