import os

from common import SHA256, VERSION, Package, fetch_json, sha256_of

auth = ["-H", f"Authorization: Bearer {os.environ['GH_TOKEN']}"] if os.environ.get("GH_TOKEN") else []
tag = fetch_json("https://api.github.com/repos/anomalyco/openmono/releases/latest", *auth)["tag_name"]
latest = tag.removeprefix("v")

for token, name, archive in (
    ("font-openmono", "OpenMono", "OpenMono"),
    ("font-openmono-nerd", "OpenMono Nerd", "OpenMonoNerd"),
    ("font-openmono-kinky", "OpenMono Kinky", "OpenMonoKinky"),
):
    cask = Package(f"Casks/{token}.rb", name)
    if cask.needs_update(latest):
        cask.replace(VERSION, latest)
        cask.replace(SHA256, sha256_of(
            f"https://github.com/anomalyco/openmono/releases/download/v{latest}/{archive}-{latest}.zip"
        ))
        cask.commit(latest)
