from __future__ import annotations

import re
from pathlib import Path

from PIL import Image, ImageOps


SITE_ROOT = Path(__file__).resolve().parents[1]
HTML_FILES = ("index.html", "project-yw.html", "vibe.html")
WIDTHS = (720, 1200)
WEBP_QUALITY = 82


def referenced_jpegs() -> list[Path]:
    references: set[Path] = set()
    pattern = re.compile(r'(?:src|data-full-src)="([^"]+\.jpe?g)"', re.IGNORECASE)
    for html_name in HTML_FILES:
        html = (SITE_ROOT / html_name).read_text(encoding="utf-8")
        for reference in pattern.findall(html):
            source = (SITE_ROOT / reference).resolve()
            if source.is_file() and SITE_ROOT in source.parents:
                references.add(source)
    return sorted(references)


def destination_for(source: Path, width: int) -> Path:
    relative = source.relative_to(SITE_ROOT / "images")
    return SITE_ROOT / "images" / "responsive" / relative.parent / f"{source.stem}-{width}.webp"


def convert(source: Path, width: int) -> tuple[Path, int, int]:
    destination = destination_for(source, width)
    destination.parent.mkdir(parents=True, exist_ok=True)
    with Image.open(source) as original:
        image = ImageOps.exif_transpose(original).convert("RGB")
        if image.width > width:
            height = round(image.height * width / image.width)
            image = image.resize((width, height), Image.Resampling.LANCZOS)
        image.save(
            destination,
            "WEBP",
            quality=WEBP_QUALITY,
            method=6,
            optimize=True,
        )
    return destination, image.width, image.height


def main() -> None:
    sources = referenced_jpegs()
    if not sources:
        raise SystemExit("No referenced JPEG images were found.")
    for source in sources:
        for width in WIDTHS:
            destination, actual_width, actual_height = convert(source, width)
            size_kb = destination.stat().st_size / 1024
            print(
                f"{destination.relative_to(SITE_ROOT)} "
                f"{actual_width}x{actual_height} {size_kb:.1f}KB"
            )


if __name__ == "__main__":
    main()
