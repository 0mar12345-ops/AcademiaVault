"""Resizes assets/images/app_logo.png down to every size the app references
(favicon + PWA icons). Re-run whenever app_logo.png is replaced.
"""

import os

from PIL import Image

SOURCE = "assets/images/app_logo.png"

OUTPUTS = [
    ("web/favicon.png", 64),
    ("web/icons/Icon-192.png", 192),
    ("web/icons/Icon-512.png", 512),
]


def load_square(path: str) -> Image.Image:
    img = Image.open(path)
    has_alpha = img.mode in ("RGBA", "LA") or "transparency" in img.info
    img = img.convert("RGBA" if has_alpha else "RGB")

    w, h = img.size
    if w == h:
        return img

    # Non-square source: pad onto a square canvas instead of stretching.
    side = max(w, h)
    if has_alpha:
        pad_color = (0, 0, 0, 0)
    else:
        pad_color = img.getpixel((0, 0))
    canvas = Image.new(img.mode, (side, side), pad_color)
    canvas.paste(img, ((side - w) // 2, (side - h) // 2))
    return canvas


if __name__ == "__main__":
    root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    source = load_square(os.path.join(root, SOURCE))
    print(f"source: {SOURCE} ({source.size[0]}x{source.size[1]}, {source.mode})")

    for rel_path, size in OUTPUTS:
        out_path = os.path.join(root, rel_path)
        os.makedirs(os.path.dirname(out_path), exist_ok=True)
        resized = source.resize((size, size), Image.LANCZOS)
        resized.save(out_path)
        print(f"wrote {rel_path} ({size}x{size})")
