from common import VERSION, Package, fetch_json

latest = fetch_json("https://yetanotherbrowser.com/appcast.json")["version"]

cask = Package("Casks/yab.rb", "yab")
if cask.needs_update(latest):
    cask.replace(VERSION, latest)
    cask.commit(latest)
