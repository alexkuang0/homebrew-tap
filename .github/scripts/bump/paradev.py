import re

from common import STABLE, VERSION, Package, fetch, sha256_of

RELEASES_URL = "https://github.com/ParadevAI/Paradev/releases"

manifest = fetch(f"{RELEASES_URL}/latest/download/latest-mac.yml").decode()
match = re.search(r"""(?m)^version:\s*['"]?([^'"\s]+)""", manifest)
if not match:
    raise SystemExit("No version in Paradev latest-mac.yml")
latest = match[1]

cask = Package("Casks/paradev.rb", "Paradev", STABLE)
if cask.needs_update(latest):
    dmg = f"{RELEASES_URL}/download/desktop-v{latest}/Paradev-{latest}-{{}}.dmg"
    cask.replace(VERSION, latest)
    cask.replace(r'(?m)^(  sha256 arm: +")[^"]+(",$)', sha256_of(dmg.format("arm64")))
    cask.replace(r'(?m)^( +intel: ")[^"]+("$)', sha256_of(dmg.format("x64")))
    cask.commit(latest)
