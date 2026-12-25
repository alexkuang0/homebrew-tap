from common import SHA256, STABLE, VERSION, Package, fetch_json, sha256_of

manifest = fetch_json("https://updates.tailremote.com/latest.json")
latest = manifest["platforms"]["macos-arm64"]["version"]

cask = Package("Casks/tailremote.rb", "TailRemote", STABLE)
if cask.needs_update(latest):
    cask.replace(VERSION, latest)
    dmg = f"https://github.com/LewisOrton/tailremote/releases/download/v{latest}/TailRemote-{latest}-arm64.dmg"
    cask.replace(SHA256, sha256_of(dmg))
    cask.commit(latest)
