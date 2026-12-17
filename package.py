from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED

root = Path(__file__).resolve().parent
mods = root / "userdata/mods"
name = "ZomboidExperimentalMods"
with ZipFile(root / "docs/downloads" / (name + ".zip"), "w", ZIP_DEFLATED) as archive:
    for path in sorted((mods / name).rglob("*")):
        if path.is_file() and path.name != ".gitkeep":
            archive.write(path, path.relative_to(mods))
        elif path.is_dir() and path.name == "42.0":
            archive.write(path, path.relative_to(mods))
