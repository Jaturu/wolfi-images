#!/usr/bin/env bash
# Scans the newest image of every folder under images/ and each folder's comparison images,
# all for linux/amd64 with Grype from the scanners image. mongod and mongosh are matched through
# their package SBOMs from mongodb-wolfi, with its VEX. Writes OUT/manifest.json and this repo's
# release tags in OUT/releases.txt for rescan.py.
# Usage: ./rescan.sh OUT
set -euo pipefail
cd "$(dirname "$0")"
out="$(realpath -m "${1:?usage: rescan.sh OUT}")"
mkdir -p "$out/scans"
SCANNERS="${SCANNERS:-ghcr.io/jaturu/scanners:latest}"
REGISTRY=ghcr.io/jaturu
REPO="${GITHUB_REPOSITORY:-Jaturu/wolfi-images}"
log() { echo "$*" >&2; }
grype() { docker run --rm --user "$(id -u):$(id -g)" -e HOME=/tmp -v "$out":/out --entrypoint grype "$SCANNERS" "$@"; }

# The newest package releases in mongodb-wolfi, and its VEX for mongod.
pkgtags="$(gh api "repos/Jaturu/mongodb-wolfi/releases?per_page=100" --jq '.[]|select(.draft|not)|.tag_name')"
lines="$(echo "$pkgtags" | { grep -E '^v[0-9]+[.][0-9]+[.]' || true; } | sed 's/^v//' | cut -d. -f1,2 | sort -uV)"
mongosh="$(echo "$pkgtags" | { grep -m1 '^mongosh-v' || true; } | sed 's/^mongosh-v//' | cut -d. -f1,2)"
gh api "repos/$REPO/releases?per_page=100" --jq '.[]|select(.draft|not)|.tag_name' > "$out/releases.txt"
gh api repos/Jaturu/mongodb-wolfi/contents/vex/mongod.openvex.json -H "Accept: application/vnd.github.raw" > "$out/vex.json"

# The package SBOM of the newest release of pkg, scanned once. Prints its report's name.
pkg_scan() {
    local pkg="$1" tag pattern
    [ -e "$out/scans/pkg-$pkg.json" ] || {
        if [ "$pkg" = mongosh ]; then
            tag="$(grep -m1 '^mongosh-v' <<<"$pkgtags")" pattern='mongosh-*.x86_64.spdx.json'
        else
            tag="$(echo "$pkgtags" | awk -v p="v${pkg#mongod-}." 'index($0, p) == 1 {print; exit}')"
            pattern="$pkg-*.x86_64.spdx.json"
        fi
        rm -rf "$out/sbom" && mkdir -p "$out/sbom"
        gh release download "$tag" --repo Jaturu/mongodb-wolfi --pattern "$pattern" --dir "$out/sbom"
        grype "sbom:/out/sbom/$(basename "$(ls "$out"/sbom/*.json)")" --vex /out/vex.json \
            --output json --file "/out/scans/pkg-$pkg.json"
    }
    echo "pkg-$pkg.json"
}

# A comparison image, built when it has an install command, scanned once. Prints its report's name.
ref_scan() {
    local base="$1" install="$2" key
    key="ref-$(printf '%s\n%s' "$base" "$install" | sha1sum | cut -c1-12)"
    [ -e "$out/scans/$key.json" ] || {
        if [ -n "$install" ]; then
            printf 'FROM %s\nRUN %s && rm -rf /var/lib/apt/lists/*\n' "$base" "$install" \
                | docker build --quiet --platform linux/amd64 --pull -t "reference:$key" - >/dev/null
            docker save -o "$out/$key.tar" "reference:$key"
            grype "docker-archive:/out/$key.tar" --output json --file "/out/scans/$key.json"
            rm -f "$out/$key.tar"
        else
            grype "registry:$base" --platform linux/amd64 --output json --file "/out/scans/$key.json"
        fi
    }
    echo "$key.json"
}

# One entry per published image: folder, image, line and the package it gets from mongodb-wolfi.
targets=()
for line in $lines; do targets+=("mongod|mongod:$line|$line|mongod-$line"); done
[ -z "$mongosh" ] || targets+=("mongosh|mongosh:$mongosh||mongosh")
targets+=("java21-jre-headless|java21-jre-headless:latest||")
for line in $lines; do targets+=("java21-mongod|java21-mongod-$line:latest|$line|mongod-$line"); done

echo '[]' > "$out/manifest.json"
for t in "${targets[@]}"; do
    IFS='|' read -r folder image line pkg <<<"$t"
    if ! docker manifest inspect "$REGISTRY/$image" >/dev/null 2>&1; then
        log "$REGISTRY/$image is not published yet, skipped"
        continue
    fi
    log "scanning $REGISTRY/$image"
    slug="$(echo "$image" | tr ':/' '__')"
    grype "registry:$REGISTRY/$image" --platform linux/amd64 --output json --file "/out/scans/$slug.json"
    grype "registry:$REGISTRY/$image-dev" --platform linux/amd64 --output json --file "/out/scans/$slug-dev.json"
    own=("$slug.json") dev=("$slug-dev.json")
    if [ -n "$pkg" ]; then p="$(pkg_scan "$pkg")"; own+=("$p"); dev+=("$p"); fi
    refs='[]'
    while IFS= read -r ref; do
        [ -n "$ref" ] && [ "${ref#\#}" = "$ref" ] || continue
        ref="${ref//@LINE@/$line}"
        label="${ref%% | *}" rest="${ref#* | }"
        base="${rest%% | *}" install=""
        [ "$rest" = "$base" ] || install="${rest#* | }"
        file="$(ref_scan "$base" "$install")"
        refs="$(jq -c --arg l "$label" --arg f "$file" '. + [{label: $l, file: $f}]' <<<"$refs")"
    done < "images/$folder/references.txt"
    jq --arg i "$image" --arg f "$folder" --argjson refs "$refs" \
        --args '. + [{image: $i, folder: $f, own: $ARGS.positional[:'"${#own[@]}"'], dev: $ARGS.positional['"${#own[@]}"':], refs: $refs}]' \
        "${own[@]}" "${dev[@]}" < "$out/manifest.json" > "$out/manifest.tmp"
    mv "$out/manifest.tmp" "$out/manifest.json"
done
