#!/usr/bin/env python3
"""Gera a arte e os launcher icons Android do AID Presenter.

Requer Pillow (`python3 -m pip install Pillow`). Não é usado pelo app em
runtime; serve apenas para reproduzir os assets de branding.
"""

from pathlib import Path
from typing import Iterable

from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parents[1]
BRANDING = ROOT / "assets" / "branding"
RES = ROOT / "android" / "app" / "src" / "main" / "res"
SCALE = 2
CANVAS = 1024
SIZE = CANVAS * SCALE

BLUE = (37, 99, 235, 255)
BLUE_DARK = (29, 78, 216, 255)
BLUE_DEEP = (30, 64, 175, 255)
BLUE_LIGHT = (239, 246, 255, 255)
BLUE_MID = (147, 197, 253, 255)
WHITE = (255, 255, 255, 255)


def scaled(values: Iterable[float]) -> tuple[int, ...]:
    return tuple(round(value * SCALE) for value in values)


def rounded(draw: ImageDraw.ImageDraw, box, radius, **kwargs) -> None:
    draw.rounded_rectangle(scaled(box), radius=round(radius * SCALE), **kwargs)


def polygon(draw: ImageDraw.ImageDraw, points, **kwargs) -> None:
    draw.polygon([scaled(point) for point in points], **kwargs)


def line(draw: ImageDraw.ImageDraw, points, width, **kwargs) -> None:
    draw.line(
        [scaled(point) for point in points],
        width=round(width * SCALE),
        joint="curve",
        **kwargs,
    )


def background() -> Image.Image:
    image = Image.new("RGBA", (SIZE, SIZE))
    pixels = image.load()
    for y in range(SIZE):
        fraction = y / (SIZE - 1)
        color = tuple(
            round(BLUE[index] * (1 - fraction) + BLUE_DARK[index] * fraction)
            for index in range(3)
        ) + (255,)
        for x in range(SIZE):
            pixels[x, y] = color

    decoration = Image.new("RGBA", image.size)
    draw = ImageDraw.Draw(decoration)
    draw.ellipse(scaled((650, -230, 1190, 310)), fill=(255, 255, 255, 16))
    draw.ellipse(scaled((-250, 720, 330, 1300)), fill=(255, 255, 255, 12))
    return Image.alpha_composite(image, decoration)


def add_shadow(image: Image.Image, phone: bool = False) -> None:
    layer = Image.new("RGBA", image.size)
    draw = ImageDraw.Draw(layer)
    box = (190, 360, 450, 830) if phone else (320, 230, 830, 620)
    rounded(draw, (box[0], box[1] + 14, box[2], box[3] + 14), 46, fill=(15, 23, 42, 58))
    layer = layer.filter(ImageFilter.GaussianBlur(18 * SCALE))
    image.alpha_composite(layer)


def create_icon() -> Image.Image:
    image = background()
    draw = ImageDraw.Draw(image)

    # Ondas de conexão entre o controle e a tela.
    wireless = Image.new("RGBA", image.size)
    wireless_draw = ImageDraw.Draw(wireless)
    for box, width, alpha in (
        ((176, 188, 474, 486), 18, 190),
        ((222, 240, 424, 442), 16, 215),
    ):
        wireless_draw.arc(
            scaled(box),
            start=276,
            end=356,
            fill=(255, 255, 255, alpha),
            width=round(width * SCALE),
        )
    image.alpha_composite(wireless)

    # Tela de apresentação e base.
    add_shadow(image)
    draw = ImageDraw.Draw(image)
    rounded(draw, (500, 606, 650, 686), 18, fill=WHITE)
    rounded(draw, (446, 672, 704, 714), 20, fill=WHITE)
    rounded(draw, (320, 230, 830, 620), 46, fill=WHITE)
    rounded(draw, (352, 266, 798, 542), 26, fill=BLUE_LIGHT)
    # Marca de slide/play, visível mesmo em ícones pequenos.
    polygon(draw, ((535, 337), (535, 467), (655, 402)), fill=BLUE)
    rounded(draw, (398, 302, 490, 318), 8, fill=BLUE_MID)

    # Smartphone/controlador em primeiro plano.
    add_shadow(image, phone=True)
    draw = ImageDraw.Draw(image)
    rounded(draw, (190, 360, 450, 830), 48, fill=WHITE, outline=BLUE_DEEP, width=5 * SCALE)
    rounded(draw, (218, 424, 422, 724), 26, fill=BLUE_LIGHT)
    rounded(draw, (280, 386, 360, 398), 6, fill=BLUE_DEEP)
    # Slide atual no controle.
    rounded(draw, (246, 458, 394, 560), 18, fill=BLUE)
    polygon(draw, ((303, 484), (303, 534), (348, 509)), fill=WHITE)
    # Anterior, pausa e próximo.
    line(draw, ((274, 620), (250, 644), (274, 668)), 12, fill=BLUE_DARK)
    line(draw, ((366, 620), (390, 644), (366, 668)), 12, fill=BLUE_DARK)
    rounded(draw, (302, 620, 338, 668), 10, fill=BLUE_MID)
    rounded(draw, (280, 768, 360, 780), 6, fill=BLUE_MID)

    return image.resize((CANVAS, CANVAS), Image.Resampling.LANCZOS)


def save_png(image: Image.Image, path: Path, size: int) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    resized = image.resize((size, size), Image.Resampling.LANCZOS)
    resized.save(path, format="PNG", optimize=True)


def main() -> None:
    BRANDING.mkdir(parents=True, exist_ok=True)
    icon = create_icon()
    icon.save(BRANDING / "aid_presenter_logo_source.png", optimize=True)
    save_png(icon, BRANDING / "aid_presenter_icon_512.png", 512)

    legacy_sizes = {
        "mdpi": 48,
        "hdpi": 72,
        "xhdpi": 96,
        "xxhdpi": 144,
        "xxxhdpi": 192,
    }
    adaptive_sizes = {
        "mdpi": 108,
        "hdpi": 162,
        "xhdpi": 216,
        "xxhdpi": 324,
        "xxxhdpi": 432,
    }
    for density, size in legacy_sizes.items():
        directory = RES / f"mipmap-{density}"
        save_png(icon, directory / "ic_launcher.png", size)
        round_icon = icon.resize((size, size), Image.Resampling.LANCZOS)
        mask = Image.new("L", (size, size), 0)
        ImageDraw.Draw(mask).ellipse((0, 0, size - 1, size - 1), fill=255)
        round_icon.putalpha(mask)
        round_icon.save(directory / "ic_launcher_round.png", optimize=True)
        save_png(
            icon,
            directory / "ic_launcher_foreground.png",
            adaptive_sizes[density],
        )

    adaptive_dir = RES / "mipmap-anydpi-v26"
    adaptive_dir.mkdir(parents=True, exist_ok=True)
    for name in ("ic_launcher.xml", "ic_launcher_round.xml"):
        (adaptive_dir / name).write_text(
            """<?xml version=\"1.0\" encoding=\"utf-8\"?>
<adaptive-icon xmlns:android=\"http://schemas.android.com/apk/res/android\">
    <background android:drawable=\"@color/ic_launcher_background\" />
    <foreground android:drawable=\"@mipmap/ic_launcher_foreground\" />
</adaptive-icon>
""",
            encoding="utf-8",
        )
    values_dir = RES / "values"
    values_dir.mkdir(parents=True, exist_ok=True)
    (values_dir / "ic_launcher_colors.xml").write_text(
        """<?xml version=\"1.0\" encoding=\"utf-8\"?>
<resources>
    <color name=\"ic_launcher_background\">#2563EB</color>
</resources>
""",
        encoding="utf-8",
    )
    print(f"Logo e ícones gerados a partir de {BRANDING}")


if __name__ == "__main__":
    main()
