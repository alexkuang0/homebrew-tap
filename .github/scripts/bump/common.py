"""Shared helpers for the tap's bump scripts.

Each script reads the current version from its cask or formula, asks the
vendor's update feed for the latest one, and only ever moves forward. With
--dry-run the file is rewritten but nothing is styled, committed or pushed.
"""

import hashlib
import os
import json
import re
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
DRY_RUN = "--dry-run" in sys.argv[1:]

STABLE = r"\d+\.\d+\.\d+"
DOTTED = r"\d+(?:\.\d+)+"
VERSION = r'(?m)^(  version ")[^"]+("$)'
SHA256 = r'(?m)^(  sha256 ")[^"]+("$)'


def curl(url, *args):
    return ["curl", "--fail", "--location", "--retry", "3", "--silent", "--show-error", *args, url]


def fetch(url, *args):
    return subprocess.run(curl(url, *args), check=True, stdout=subprocess.PIPE).stdout


def fetch_json(url, *args):
    return json.loads(fetch(url, *args))


def sha256_of(url):
    with tempfile.TemporaryDirectory() as tmp:
        path = Path(tmp) / "download"
        subprocess.run(curl(url, "--output", str(path)), check=True)
        digest = hashlib.sha256()
        with path.open("rb") as file:
            for chunk in iter(lambda: file.read(1 << 20), b""):
                digest.update(chunk)
        return digest.hexdigest()


class Package:
    def __init__(self, path, name, version_pattern=DOTTED):
        self.path = ROOT / path
        self.name = name
        self.version_pattern = version_pattern
        self.contents = self.path.read_text()
        match = re.search(VERSION, self.contents)
        self.current_version = match and self.contents[match.end(1):match.start(2)]
        self._check_version(self.current_version, f"Could not read a version from {path}")

    def _check_version(self, version, message):
        if not version or not re.fullmatch(self.version_pattern, version):
            raise SystemExit(f"{message}: {version!r}")

    def needs_update(self, latest_version):
        self._check_version(latest_version, f"Unexpected {self.name} version")
        current, latest = (tuple(map(int, v.split("."))) for v in (self.current_version, latest_version))
        if latest > current:
            print(f"Updating {self.name} from {self.current_version} to {latest_version}")
            return True
        print(f"{self.name} is already current at {self.current_version}")
        return False

    def replace(self, pattern, value):
        """Replace the text between groups 1 and 2 of the single match of pattern."""
        self.contents, count = re.subn(pattern, lambda m: f"{m[1]}{value}{m[2]}", self.contents)
        if count != 1:
            raise SystemExit(f"Expected exactly one match for {pattern} in {self.path.name}, found {count}")

    def commit(self, version):
        self.path.write_text(self.contents)
        if DRY_RUN:
            return
        relative = str(self.path.relative_to(ROOT))
        run = lambda *cmd, **kw: subprocess.run(cmd, check=True, cwd=ROOT, **kw)
        run("brew", "style", "--fix", relative, env={**os.environ, "HOMEBREW_NO_AUTO_UPDATE": "1"})
        run("git", "diff", "--check")
        run("git", "add", relative)
        run("git", "commit", "-m", f"{self.path.stem} {version}")
        run("git", "push", "origin", "HEAD:main")
