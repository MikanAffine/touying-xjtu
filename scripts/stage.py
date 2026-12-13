"""Stage a preview package or install an @local copy. Requires Python 3.11+."""
import argparse
import os
from pathlib import Path
import shutil
import sys
import tempfile
import tomllib

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("--install-local", action="store_true", help="Install for the current user")
parser.add_argument("--update", action="store_true", help="Replace files in an existing local version")
args = parser.parse_args()
if args.update and not args.install_local:
    parser.error("--update requires --install-local")

def package_path():
    if os.environ.get("TYPST_PACKAGE_PATH"):
        return Path(os.environ["TYPST_PACKAGE_PATH"])
    if sys.platform == "win32":
        data = Path(os.environ["APPDATA"])
    elif sys.platform == "darwin":
        data = Path.home() / "Library/Application Support"
    else:
        data = Path(os.environ.get("XDG_DATA_HOME") or Path.home() / ".local/share")
    return data / "typst/packages"

root = Path(__file__).resolve().parents[1]
manifest = tomllib.loads((root / "typst.toml").read_text(encoding="utf-8"))
pkg = manifest["package"]
template = manifest["template"]
name, version = pkg["name"], pkg["version"]
namespace = "local" if args.install_local else "preview"
spec = f"@{namespace}/{name}:{version}"
local = root / ".local"
local.mkdir(exist_ok=True)
stage = Path(tempfile.mkdtemp(prefix="stage-", dir=local))
target = stage / namespace / name / version
target.mkdir(parents=True)
for file in ("typst.toml", "LICENSE", "README.md", pkg["entrypoint"], template["thumbnail"]):
    shutil.copy2(root / file, target / file)
for folder in ("vi", "examples", template["path"]):
    shutil.copytree(root / folder, target / folder, ignore=shutil.ignore_patterns("*.pdf"))
entry = target / template["path"] / template["entrypoint"]
source = entry.read_text(encoding="utf-8")
old = f'#import "../{pkg["entrypoint"]}"'
if source.count(old) != 1:
    raise ValueError("The template must contain one local theme import")
entry.write_text(source.replace(old, f'#import "{spec}"'), encoding="utf-8")
if args.install_local:
    destination = package_path() / namespace / name / version
    if destination.exists() and not args.update:
        parser.error(f"{destination} already exists. Use --update to replace package files.")
    shutil.copytree(target, destination, dirs_exist_ok=args.update)
    print(f"Installed {spec} in {destination}")
else:
    print(target)
