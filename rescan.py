#!/usr/bin/env python3
"""Renders rescan.sh's output: the README security and tag tables, docs/security-status.md, the
badge and the issues.

Each CVE counts once per image. Findings mongodb-wolfi's VEX marks not affected are listed on the
status page and not counted. The least vulnerable row of each table is bold.
"""

from __future__ import annotations

import argparse
import json
import re
from pathlib import Path

COLUMNS = ("Critical", "High", "Medium", "Low")
RANK = {name: i for i, name in enumerate(("Critical", "High", "Medium", "Low", "Negligible", "Unknown"))}
REGISTRY = "ghcr.io/jaturu"
SECURITY = ("<!-- security-table:start -->", "<!-- security-table:end -->")
TAGS = ("<!-- image-tags:start -->", "<!-- image-tags:end -->")
DATED = re.compile(r"-[0-9]{8}([.][0-9]+)?$")


def cell(text: str) -> str:
    return str(text).replace("|", "\\|").replace("\n", " ")


def findings(docs: list[dict], key: str = "matches") -> list[dict]:
    """One entry per CVE across the reports, with every package it was found in."""
    merged: dict[str, dict] = {}
    for doc in docs:
        for match in doc.get(key) or []:
            vuln, artifact = match.get("vulnerability") or {}, match.get("artifact") or {}
            vid, severity = vuln.get("id") or "unknown", vuln.get("severity") or "Unknown"
            entry = merged.setdefault(vid, {"id": vid, "severity": severity, "packages": [], "fix": ""})
            if RANK.get(severity, 9) < RANK.get(entry["severity"], 9):
                entry["severity"] = severity
            label = f"{artifact.get('name', '')} {artifact.get('version', '')}".strip()
            if label not in entry["packages"]:
                entry["packages"].append(label)
            versions = (vuln.get("fix") or {}).get("versions") or []
            if versions and not entry["fix"]:
                entry["fix"] = ", ".join(versions)
    return sorted(merged.values(), key=lambda e: (RANK.get(e["severity"], 9), e["id"]))


def count(items: list[dict]) -> tuple[int, ...]:
    return tuple(sum(1 for i in items if i["severity"] == c) for c in COLUMNS)


def badge(manifest: list[dict], scans: Path) -> dict:
    """Counts over all minimal images, each CVE once, in the shields.io endpoint schema."""
    files = sorted({f for entry in manifest for f in entry["own"]})
    counts = count(findings([json.loads((scans / f).read_text()) for f in files]))
    colors = ("red", "orange", "yellow", "yellowgreen")
    color = next((c for c, n in zip(colors, counts) if n), "brightgreen")
    message = ", ".join(f"{n} {c.lower()}" for n, c in zip(counts, COLUMNS))
    return {"schemaVersion": 1, "label": "vulnerabilities", "message": message, "color": color}


def table(rows: list[tuple[str, tuple[int, ...]]]) -> list[str]:
    best = min(counts for _, counts in rows)
    out = ["| Image | " + " | ".join(COLUMNS) + " |", "|---|" + "---|" * len(COLUMNS)]
    for label, counts in rows:
        values = [str(v) for v in counts]
        if counts == best:
            label, values = f"**{label}**", [f"**{v}**" for v in values]
        out.append(f"| {label} | " + " | ".join(values) + " |")
    return out


def not_counted(entry: dict) -> list[str]:
    """What the scan of an image cannot see, for the image's table and findings."""
    package = next((f[4:-5] for f in entry["own"] if f.startswith("pkg-")), "")
    if package == "mongosh":
        return ["Not counted: the npm modules bundled into mongosh.", ""]
    if not package:
        return []
    link = f"https://github.com/Jaturu/mongodb-wolfi/blob/main/docs/security-status.md#{package.replace('.', '')}"
    return ["Not counted: the libraries compiled into `mongod`, here or in the stock `mongo` image. "
            f"[mongodb-wolfi]({link}) lists them.", ""]


def scanned_on(doc: dict) -> str:
    return ((doc.get("descriptor") or {}).get("timestamp") or "")[:10]


def render(manifest: list[dict], scans: Path) -> tuple[str, str, list[dict]]:
    load = lambda name: json.loads((scans / name).read_text())  # noqa: E731
    readme, status, issues = [], [], {}
    day = ""
    for entry in manifest:
        own_docs, dev_docs = [load(f) for f in entry["own"]], [load(f) for f in entry["dev"]]
        day = day or scanned_on(own_docs[0])
        image = f"{REGISTRY}/{entry['image']}"
        own = findings(own_docs)
        rows = [(f"`{image}`", count(own))]
        rows += [(f"`{cell(r['label'])}`", count(findings([load(r["file"])]))) for r in entry["refs"]]
        readme += [f"### {entry['image']}", ""] + table(rows) + ["", *not_counted(entry)]
        status += [f"## {entry['image']}", "", *not_counted(entry), *findings_table(own, dev_docs)]
        vex = findings(own_docs, "ignoredMatches")
        if vex:
            status += ["", "Not affected according to mongodb-wolfi's VEX, not counted:", ""]
            status += [f"- {cell(v['id'])} in {', '.join(v['packages'])}" for v in vex]
        status.append("")
        for item in findings(own_docs + dev_docs):
            if item["severity"] in ("Critical", "High") and item["fix"]:
                issue = issues.setdefault(item["id"], {**item, "images": []})
                issue["images"].append(image)
    readme.append(
        f"Known vulnerabilities for linux/amd64 found by Grype on {day}. Each CVE counts once. "
        "The first row is the image from this repository and the other rows are stock images that "
        "could stand in for it. Re-scanned daily. "
        "[Full findings](docs/security-status.md)."
    )
    head = [
        "# Security status",
        "",
        f"Grype re-scanned the newest images on {day}, linux/amd64. rescan.yml rewrites this page "
        "daily. A fixable High or Critical finding opens an issue that closes once a re-scan no "
        "longer finds it.",
        "",
    ]
    return "\n".join(readme), "\n".join(head + status), issue_list(issues)


def tag_table(manifest: list[dict], releases: list[str]) -> str:
    """Moving and newest fixed tags of each image, from this repo's newest release of it."""
    out = ["| Image | Moving tags | Newest fixed tag |", "|---|---|---|"]
    for entry in manifest:
        name, moving = entry["image"].split(":")
        prefix = "" if name == "mongod" else f"{name}-"
        for release in releases:
            rest = release[len(prefix):]
            if release.startswith(prefix) and DATED.search(rest) and rest[:1].isdigit() and (
                moving == "latest" or rest.startswith(f"{moving}.")
            ):
                version = DATED.sub("", rest)
                out.append(
                    f"| [`{REGISTRY}/{name}`](images/{entry['folder']}) "
                    f"| `{moving}`, `{version}` | `{rest}` |"
                )
                break
    return "\n".join(out)


def findings_table(own: list[dict], dev_docs: list[dict]) -> list[str]:
    extra = [d for d in findings(dev_docs) if all(d["id"] != o["id"] for o in own)]
    out = []
    for title, items in (("", own), ("Only in the -dev variant:", extra)):
        if title and not items:
            continue
        if title:
            out += ["", title, ""]
        if not items:
            out.append("No known vulnerabilities.")
            continue
        out += ["| CVE | Severity | Packages | Fixed in |", "|---|---|---|---|"]
        out += [
            f"| {cell(i['id'])} | {i['severity']} | {cell(', '.join(i['packages']))} "
            f"| {cell(i['fix']) or 'No fix yet'} |"
            for i in items
        ]
    return out


def issue_list(issues: dict[str, dict]) -> list[dict]:
    out = []
    for key in sorted(issues):
        item = issues[key]
        names = sorted({p.split(" ", 1)[0] for p in item["packages"]})
        out.append({
            "title": f"{item['id']} in {', '.join(names)}",
            "body": "\n".join([
                f"The re-scan found {item['id']} ({item['severity']}) in "
                f"{', '.join(f'`{p}`' for p in item['packages'])}.",
                "",
                "Images: " + ", ".join(f"`{i}`" for i in sorted(set(item["images"]))) + ".",
                "",
                f"Fixed in {item['fix']}. The daily images run rebuilds once Wolfi has the fix.",
                "",
                "This issue closes itself once a re-scan no longer finds it.",
            ]),
        })
    return out


def replace_block(text: str, markers: tuple[str, str], block: str) -> str:
    start, end = text.find(markers[0]), text.find(markers[1])
    if start < 0 or end < start:
        raise SystemExit(f"README marker {markers[0]} not found")
    return text[: start + len(markers[0])] + "\n" + block + "\n" + text[end:]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("out", type=Path, help="rescan.sh's output directory")
    parser.add_argument("--readme", type=Path, default=Path("README.md"))
    parser.add_argument("--status", type=Path, default=Path("docs/security-status.md"))
    parser.add_argument("--badge", type=Path, default=Path("docs/security-status.json"))
    parser.add_argument("--issues", type=Path)
    args = parser.parse_args()
    manifest = json.loads((args.out / "manifest.json").read_text())
    readme, status, issues = render(manifest, args.out / "scans")
    releases = (args.out / "releases.txt").read_text().split()
    text = replace_block(args.readme.read_text(), SECURITY, readme)
    args.readme.write_text(replace_block(text, TAGS, tag_table(manifest, releases)))
    args.status.parent.mkdir(parents=True, exist_ok=True)
    args.status.write_text(status + "\n")
    args.badge.write_text(json.dumps(badge(manifest, args.out / "scans"), indent=2) + "\n")
    if args.issues:
        args.issues.write_text(json.dumps(issues, indent=2) + "\n")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
