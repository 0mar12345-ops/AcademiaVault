"""Strips the solid black background out of assets/images/app_logo.png,
turning near-black pixels transparent, then regenerates every derived icon
size from the cleaned result. Re-run after replacing app_logo.png.
"""

import os

from PIL import Image

SOURCE = "assets/images/app_logo.png"
TOLERANCE = 20  # pixels with R, G, and B all below this are treated as background

OUTPUTS = [
    ("web/favicon.png", 64),
    ("web/icons/Icon-192.png", 192),
    ("web/icons/Icon-512.png", 512),
]


def strip_black_background(img: Image.Image) -> Image.Image:
    img = img.convert("RGBA")
    pixels = img.getdata()
    cleaned = [
        (r, g, b, 0) if r < TOLERANCE and g < TOLERANCE and b < TOLERANCE else (r, g, b, a)
        for r, g, b, a in pixels
    ]
    img.putdata(cleaned)
    return img


if __name__ == "__main__":
    root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    source_path = os.path.join(root, SOURCE)

    source = strip_black_background(Image.open(source_path))
    source.save(source_path)
    print(f"cleaned and saved {SOURCE} ({source.size[0]}x{source.size[1]}, {source.mode})")

    for rel_path, size in OUTPUTS:
        out_path = os.path.join(root, rel_path)
        os.makedirs(os.path.dirname(out_path), exist_ok=True)
        resized = source.resize((size, size), Image.LANCZOS)
        resized.save(out_path)
        print(f"wrote {rel_path} ({size}x{size})")
