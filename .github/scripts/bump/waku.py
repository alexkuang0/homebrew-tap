import re
import xml.etree.ElementTree as ET

from common import SHA256, STABLE, VERSION, Package, fetch, sha256_of

appcast = ET.fromstring(fetch("https://releases.waku.sh/appcast.xml"))
latest = next(
    (
        element.text.strip()
        for element in appcast.iter()
        if element.tag.rsplit("}", 1)[-1] == "shortVersionString"
        and re.fullmatch(STABLE, (element.text or "").strip())
    ),
    None,
)
if latest is None:
    raise SystemExit("No stable Waku version found in appcast")

cask = Package("Casks/waku.rb", "Waku", STABLE)
if cask.needs_update(latest):
    cask.replace(VERSION, latest)
    cask.replace(SHA256, sha256_of(f"https://releases.waku.sh/Waku-{latest}.dmg"))
    cask.commit(latest)
