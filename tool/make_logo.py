#!/usr/bin/env python3
"""Draws the logo (a coin going into its slot, which reads as the b of budgetti)
into every icon and splash source of the app, so no picture is edited by hand.

    python3 tool/make_logo.py && dart run flutter_native_splash:create

The numbers are units of Android's 108 x 108 adaptive-icon grid and are the same
as in lib/core/widgets/launch_coin.dart, which moves the mark at launch: change
one, change both. The mark sits 2.5 right of the middle of its box on purpose:
the slot is heavy and the coin is round, so the box centred looked off to the left.

Needs Pillow."""

from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFilter

APP = Path(__file__).resolve().parent.parent
RES = APP / "android/app/src/main/res"
SS = 4  # supersampling

SLOT = (37.5, 27.0, 44.5, 81.0)
COIN = (57.5, 63.0, 18.0)  # its foot is the slot's foot: the b's baseline
NOTIFICATION = 0.76  # the mark in a notification's small circle needs more air

LIGHT, DARK = (232, 232, 229), (28, 28, 30)
AMBER = ((246, 192, 69), (236, 171, 36))


def draw(px, *, grid=108.0, scale=1.0, dark=False):
    """The mark on nothing, [px] wide, showing [grid] units of the 108."""
    n = px * SS
    k = n / grid * scale
    at = lambda v: n / 2 + (v - 54) * k
    out = Image.new("RGBA", (n, n))

    def mask(paint):
        m = Image.new("L", (n, n))
        paint(ImageDraw.Draw(m))
        return m

    def circle(dy=0.0, r=COIN[2]):
        x, y = at(COIN[0]), at(COIN[1] + dy)
        return mask(lambda d: d.ellipse((x - r * k, y - r * k, x + r * k, y + r * k), fill=255))

    def lay(rgb, m, alpha=1.0):
        layer = Image.new("RGBA", (n, n), (*rgb, 0))
        layer.putalpha(m.point(lambda v: round(v * alpha)))
        out.alpha_composite(layer)

    def ramp(top, bottom, y0, y1):
        g = Image.new("RGB", (1, n))
        for y in range(n):
            t = min(max((y - y0) / (y1 - y0), 0), 1)
            g.putpixel((0, y), tuple(round(a + (b - a) * t) for a, b in zip(top, bottom)))
        return g.resize((n, n))

    def fill(img, m):
        layer = img.convert("RGBA")
        layer.putalpha(m)
        out.alpha_composite(layer)

    # the coin, cut by the slot's edge
    shown = mask(lambda d: d.rectangle((at(SLOT[2]) - k * 0.5, 0, n, n), fill=255))
    cut = lambda m: ImageChops.multiply(m, shown)
    face = circle()
    lay((60, 40, 0), cut(circle(1.4).filter(ImageFilter.GaussianBlur(2 * k))), 0.28)
    fill(ramp(*AMBER, at(COIN[1] - COIN[2]), at(COIN[1] + COIN[2])), cut(face))
    lay((255, 255, 255), cut(ImageChops.subtract(face, circle(0.6))), 0.35)
    lay((150, 95, 0), cut(ImageChops.subtract(face, circle(-0.6))), 0.28)
    r = COIN[2] - 2.6
    lay((255, 255, 255), cut(ImageChops.subtract(circle(0.6, r + 0.55), circle(0.6, r))), 0.28)
    lay((140, 88, 0), cut(ImageChops.subtract(circle(0, r + 0.55), circle(0, r))), 0.32)
    shade = Image.new("L", (n, 1))
    for x in range(n):
        shade.putpixel((x, 0), round(255 * max(0, 1 - max(0, x - at(SLOT[2])) / (4.5 * k))))
    lay((90, 50, 0), cut(ImageChops.multiply(shade.resize((n, n)), face)), 0.42)

    # the slot: a hole, dark at its top edge and lit at its lower lip
    x0, y0, x1, y1 = map(at, SLOT)
    hole = lambda dy=0.0: mask(
        lambda d: d.rounded_rectangle((x0, y0 + dy * k, x1, y1 + dy * k), (x1 - x0) / 2, fill=255)
    )
    if not dark:
        lay((255, 255, 255), hole(0.8), 0.95)
    top, bottom = ((212, 212, 208), (248, 248, 245)) if dark else ((10, 10, 11), (36, 36, 39))
    fill(ramp(top, bottom, y0, y1), hole())
    inner = ImageChops.subtract(hole(), hole(1.5)).filter(ImageFilter.GaussianBlur(0.8 * k))
    lay((0, 0, 0), ImageChops.multiply(inner, hole()), 0.35 if dark else 0.9)
    return out.resize((px, px), Image.LANCZOS)


def on_body(px, radius=0.0, **kw):
    """The mark on the grey body: a whole icon, corners cut to [radius] (0..0.5)."""
    icon = Image.new("RGBA", (px, px), (*LIGHT, 255))
    icon.alpha_composite(draw(px, grid=72, **kw))
    if radius:
        n = px * SS
        m = Image.new("L", (n, n))
        ImageDraw.Draw(m).rounded_rectangle((0, 0, n - 1, n - 1), n * radius, fill=255)
        icon.putalpha(m.resize((px, px), Image.LANCZOS))
    return icon


def save(img, path):
    path.parent.mkdir(parents=True, exist_ok=True)
    img.save(path, optimize=True)


def main():
    for name, d in dict(ldpi=0.75, mdpi=1, hdpi=1.5, xhdpi=2, xxhdpi=3, xxxhdpi=4).items():
        to = RES / f"mipmap-{name}"
        save(on_body(round(48 * d), 0.27), to / "ic_launcher.png")
        save(on_body(round(48 * d), 0.5), to / "ic_launcher_round.png")
        if name != "ldpi":
            save(draw(round(108 * d)), to / "ic_launcher_foreground.png")
            save(draw(round(108 * d), scale=NOTIFICATION), to / "ic_app_foreground.png")

    # the splash sources, 4x of Android 12's 288 dp
    save(draw(1152), APP / "assets/icon/splash.png")
    save(draw(1152, dark=True), APP / "assets/icon/splash_dark.png")
    big = on_body(1024).convert("RGB")
    save(big, APP / "assets/icon/app_icon.png")

    ios = APP / "ios/Runner/Assets.xcassets/AppIcon.appiconset"
    for f in ios.glob("*.png"):
        with Image.open(f) as old:
            size = old.size
        save(big.resize(size, Image.LANCZOS), f)
    for f in [*(APP / "web/icons").glob("*.png"), APP / "web/favicon.png"]:
        with Image.open(f) as old:
            size = old.size
        save(big.resize(size, Image.LANCZOS), f)


if __name__ == "__main__":
    main()
