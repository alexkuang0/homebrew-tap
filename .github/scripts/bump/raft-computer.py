import re

from common import STABLE, VERSION, Package, fetch_json, sha256_of

FEED_URL = "https://hands.build/public/v2/apps/raft-computer-cli/updates/check"
TARGETS = ("darwin-arm64", "darwin-x64", "linux-arm64", "linux-x64")
URL_PREFIX = r'(url "https://hands\.build/dl/raft-computer-cli/releases/)'
WASM = r"/darwin-arm64\?kind=photon-wasm"

feeds = {
    target: fetch_json(
        f"{FEED_URL}?product_type=cli-binary&current_version=0.0.0&current_version_code=0"
        f"&platform={target.split('-')[0]}&arch={target.split('-')[1]}&channel=main"
    )
    for target in TARGETS
}
releases = {(feed["release"]["version"], feed["release"]["id"]) for feed in feeds.values()}
if len(releases) != 1:
    raise SystemExit(f"Targets disagree on the release: {releases}")
latest, release_id = releases.pop()
if not re.fullmatch(r"[0-9a-f-]{36}", release_id):
    raise SystemExit(f"Unexpected raft-computer release id: {release_id}")

formula = Package("Formula/raft-computer.rb", "raft-computer", STABLE)
if formula.needs_update(latest):
    release_url = f"https://hands.build/dl/raft-computer-cli/releases/{release_id}"
    formula.replace(VERSION, latest)
    for target, feed in feeds.items():
        sha256 = sha256_of(f"{release_url}/{target}.gz")
        if sha256 != feed["artifact"]["gzip"]["sha256"]:
            raise SystemExit(f"{target}.gz does not match its published checksum")
        formula.replace(rf'{URL_PREFIX}[0-9a-f-]+(/{target}\.gz")', release_id)
        formula.replace(rf'(/{target}\.gz"\n\s+sha256 ")[0-9a-f]{{64}}(")', sha256)
    formula.replace(rf'{URL_PREFIX}[0-9a-f-]+({WASM}")', release_id)
    formula.replace(rf'({WASM}"\n\s+sha256 ")[0-9a-f]{{64}}(")', sha256_of(f"{release_url}/darwin-arm64?kind=photon-wasm"))
    formula.commit(latest)
