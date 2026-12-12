#!/usr/bin/env python3
"""Altare 데스크톱용 자산 생성기 — 배경화면 1장 + 독 아이콘 5개(터미널/내 파일/메모장/시스템 정보/메뉴)."""
import math, os
from PIL import Image, ImageDraw, ImageFilter, ImageFont

OUT = os.path.dirname(os.path.abspath(__file__))

def lerp(a, b, t):
    return tuple(int(round(a[i] + (b[i] - a[i]) * t)) for i in range(3))

def wallpaper(w=1280, h=800):
    top, bottom = (18, 20, 38), (52, 32, 74)
    img = Image.new("RGB", (w, h))
    d = ImageDraw.Draw(img)
    for y in range(h):
        d.line([(0, y), (w, y)], fill=lerp(top, bottom, y / (h - 1)))
    # 부드러운 빛무리 두 개 (맥 배경화면 느낌)
    glow = Image.new("RGB", (w, h), (0, 0, 0))
    g = ImageDraw.Draw(glow)
    def blob(cx, cy, r, color, strength):
        for i in range(10, 0, -1):
            rr = r * i / 10.0
            a = strength * (1 - i / 11.0) ** 1.6
            col = tuple(int(c * a) for c in color)
            g.ellipse([cx - rr, cy - rr, cx + rr, cy + rr], fill=col)
    blob(int(w * 0.26), int(h * 0.30), int(w * 0.55), (60, 120, 235), 0.85)
    blob(int(w * 0.78), int(h * 0.72), int(w * 0.60), (170, 80, 220), 0.70)
    blob(int(w * 0.55), int(h * 0.10), int(w * 0.45), (40, 200, 210), 0.35)
    glow = glow.filter(ImageFilter.GaussianBlur(80))
    img = Image.blend(img, Image.new("RGB", (w, h), (0, 0, 0)), 0.0)
    base = img.convert("RGB")
    glow = glow.convert("RGB")
    out = Image.new("RGB", (w, h))
    px_b, px_g, px_o = base.load(), glow.load(), out.load()
    for y in range(h):
        for x in range(w):
            b, gg = px_b[x, y], px_g[x, y]
            px_o[x, y] = (
                min(255, b[0] + gg[0]),
                min(255, b[1] + gg[1]),
                min(255, b[2] + gg[2]),
            )
    # 아래쪽 살짝 어둡게 (독 가독성)
    shade = Image.new("L", (w, h), 0)
    sd = ImageDraw.Draw(shade)
    for y in range(int(h * 0.72), h):
        t = (y - h * 0.72) / (h * 0.28)
        sd.line([(0, y), (w, y)], fill=int(90 * t))
    black = Image.new("RGB", (w, h), (0, 0, 0))
    out = Image.composite(black, out, shade)
    out.save(os.path.join(OUT, "wall.png"), optimize=True)
    print("wall.png", os.path.getsize(os.path.join(OUT, "wall.png")))

def rounded(size, radius, fill):
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.rounded_rectangle([0, 0, size - 1, size - 1], radius=radius, fill=fill)
    return img, d

def font(size, bold=False):
    for p in ["/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf" if bold else "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"]:
        if os.path.exists(p):
            return ImageFont.truetype(p, size)
    return ImageFont.load_default()

S = 160
def icon_terminal():
    img, d = rounded(S, 34, (32, 34, 40, 255))
    d.rounded_rectangle([0, 0, S - 1, S - 1], radius=34, outline=(90, 92, 100, 255), width=2)
    d.line([(48, 56), (80, 80), (48, 104)], fill=(120, 220, 140, 255), width=11, joint="curve")
    d.rounded_rectangle([96, 92, 128, 106], radius=4, fill=(225, 228, 234, 255))
    return img

def icon_files():
    img, d = rounded(S, 34, (24, 78, 160, 255))
    d.rounded_rectangle([0, 0, S - 1, S - 1], radius=34, outline=(120, 170, 240, 255), width=2)
    d.rounded_rectangle([26, 52, 134, 122], radius=10, fill=(226, 236, 250, 255))
    d.rounded_rectangle([26, 40, 78, 62], radius=8, fill=(226, 236, 250, 255))
    d.rounded_rectangle([42, 78, 118, 84], radius=3, fill=(150, 170, 200, 255))
    d.rounded_rectangle([42, 94, 100, 100], radius=3, fill=(150, 170, 200, 255))
    return img

def icon_notes():
    img, d = rounded(S, 34, (222, 176, 60, 255))
    d.rounded_rectangle([0, 0, S - 1, S - 1], radius=34, outline=(250, 220, 130, 255), width=2)
    d.rounded_rectangle([32, 34, 128, 126], radius=10, fill=(255, 252, 240, 255))
    for i, y in enumerate(range(56, 112, 16)):
        d.rounded_rectangle([46, y, 114 - i * 8, y + 6], radius=3, fill=(120, 110, 90, 255))
    return img

def icon_sysinfo():
    img, d = rounded(S, 34, (48, 52, 66, 255))
    d.rounded_rectangle([0, 0, S - 1, S - 1], radius=34, outline=(120, 126, 150, 255), width=2)
    bars = [(46, 96, 62), (72, 72, 62), (98, 50, 62), (124, 84, 62)]
    for x, top, w in bars:
        d.rounded_rectangle([x, top, x + w - 34, 118], radius=4, fill=(120, 200, 250, 255))
    return img

def icon_menu():
    img, d = rounded(S, 34, (44, 46, 56, 255))
    d.rounded_rectangle([0, 0, S - 1, S - 1], radius=34, outline=(110, 112, 124, 255), width=2)
    for y in (54, 78, 102):
        d.rounded_rectangle([40, y, 120, y + 8], radius=4, fill=(230, 232, 238, 255))
    return img

def icon_power():
    img, d = rounded(S, 34, (60, 30, 34, 255))
    d.rounded_rectangle([0, 0, S - 1, S - 1], radius=34, outline=(200, 90, 90, 255), width=2)
    d.arc([44, 40, 116, 112], start=300, end=240, fill=(240, 140, 140, 255), width=10)
    d.rectangle([76, 34, 84, 74], fill=(240, 140, 140, 255))
    return img

wallpaper()
for name, fn in [("icon-terminal", icon_terminal), ("icon-files", icon_files),
                 ("icon-notes", icon_notes), ("icon-sysinfo", icon_sysinfo),
                 ("icon-menu", icon_menu), ("icon-power", icon_power)]:
    p = os.path.join(OUT, name + ".png")
    fn().save(p, optimize=True)
    print(name + ".png", os.path.getsize(p))
