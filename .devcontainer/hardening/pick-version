#!/usr/bin/env python3
"""Print the newest stable version of a package that is at least N days old.

Used by post-create.sh so the tools we bootstrap (npm itself, uv) follow the same
7-day cooldown as everything else, even before the cooldown settings are supported.

Usage: python3 pick-version.py <npm|pypi> <package> <min_days>
"""
import json
import re
import sys
import urllib.request
from datetime import datetime, timedelta, timezone

STABLE = re.compile(r"^\d+(\.\d+)*$")  # plain releases only: no alpha/beta/rc/dev


def fetch(url):
    req = urllib.request.Request(url, headers={"User-Agent": "pick-version/1.0"})
    with urllib.request.urlopen(req, timeout=30) as resp:
        return json.load(resp)


def parse_time(value):
    return datetime.fromisoformat(value.replace("Z", "+00:00"))


def npm_releases(pkg):
    doc = fetch(f"https://registry.npmjs.org/{pkg}")
    times = doc.get("time", {})
    for ver, info in doc.get("versions", {}).items():
        if ver in times and not info.get("deprecated"):
            yield ver, parse_time(times[ver])


def pypi_releases(pkg):
    doc = fetch(f"https://pypi.org/pypi/{pkg}/json")
    for ver, files in doc.get("releases", {}).items():
        files = [f for f in files if not f.get("yanked")]
        if files:
            yield ver, min(parse_time(f["upload_time_iso_8601"]) for f in files)


def main():
    if len(sys.argv) != 4 or sys.argv[1] not in ("npm", "pypi"):
        sys.exit(__doc__)
    registry, pkg, days = sys.argv[1], sys.argv[2], int(sys.argv[3])
    cutoff = datetime.now(timezone.utc) - timedelta(days=days)
    source = npm_releases if registry == "npm" else pypi_releases
    eligible = [v for v, t in source(pkg) if STABLE.match(v) and t <= cutoff]
    if not eligible:
        sys.exit(f"No stable {pkg} release older than {days} days found")
    print(max(eligible, key=lambda v: tuple(int(p) for p in v.split("."))))


if __name__ == "__main__":
    main()
