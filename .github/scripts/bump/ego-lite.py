import json

from common import VERSION, Package, fetch

request = {
    "request": {
        "protocol": "4.0",
        "acceptformat": "download,run",
        "os": {"platform": "Mac OS X", "arch": "arm64"},
        "apps": [{"appid": "com.citrolabs.ego.lite", "updatecheck": {}}],
    }
}
response = fetch(
    "https://update.citrolabs.ai/service/update2",
    "-X", "POST", "-H", "Content-Type: application/json", "--data", json.dumps(request),
).decode()
latest = json.loads(response[response.index("{"):])["response"]["apps"][0]["updatecheck"]["nextversion"]

cask = Package("Casks/ego-lite.rb", "ego lite")
if cask.needs_update(latest):
    cask.replace(VERSION, latest)
    cask.commit(latest)
