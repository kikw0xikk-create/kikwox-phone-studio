from pathlib import Path
import subprocess, shutil, tempfile
root = Path(__file__).resolve().parents[1]
assets = root / "Sources" / "Assets.xcassets"
out = assets / "AppIcon.appiconset" / "AppIcon.png"
out.parent.mkdir(parents=True, exist_ok=True)
with tempfile.TemporaryDirectory() as tmp:
    raw = Path(tmp) / "render.png"
    subprocess.run(["rsvg-convert", "-w", "1024", "-h", "1024", "-o", str(raw), str(root / "Design" / "KikwoxIcon.svg")], check=True)
    subprocess.run(["swift", str(root / "Design" / "RenderIcon.swift"), str(raw), str(out)], check=True)
brand = assets / "StudioLogo.imageset" / "StudioLogo.png"
brand.parent.mkdir(parents=True, exist_ok=True)
shutil.copyfile(out, brand)
