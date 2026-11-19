"""Rebuild enemy sprite sheets from the Amiga blitter graphics and masks."""
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "Original/level1"
OUTPUT = ROOT / "assets/level1"
# Enemy palette shared by level 1 screen 7 and level 2 screens 1 and 5.
PALETTE = (0x000, 0xFFF, 0xAAC, 0x446, 0x5F0, 0x160, 0xF00, 0x222)


def export(name, width_words, height, frames, *, mask_name=None, output_name=None):
    graphics = (SOURCE / f"{name}.r").read_bytes()
    mask = (SOURCE / f"{mask_name or name}.mask").read_bytes()
    stride = width_words * 2
    # The last word in each bitplane row is blitter padding.
    width = (width_words - 1) * 16
    assert len(graphics) == len(mask) == frames * height * 3 * stride
    sheet = Image.new("RGBA", (width, height * frames))
    for y in range(sheet.height):
        for x in range(width):
            offset = y * 3 * stride + x // 8
            bit = 1 << (7 - x % 8)
            if mask[offset] & bit:
                index = sum(1 << plane for plane in range(3) if graphics[offset + plane * stride] & bit)
                color = PALETTE[index]
                rgb = tuple(((color >> shift) & 15) * 17 for shift in (8, 4, 0))
                sheet.putpixel((x, y), (*rgb, 255))
    sheet.save(OUTPUT / f"{output_name or name}.png", optimize=True)


if __name__ == "__main__":
    export("boss", 3, 27, 1)
    export("bosstent", 2, 26, 8)
    export("bosstentl", 3, 29, 8)
    export("bosstentr", 3, 29, 8)
    export("Trollie", 2, 64, 30, output_name="trollie")
    export("ElectroDown", 2, 31, 4, mask_name="Electrodown")
    export("ElectroUp", 2, 31, 4)
