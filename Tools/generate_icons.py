#!/usr/bin/env python3
# Copyright (c) 2026 Samuel Yund.
# This Source Code Form is subject to the terms of the Mozilla Public License,
# v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
# license was not distributed with this file, see the LICENSE file at
# https://github.com/syund/ownship.

"""Draws the app icons, as Icon Composer files in App/, and the Settings previews in
App/Assets.xcassets.

Every icon is the same ownship chevron over one theme's scene. Each icon has two layers: the
scene, painted flat, and the chevron, which iOS 26 lights as glass. Each theme has three
palettes: light, dark (the home screen in Dark appearance) and tinted (grays that iOS tints one
color, brightest gray taking the most tint; iOS also builds the clear look from them). Xcode
flattens each icon into a plain one for iOS before 26.

Needs Pillow and NumPy. Run it in Docker so nothing lands on the host:
  docker run --rm -v "$PWD":/w -w /w python:3.12-slim \
    sh -c 'pip install -q pillow numpy && python Tools/generate_icons.py'
"""
import json
import math
import os
import random
import shutil
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

HERE = os.path.dirname(__file__)
APP = os.path.join(HERE, "..", "App")
ASSETS = os.path.join(APP, "Assets.xcassets")
S = 2048  # drawn at 2x, saved at 1024
LOOKS = ["light", "dark", "tinted"]


def hex_(h):
    h = h.lstrip("#")
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))


def gradient(stops, angle_deg=90):
    """stops: [(position 0-1, hex)]; angle 90 = top to bottom."""
    a = math.radians(angle_deg)
    yy, xx = np.mgrid[0:S, 0:S] / S - 0.5
    t = np.clip(xx * math.cos(a) + yy * math.sin(a) + 0.5, 0, 1)
    pos = [p for p, _ in stops]
    rgb = np.array([hex_(c) for _, c in stops], dtype=np.float32)
    out = np.stack([np.interp(t, pos, rgb[:, c]) for c in range(3)], -1)
    return Image.fromarray(out.round().astype(np.uint8))


def chevron(cx, cy, size):
    """The ownship symbol: a navigation arrow pointing up."""
    pts = [(0, -1), (.78, .92), (0, .52), (-.78, .92)]
    return [(cx + x * size, cy + y * size) for x, y in pts]


def ridge(draw, base, amp, fill, seed):
    rnd = random.Random(seed)
    pts, y = [], base
    for i in range(0, 41):
        y += rnd.uniform(-amp, amp)
        y = min(max(y, base - amp * 5), base + amp * 3)
        pts.append((S * i / 40, y))
    draw.polygon(pts + [(S, S), (0, S)], fill=fill)


def gull_wing(peak, dip, width, base):
    """The TWA Flight Center roof: two quadratic curves meeting in a shallow dip, `width`
    wide and centered, resting on y = base. Matches GullWing in Theme.swift."""
    h = width * 150 / 400
    x0, top = (S - width) / 2, base - h

    def quad(p0, c, p1, n=60):
        return [((1 - t) ** 2 * p0[0] + 2 * (1 - t) * t * c[0] + t ** 2 * p1[0],
                 (1 - t) ** 2 * p0[1] + 2 * (1 - t) * t * c[1] + t ** 2 * p1[1]) for t in (i / n for i in range(n + 1))]
    start, mid, end = (x0, base), (x0 + width * 0.5, top + h * dip), (x0 + width, base)
    return (quad(start, (x0 + width * 0.3, top + h * peak), mid)
            + quad(mid, (x0 + width * 0.7, top + h * peak), end)[1:])


# ---------- scenes: everything but the chevron, in one palette ----------

def blackbird(p):
    img = gradient(p["sky"])
    d = ImageDraw.Draw(img)
    for r in (420, 700, 980):
        d.ellipse([S / 2 - r, S / 2 - r, S / 2 + r, S / 2 + r], outline=hex_(p["rings"]), width=5)
    for line in ([(S / 2, 90), (S / 2, 330)], [(90, S / 2), (330, S / 2)], [(S - 330, S / 2), (S - 90, S / 2)]):
        d.line(line, fill=hex_(p["ticks"]), width=5)
    return img


def flight_center(p):
    img = gradient(p["sky"], 70)
    d = ImageDraw.Draw(img)
    width = S * 1.6  # wider than the icon, as in the app: the wingtips run off the edges
    d.polygon(gull_wing(0.133, 0.467, width, S), fill=hex_(p["cream"]))
    red = gull_wing(0.40, 0.667, width, S)
    d.polygon(red, fill=hex_(p["red"]))
    d.line(red, fill=hex_(p["brass"]), width=14)
    d.polygon(gull_wing(0.64, 0.84, width, S), fill=hex_(p["deep"]))
    return img


def golden_hour(p):
    """The chevron crosses the setting sun as a dark silhouette; the sun is sized so the
    chevron fills most of it and still reads at 60 px."""
    img = gradient(p["sky"])
    d = ImageDraw.Draw(img)
    cx, cy, r = S / 2, 960, 700
    d.ellipse([cx - r - 40, cy - r - 40, cx + r + 40, cy + r + 40], fill=hex_(p["halo"]))
    d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=hex_(p["sun"]))
    ridge(d, 1560, 40, hex_(p["ridge1"]), 3)
    ridge(d, 1700, 36, hex_(p["ridge2"]), 8)
    ridge(d, 1850, 30, hex_(p["ridge3"]), 12)
    return img


def aluminum(p):
    img = gradient(p["metal"], 55)
    d = ImageDraw.Draw(img, "RGBA")
    rnd = random.Random(7)  # the same brushing in every look
    for _ in range(900):
        y = rnd.randrange(S)
        shade = rnd.choice([(255, 255, 255, p["sheen"]), (0, 0, 0, 14)])
        d.line([(0, y), (S, y)], fill=shade, width=rnd.choice([1, 2, 3]))
    d.rectangle([0, 1380, S, 1470], fill=hex_(p["red"]))
    d.rectangle([0, 1490, S, 1510], fill=hex_(p["blue"]))
    for i in range(0, S, 160):
        d.ellipse([i + 60, 120, i + 84, 144], fill=hex_(p["rivets"]))
    return img


def sectional(p):
    img = Image.new("RGB", (S, S), hex_(p["paper"]))
    d = ImageDraw.Draw(img)
    for i in range(14):  # faint contour lines
        pts = [(x, 300 + i * 120 + 70 * math.sin(x / 260 + i * .6)) for x in range(0, S + 40, 40)]
        d.line(pts, fill=hex_(p["contours"]), width=4)
    d.polygon([(0, 1500), (700, 1380), (1400, 1560), (S, 1440), (S, S), (0, S)], fill=hex_(p["terrain"]))
    cx, cy = S / 2, S / 2
    # Class C as charted: two solid magenta rings. (A dashed ring would be Class D, which is
    # blue and never surrounds Class C.)
    for r in (760, 470):
        d.ellipse([cx - r, cy - r, cx + r, cy + r], outline=hex_(p["airspace"]), width=22)
    return img


# ---------- the icons ----------
# Each: the theme it belongs to, its scene, the chevron's center height and size, the chevron's shadow
# ("neutral", or "layer-color" for a glow), and a palette per look. `chevron` is the chevron's
# color. A dark palette equal to the light one means the light icon already suits Dark mode.

BLACKBIRD = dict(sky=[(0, "#05070A"), (1, "#141A22")], rings="#222A35", ticks="#3A4452", chevron="#FF7A1A")
GOLDEN_HOUR = dict(sky=[(0, "#1B2A5C"), (.42, "#6B4A8F"), (.78, "#F08A4B"), (1, "#FFD28A")],
                   halo="#FFC77A", sun="#FFE9B8", ridge1="#4A2B44", ridge2="#2C1A2E", ridge3="#150D18",
                   chevron="#1A0F1E")

ICONS = {
    "AppIcon": dict(theme="goldenHour", scene=golden_hour, at=(900, 540), shadow="none", palettes=dict(
        light=GOLDEN_HOUR,
        dark=GOLDEN_HOUR,
        # The sun is brightest, so it takes the tint; the chevron stays a dark cutout across it.
        tinted=dict(sky=[(0, "#0A0A0A"), (.78, "#2A2A2A"), (1, "#3C3C3C")], halo="#B4B4B4", sun="#E6E6E6",
                    ridge1="#262626", ridge2="#181818", ridge3="#0C0C0C", chevron="#141414"))),
    "AppIcon-Blackbird": dict(theme="blackbird", scene=blackbird, at=(S / 2, 560), shadow="layer-color", palettes=dict(
        light=BLACKBIRD,
        dark=BLACKBIRD,
        tinted=dict(sky=[(0, "#050505"), (1, "#141414")], rings="#2C2C2C", ticks="#444444", chevron="#FFFFFF"))),
    "AppIcon-FlightCenter": dict(theme="flightCenter", scene=flight_center, at=(700, 500), shadow="neutral", palettes=dict(
        light=dict(sky=[(0, "#D8142F"), (1, "#7A0A1C")], cream="#F3ECE2", red="#C8102E", brass="#D9B26F",
                   deep="#8C0A26", chevron="#F3ECE2"),
        # The terminal after dark: a black sky, the roof in brass, the chevron in the theme's red.
        dark=dict(sky=[(0, "#1C1416"), (1, "#050304")], cream="#D9B26F", red="#E0182F", brass="#F0CF8C",
                  deep="#8C0A26", chevron="#E0182F"),
        tinted=dict(sky=[(0, "#1A1A1A"), (1, "#080808")], cream="#6E6E6E", red="#303030", brass="#8C8C8C",
                    deep="#1C1C1C", chevron="#FFFFFF"))),
    "AppIcon-Aluminum": dict(theme="aluminum", scene=aluminum, at=(900, 540), shadow="neutral", palettes=dict(
        light=dict(metal=[(0, "#F1F4F6"), (.45, "#B2BBC3"), (.6, "#E4E8EB"), (1, "#8F99A2")], sheen=26,
                   red="#C8102E", blue="#1F3A5F", rivets="#99A0A8", chevron="#1F3A5F"),
        # Gunmetal, with the chevron in polished aluminum so it reads on the dark metal.
        dark=dict(metal=[(0, "#4C545C"), (.45, "#262C32"), (.6, "#3E454C"), (1, "#181C20")], sheen=10,
                  red="#B00E29", blue="#5C82B4", rivets="#5E666E", chevron="#E4E8EB"),
        tinted=dict(metal=[(0, "#262626"), (.45, "#121212"), (.6, "#202020"), (1, "#0A0A0A")], sheen=8,
                    red="#5A5A5A", blue="#3A3A3A", rivets="#303030", chevron="#FFFFFF"))),
    "AppIcon-Sectional": dict(theme="sectional", scene=sectional, at=(S / 2, 420), shadow="neutral", palettes=dict(
        light=dict(paper="#E7E1CF", contours="#D5CDB4", terrain="#C9D8B4", airspace="#9A2F6B", chevron="#1F4E8C"),
        # The chart as an EFB draws it at night: dark paper, the airspace and chevron lifted to read on it.
        dark=dict(paper="#1B1F26", contours="#272D35", terrain="#1F2B24", airspace="#C25A9C", chevron="#7FA8E6"),
        tinted=dict(paper="#0A0A0A", contours="#1A1A1A", terrain="#141414", airspace="#6A6A6A", chevron="#FFFFFF"))),
}


def write_json(path, data):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w") as f:
        json.dump(data, f, indent=2)
        f.write("\n")


def srgb(h):
    r, g, b = hex_(h)
    return f"srgb:{r / 255:.5f},{g / 255:.5f},{b / 255:.5f},1.00000"


def save_1024(img, path):
    img.resize((1024, 1024), Image.LANCZOS).save(path)


def write_icon(name, icon):
    """One Icon Composer document: the scene for each look, painted flat behind the glass
    chevron."""
    folder = os.path.join(APP, name + ".icon")
    shutil.rmtree(folder, ignore_errors=True)
    assets = os.path.join(folder, "Assets")
    os.makedirs(assets)
    pal = icon["palettes"]
    # Looks with the same palette share one scene image.
    scenes = []
    for look in LOOKS:
        if look == "light" or pal[look] != pal["light"]:
            save_1024(icon["scene"](pal[look]).convert("RGBA"), os.path.join(assets, f"scene-{look}.png"))
            scenes.append(look)
    cy, size = icon["at"]
    shape = Image.new("RGBA", (S, S), (255, 255, 255, 0))
    ImageDraw.Draw(shape).polygon(chevron(S / 2, cy, size), fill=(255, 255, 255, 255))
    save_1024(shape, os.path.join(assets, "chevron.png"))

    def spec(look):
        return {} if look == "light" else {"appearance": look}

    doc = {
        "fill": {"solid": srgb("#000000")},
        "groups": [
            {"name": "Chevron",
             "layers": [{"name": "Chevron", "image-name": "chevron.png",
                         "fill-specializations": [dict(spec(look), value={"solid": srgb(pal[look]["chevron"])})
                                                  for look in LOOKS]}],
             "shadow": {"kind": icon["shadow"], "opacity": 0.5},
             "translucency": {"enabled": False, "value": 0.0}},
            # The scene is the background: painted on, with no glass edge, highlight or shadow.
            {"name": "Scene",
             "layers": [{"name": "Scene", "glass": False,
                         "image-name-specializations": [dict(spec(look), value=f"scene-{look}.png")
                                                        for look in scenes]}],
             "shadow": {"kind": "none", "opacity": 0.0}, "specular": False,
             "translucency": {"enabled": False, "value": 0.0}},
        ],
        "supported-platforms": {"squares": ["iOS"]},
    }
    write_json(os.path.join(folder, "icon.json"), doc)


def write_preview(icon):
    """Settings shows flat previews in the light look: alternate icons cannot be loaded by name
    at runtime."""
    p = icon["palettes"]["light"]
    img = icon["scene"](p).convert("RGB")
    cy, size = icon["at"]
    if icon["shadow"] != "none":
        glow = hex_(p["chevron"]) + (90,) if icon["shadow"] == "layer-color" else (0, 0, 0, 100)
        layer = Image.new("RGBA", (S, S), (0, 0, 0, 0))
        ImageDraw.Draw(layer).polygon(chevron(S / 2 + 14, cy + 40, size), fill=glow)
        layer = layer.filter(ImageFilter.GaussianBlur(28))
        img.paste(layer, (0, 0), layer)
    ImageDraw.Draw(img).polygon(chevron(S / 2, cy, size), fill=hex_(p["chevron"]))
    folder = os.path.join(ASSETS, f"IconPreview-{icon['theme']}.imageset")
    shutil.rmtree(folder, ignore_errors=True)
    os.makedirs(folder)
    img.resize((240, 240), Image.LANCZOS).save(os.path.join(folder, "preview.png"))
    write_json(os.path.join(folder, "Contents.json"),
               {"images": [{"filename": "preview.png", "idiom": "universal", "scale": "1x"}],
                "info": {"author": "xcode", "version": 1}})


def main():
    for name, icon in ICONS.items():
        write_icon(name, icon)
        write_preview(icon)
        print("wrote", name)


if __name__ == "__main__":
    main()
