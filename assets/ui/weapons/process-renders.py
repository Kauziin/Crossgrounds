"""Extract transparent white HUD icons from the Studio render sheets."""
import json
from pathlib import Path
from PIL import Image

root = Path(__file__).parent
manifest = json.loads((root / "render-manifest.json").read_text(encoding="utf-8"))
entries = {}
missing = []
atlases = [Image.new("RGBA", (1024, 1024)) for _ in range(4)]
pages = {}
for index, weapon in enumerate(manifest["ids"]):
    page_number = index // 36 + 1
    if page_number not in pages:
        pages[page_number] = Image.open(root / f"render-page-{page_number}.jpg").convert("L")
    col, row = index % 6, (index % 36) // 6
    mask = pages[page_number].crop((60 + col * 300, row * 180, 360 + col * 300, (row + 1) * 180))
    mask = mask.point(lambda value: 0 if value < 32 else min(255, round(value * 255 / 224)))
    bounds = mask.getbbox()
    if not bounds:
        missing.append(weapon)
        continue
    mask = mask.crop(bounds)
    scale = min(236 / mask.width, 108 / mask.height)
    mask = mask.resize(
        (max(1, round(mask.width * scale)), max(1, round(mask.height * scale))),
        Image.Resampling.LANCZOS,
    )
    icon = Image.new("RGBA", (256, 128))
    white = Image.new("RGBA", mask.size, (255, 255, 255, 255))
    white.putalpha(mask)
    icon.alpha_composite(white, ((256 - mask.width) // 2, (128 - mask.height) // 2))
    icon.save(root / f"{weapon}.png")
    atlas_index = len(entries) // 32
    x = (len(entries) % 4) * 256
    y = ((len(entries) % 32) // 4) * 128
    atlases[atlas_index].alpha_composite(icon, (x, y))
    entries[weapon] = {"atlas": atlas_index + 1, "x": x, "y": y, "width": 256, "height": 128}

for index, atlas in enumerate(atlases):
    atlas.save(root / f"weapon-atlas-{index + 1}.png")
manifest.update(entries=entries, missing=missing)
(root / "render-manifest.json").write_text(json.dumps(manifest, indent=2), encoding="utf-8")
print({"rendered": len(entries), "missing": missing})
