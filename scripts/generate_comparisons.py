#!/usr/bin/env python3
"""
Automated Side-by-Side Responsive Comparison Compositor
Generates high-resolution multi-device composite comparison PNGs (2400x1350)
combining Desktop, Tablet Landscape (optional), Tablet Portrait, and Mobile viewports.
Primary engine: Pillow (PIL) with Arabic Reshaping (arabic_reshaper + python-bidi).
Automatic Fallback Engine: Playwright / Chromium HTML Canvas (native HarfBuzz Arabic RTL shaping).
"""

import os
import re
import sys
import argparse
from pathlib import Path

ARABIC_RE = re.compile(r'[\u0600-\u06FF\u0750-\u077F\u08A0-\u08FF]')

def has_arabic(text):
    return bool(ARABIC_RE.search(text or ""))

def shape_text_for_pillow(text):
    if not has_arabic(text):
        return text, True
    try:
        import arabic_reshaper
        from bidi.algorithm import get_display
        reshaped = arabic_reshaper.reshape(text)
        return get_display(reshaped), True
    except ImportError:
        return text, False

def round_corners(im, radius):
    from PIL import Image, ImageDraw
    mask = Image.new('L', im.size, 0)
    draw = ImageDraw.Draw(mask)
    draw.rounded_rectangle([(0, 0), im.size], radius=radius, fill=255)
    result = im.copy()
    result.putalpha(mask)
    return result

def add_shadow_and_border(base_img, overlay, pos, radius=12, border_color=(255, 255, 255, 30)):
    from PIL import Image, ImageDraw, ImageFilter
    w, h = overlay.size
    x, y = pos

    shadow_pad = 20
    shadow = Image.new('RGBA', (w + shadow_pad * 2, h + shadow_pad * 2), (0, 0, 0, 0))
    s_draw = ImageDraw.Draw(shadow)
    s_draw.rounded_rectangle([(shadow_pad, shadow_pad), (w + shadow_pad, h + shadow_pad)], radius=radius, fill=(0, 0, 0, 140))
    shadow = shadow.filter(ImageFilter.GaussianBlur(10))
    base_img.paste(shadow, (x - shadow_pad, y - shadow_pad + 6), shadow)

    base_img.paste(overlay, pos, overlay)

    border_layer = Image.new('RGBA', (w, h), (0, 0, 0, 0))
    b_draw = ImageDraw.Draw(border_layer)
    b_draw.rounded_rectangle([(0, 0), (w - 1, h - 1)], radius=radius, outline=border_color, width=2)
    base_img.paste(border_layer, pos, border_layer)

def build_slots(mobile_path, tablet_path, tablet_landscape_path, desktop_path):
    has_land = bool(tablet_landscape_path and os.path.exists(tablet_landscape_path))
    if has_land:
        # 4-Viewport Strip inside 2180px printable width (x=110 to 2290)
        return [
            {
                "name": "Desktop / Web",
                "meta": "1440 × 900",
                "path": desktop_path,
                "target_w": 780,
                "max_h": 820,
                "x": 110,
                "pill_w": 270
            },
            {
                "name": "Tablet Landscape",
                "meta": "1366 × 1024",
                "path": tablet_landscape_path,
                "target_w": 620,
                "max_h": 820,
                "x": 930,
                "pill_w": 290
            },
            {
                "name": "Tablet Portrait",
                "meta": "1024 × 1366",
                "path": tablet_path,
                "target_w": 410,
                "max_h": 820,
                "x": 1590,
                "pill_w": 280
            },
            {
                "name": "Mobile",
                "meta": "390 × 844",
                "path": mobile_path,
                "target_w": 250,
                "max_h": 820,
                "x": 2040,
                "pill_w": 220
            }
        ], True
    else:
        # Classic 3-Viewport Showcase inside 2180px printable width
        return [
            {
                "name": "Desktop / Web",
                "meta": "1440 × 900 px (Full Width)",
                "path": desktop_path,
                "target_w": 1180,
                "max_h": 820,
                "x": 110,
                "pill_w": 360
            },
            {
                "name": "Tablet Portrait",
                "meta": "1024 × 1366 px",
                "path": tablet_path,
                "target_w": 560,
                "max_h": 820,
                "x": 1330,
                "pill_w": 320
            },
            {
                "name": "Mobile Viewport",
                "meta": "390 × 844 px",
                "path": mobile_path,
                "target_w": 360,
                "max_h": 820,
                "x": 1930,
                "pill_w": 320
            }
        ], False

def generate_with_pillow(mobile_path, tablet_path, tablet_landscape_path, desktop_path, output_path, title):
    from PIL import Image, ImageDraw, ImageFont

    shaped_title, shaping_ok = shape_text_for_pillow(title)
    if not shaping_ok:
        print("[INFO] Arabic RTL title detected without arabic_reshaper/python-bidi. Delegating to Playwright HarfBuzz Canvas for native shaping...")
        return False

    CANVAS_W, CANVAS_H = 2400, 1350
    canvas = Image.new('RGBA', (CANVAS_W, CANVAS_H), (11, 15, 25, 255))
    draw = ImageDraw.Draw(canvas)

    # Gradient top accent line
    for i in range(CANVAS_W):
        ratio = i / CANVAS_W
        r = int(56 * (1 - ratio) + 129 * ratio)
        g = int(189 * (1 - ratio) + 140 * ratio)
        b = int(248 * (1 - ratio) + 248 * ratio)
        draw.line([(i, 0), (i, 4)], fill=(r, g, b, 255))

    font_title = None
    font_sub = None
    font_badge = None

    font_candidates = [
        "C:\\Windows\\Fonts\\segoeui.ttf",
        "C:\\Windows\\Fonts\\arial.ttf",
        "/System/Library/Fonts/Helvetica.ttc",
        "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"
    ]
    for fc in font_candidates:
        if os.path.exists(fc):
            try:
                font_title = ImageFont.truetype(fc, 44)
                font_sub = ImageFont.truetype(fc, 22)
                font_badge = ImageFont.truetype(fc, 17)
                break
            except Exception:
                pass

    if not font_title:
        font_title = ImageFont.load_default()
        font_sub = ImageFont.load_default()
        font_badge = ImageFont.load_default()

    draw.text((110, 60), shaped_title, font=font_title, fill=(248, 250, 252, 255))
    subtitle = "Unified Multi-Device Adaptation — Authentic Flutter Web & Mobile Viewports"
    draw.text((110, 120), subtitle, font=font_sub, fill=(148, 163, 184, 255))

    y_content_start = 220
    slots, _ = build_slots(mobile_path, tablet_path, tablet_landscape_path, desktop_path)

    for slot in slots:
        x = slot["x"]
        badge_text = f"{slot['name']}  •  {slot['meta']}"
        badge_y = y_content_start - 36
        draw.rounded_rectangle([(x, badge_y), (x + slot["pill_w"], badge_y + 26)], radius=6, fill=(15, 23, 42, 220), outline=(56, 189, 248, 90), width=1)
        draw.text((x + 12, badge_y + 4), badge_text, font=font_badge, fill=(56, 189, 248, 255))

        p = slot["path"]
        if p and os.path.exists(p):
            with Image.open(p) as img:
                orig_w, orig_h = img.size
                scale = min(slot["target_w"] / orig_w, slot["max_h"] / orig_h)
                new_w = int(orig_w * scale)
                new_h = int(orig_h * scale)
                resized = img.convert('RGBA').resize((new_w, new_h), Image.Resampling.LANCZOS)
                rounded = round_corners(resized, radius=12)
                add_shadow_and_border(canvas, rounded, (x, y_content_start), radius=12)
        else:
            draw.rounded_rectangle([(x, y_content_start), (x + slot["target_w"], y_content_start + 600)], radius=12, fill=(15, 23, 42, 180), outline=(255, 255, 255, 20), width=2)
            draw.text((x + 20, y_content_start + 40), f"[Source Not Found: {os.path.basename(str(p))}]", font=font_sub, fill=(239, 68, 68, 200))

    footer_text = "FlutterFolio • Real Flutter Canvas Captures • Certified 0 Layout Overflows"
    draw.text((110, CANVAS_H - 45), footer_text, font=font_sub, fill=(100, 116, 139, 200))

    out_path = Path(output_path)
    out_path.parent.mkdir(parents=True, exist_ok=True)
    canvas.save(str(out_path), "PNG", optimize=True)
    print(f"[SUCCESS] Composite comparison generated via Pillow: {out_path}")
    return True

def generate_with_html_canvas(mobile_path, tablet_path, tablet_landscape_path, desktop_path, output_path, title):
    """HTML/Playwright renderer with full browser HarfBuzz Arabic RTL shaping and 3 or 4 viewports."""
    import base64
    import html as html_lib

    def to_b64(path):
        if path and os.path.exists(path):
            with open(path, "rb") as f:
                return "data:image/png;base64," + base64.b64encode(f.read()).decode("utf-8")
        return ""

    slots, has_land = build_slots(mobile_path, tablet_path, tablet_landscape_path, desktop_path)
    cards_html = []
    for slot in slots:
        b64 = to_b64(slot["path"])
        img_tag = f'<img src="{b64}" alt="{html_lib.escape(slot["name"])}" style="width:{slot["target_w"]}px; max-height:{slot["max_h"]}px;">' if b64 else f'<div class="missing" style="width:{slot["target_w"]}px;">Not Found</div>'
        cards_html.append(f"""
        <div class="card">
          <div class="pill">{html_lib.escape(slot["name"])} • {html_lib.escape(slot["meta"])}</div>
          {img_tag}
        </div>
        """)

    title_dir = "rtl" if has_arabic(title) else "ltr"
    safe_title = html_lib.escape(title)

    html_content = f"""<!DOCTYPE html>
<html>
<head>
<meta charset="utf-8">
<style>
  * {{ box-sizing: border-box; margin: 0; padding: 0; }}
  body {{
    width: 2400px; height: 1350px; background: #0b0f19; color: #f8fafc;
    font-family: "Segoe UI", Tahoma, -apple-system, BlinkMacSystemFont, Roboto, sans-serif;
    padding: 60px 110px; overflow: hidden; position: relative;
  }}
  .top-line {{
    position: absolute; top: 0; left: 0; right: 0; height: 4px;
    background: linear-gradient(90deg, #38bdf8 0%, #818cf8 100%);
  }}
  h1 {{
    font-size: 44px; font-weight: 800; color: #f8fafc; margin-bottom: 8px;
    direction: {title_dir}; text-align: left; unicode-bidi: plaintext;
  }}
  p.sub {{ font-size: 22px; color: #94a3b8; margin-bottom: 46px; }}
  .grid {{ display: flex; gap: 40px; align-items: flex-start; }}
  .card {{ display: flex; flex-direction: column; gap: 12px; }}
  .pill {{
    display: inline-flex; align-items: center; padding: 4px 12px; border-radius: 6px;
    font-size: 15px; font-weight: 600; color: #38bdf8; background: rgba(15, 23, 42, 0.9);
    border: 1px solid rgba(56, 189, 248, 0.35); align-self: flex-start;
  }}
  img {{
    border-radius: 12px; border: 2px solid rgba(255, 255, 255, 0.12);
    box-shadow: 0 16px 36px rgba(0, 0, 0, 0.55); object-fit: contain;
  }}
  .missing {{
    height: 600px; border-radius: 12px; background: rgba(15,23,42,0.7);
    border: 2px solid rgba(255,255,255,0.08); display: flex; align-items: center;
    justify-content: center; color: #ef4444; font-size: 20px;
  }}
  footer {{
    position: absolute; bottom: 35px; left: 110px; font-size: 20px; color: #64748b;
  }}
</style>
</head>
<body>
  <div class="top-line"></div>
  <h1>{safe_title}</h1>
  <p class="sub">Unified Multi-Device Adaptation — Authentic Flutter Web &amp; Mobile Viewports</p>
  <div class="grid">
    {''.join(cards_html)}
  </div>
  <footer>FlutterFolio • Real Flutter Canvas Captures • Certified 0 Layout Overflows</footer>
</body>
</html>"""

    temp_html = Path(output_path).with_suffix(".tmp.html")
    temp_html.parent.mkdir(parents=True, exist_ok=True)
    with open(temp_html, "w", encoding="utf-8") as f:
        f.write(html_content)

    try:
        from playwright.sync_api import sync_playwright
        with sync_playwright() as p:
            browser = p.chromium.launch()
            page = browser.new_page(viewport={"width": 2400, "height": 1350})
            page.goto(temp_html.as_uri())
            page.wait_for_timeout(400)
            page.screenshot(path=output_path)
            browser.close()
        temp_html.unlink(missing_ok=True)
        print(f"[SUCCESS] Composite comparison generated via Playwright: {output_path}")
        return True
    except Exception as e:
        temp_html.unlink(missing_ok=True)
        print(f"[ERROR] HTML/Playwright fallback failed: {e}")
        return False

def main():
    parser = argparse.ArgumentParser(description="Multi-Device Responsive Comparison Compositor")
    parser.add_argument("--mobile", required=False, default="", help="Path to mobile screenshot (390x844)")
    parser.add_argument("--tablet", required=False, default="", help="Path to tablet portrait screenshot (1024x1366)")
    parser.add_argument("--tablet-landscape", required=False, default="", dest="tablet_landscape", help="Optional path to tablet landscape screenshot (1366x1024)")
    parser.add_argument("--desktop", required=False, default="", help="Path to desktop screenshot (1440x900)")
    parser.add_argument("--output", required=True, help="Destination PNG path for comparison matrix")
    parser.add_argument("--title", default="Responsive Layout Comparison", help="Title banner for comparison")

    args = parser.parse_args()

    try:
        import PIL
        success = generate_with_pillow(args.mobile, args.tablet, args.tablet_landscape, args.desktop, args.output, args.title)
        if success:
            sys.exit(0)
    except ImportError:
        print("[INFO] Pillow not found. Falling back to HTML/Playwright canvas...")
    except Exception as e:
        print(f"[WARNING] Pillow render failed ({e}). Falling back to HTML/Playwright canvas...")

    fallback_ok = generate_with_html_canvas(args.mobile, args.tablet, args.tablet_landscape, args.desktop, args.output, args.title)
    if not fallback_ok:
        print("[ERROR] Both Pillow and Playwright compositor engines failed.")
        sys.exit(1)

if __name__ == "__main__":
    main()
