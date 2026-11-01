"""Generates the AcademiaVault monogram mark (merged "A"/"V" bowtie glyph)
and writes it out at every size the app references. Re-run after editing
the shape constants below to regenerate all four files in one pass.
"""

from PIL import Image, ImageDraw

PURPLE = (0x63, 0x66, 0xF1, 255)  # #6366F1
NAVY = (0x0A, 0x0F, 0x1E, 255)  # #0A0F1E

SUPERSAMPLE = 8
MARGIN_FRAC = 0.19   # empty space on each side, as a fraction of canvas size
WAIST_FRAC = 0.05    # half-width of the shared A/V vertex, as a fraction of mark width

OUTPUTS = [
    ("web/favicon.png", 64),
    ("web/icons/Icon-192.png", 192),
    ("web/icons/Icon-512.png", 512),
    ("assets/images/app_logo.png", 512),
]


def draw_mark(canvas_size: int) -> Image.Image:
    img = Image.new("RGBA", (canvas_size, canvas_size), NAVY)
    draw = ImageDraw.Draw(img)

    left = canvas_size * MARGIN_FRAC
    right = canvas_size * (1 - MARGIN_FRAC)
    top = canvas_size * MARGIN_FRAC
    bottom = canvas_size * (1 - MARGIN_FRAC)
    cx = canvas_size / 2
    cy = canvas_size / 2
    waist = (right - left) * WAIST_FRAC

    # Upper half flares open at the top and tapers to the shared centre
    # vertex -- the silhouette of a "V".
    v_half = [(left, top), (right, top), (cx + waist, cy), (cx - waist, cy)]

    # Lower half tapers from that same centre vertex and flares open at the
    # bottom -- the silhouette of an "A" peak. Because both halves share one
    # vertex, the A's peak and the V's point are literally the same point --
    # one continuous angular shape, not two overlapping letters.
    a_half = [(cx - waist, cy), (cx + waist, cy), (right, bottom), (left, bottom)]

    draw.polygon(v_half, fill=PURPLE)
    draw.polygon(a_half, fill=PURPLE)
    return img


def render(size: int) -> Image.Image:
    hi_res = draw_mark(size * SUPERSAMPLE)
    return hi_res.resize((size, size), Image.LANCZOS)


if __name__ == "__main__":
    import os

    root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    for rel_path, size in OUTPUTS:
        out_path = os.path.join(root, rel_path)
        os.makedirs(os.path.dirname(out_path), exist_ok=True)
        render(size).save(out_path)
        print(f"wrote {rel_path} ({size}x{size})")
