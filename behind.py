#!/usr/bin/env python3
"""Decides whether a published image is due for a rebuild because Wolfi moved on.

Usage: behind.py BUILT ISSUES IMAGE PUBLISHED:FRESH...
Compares each published lock file with one resolved now. Exits 0 when a package differs and the
image is WEEK days old, or when a newer package fixes an open finding. Exits 1 otherwise.
BUILT is the build date (YYYYMMDD), ISSUES the open issues as JSON, IMAGE the name with its line.
"""

from __future__ import annotations

import json
import re
import sys
from datetime import date, datetime, timezone
from pathlib import Path

WEEK = 7


def packages(lock: dict) -> dict[tuple[str, str], str]:
    return {(p["architecture"], p["name"]): p["version"] for p in lock["contents"]["packages"]}


def order(version: str) -> list[int]:
    return [int(n) for n in re.findall(r"\d+", version)]


def changed(published: dict, fresh: dict) -> dict[str, str]:
    """Packages whose version differs, with the version a rebuild would get."""
    old, new = packages(published), packages(fresh)
    return {name: new.get((arch, name), "") for arch, name in sorted(set(old) | set(new))
            if old.get((arch, name)) != new.get((arch, name))}


def fixes(issues: list[dict], image: str, updates: dict[str, str]) -> list[str]:
    """Titles of the open findings in this image that a rebuild would fix."""
    out = []
    for issue in issues:
        body = issue.get("body") or ""
        fixed = re.search(r"^Fixed in (.+?)\. ", body, re.M)
        if f"`ghcr.io/jaturu/{image}`" not in body or not fixed:
            continue
        for name in re.findall(r"`([^` ]+) [^`]+`", body.split("\n", 1)[0]):
            have = updates.get(name)
            if have and any(order(have) >= order(v) for v in fixed[1].split(", ")):
                out.append(issue["title"])
                break
    return out


def due(age: int, updates: dict[str, str], fixed: list[str]) -> bool:
    return bool(updates) and (age >= WEEK or bool(fixed))


def main(argv: list[str]) -> int:
    built, issues, image, *pairs = argv
    updates: dict[str, str] = {}
    for pair in pairs:
        published, fresh = (json.loads(Path(p).read_text()) for p in pair.split(":"))
        updates.update(changed(published, fresh))
    age = (datetime.now(timezone.utc).date() - date.fromisoformat(f"{built[:4]}-{built[4:6]}-{built[6:8]}")).days
    fixed = fixes(json.loads(Path(issues).read_text()), image, updates)
    answer = due(age, updates, fixed)
    print(f"{image}: {len(updates)} packages behind, built {age} days ago"
          f"{', fixes ' + ', '.join(fixed) if fixed else ''}: {'rebuild' if answer else 'keep'}", file=sys.stderr)
    return 0 if answer else 1


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
