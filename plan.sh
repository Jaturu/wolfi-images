#!/usr/bin/env bash
# Prints the JSON list of images to build, one entry per image and version.
# EVENT is schedule, push or workflow_dispatch. A schedule builds only versions with no image yet,
# a push only the folders whose image files it changed (BEFORE..SHA), a dispatch IMAGE (all or a
# folder) at VERSION. references.txt only feeds the rescan.
set -euo pipefail
cd "$(dirname "$0")"

EVENT="${EVENT:-schedule}" IMAGE="${IMAGE:-all}" VERSION="${VERSION:-}"
APK_REPO="${APK_REPO:-https://jaturu.github.io/mongodb-wolfi}"
REPO="${GITHUB_REPOSITORY:-Jaturu/wolfi-images}"
REGISTRY=ghcr.io/jaturu
log() { echo "$*" >&2; }

if [ "$EVENT" = push ]; then
    changed="$(git diff --name-only "$BEFORE" "$SHA" -- images/ ':!images/*/references.txt' ':!images/*/README.md' 2>/dev/null || true)"
    wanted="$(echo "$changed" | sed -n 's#^images/\([^/]*\)/.*#\1#p' | sort -u)"
    log "changed: ${changed:-nothing under images/}"
elif [ "$IMAGE" = all ]; then
    wanted="$(ls images)"
else
    wanted="$IMAGE"
fi

# The key in this repo must be the one the apk repository serves.
curl -fsSL "$APK_REPO/mongodb-wolfi.rsa.pub" | cmp - mongodb-wolfi.rsa.pub

# mongodb-wolfi releases, newest first: the newest of each MongoDB line, and of mongosh.
pkgtags="$(gh api "repos/Jaturu/mongodb-wolfi/releases?per_page=100" --jq '.[]|select(.draft|not)|.tag_name')"
mongods="$(echo "$pkgtags" | { grep -E '^v[0-9]+[.][0-9]+[.]' || true; } | sed 's/^v//' | awk -F. '!seen[$1"."$2]++')"
mongosh="$(echo "$pkgtags" | { grep -m1 '^mongosh-v' || true; } | sed 's/^mongosh-v//')"
newest_line="$(echo "$mongods" | cut -d. -f1,2 | sort -V | tail -n 1)"

# openjdk-21-jre-headless: the newest version Wolfi has for both architectures.
wolfi_version() {
    for arch in x86_64 aarch64; do
        curl -fsSL "https://packages.wolfi.dev/os/$arch/APKINDEX.tar.gz" | tar -xzO APKINDEX \
            | awk -v p="P:$1" '$0 == p {f = 1} f && /^V:/ {print substr($0, 3); f = 0}' | sort -u
    done | sort | uniq -d | sort -V | tail -n 1
}
java_wolfi="$(wolfi_version openjdk-21-jre-headless)"
# The version in this repo's newest java21-jre-headless release, its tag minus the build date.
java_published="$(gh api "repos/$REPO/releases?per_page=100" --jq '.[].tag_name' \
    | { grep -m1 '^java21-jre-headless-' || true; } | sed -E 's/^java21-jre-headless-//; s/-[0-9]{8}([.][0-9]+)?$//')"
# A schedule moves to a new Java only for a new OpenJDK update, not a Wolfi revision (-rN).
java="$java_wolfi"
if [ "$EVENT" = schedule ] && [ -n "$java_published" ] && [ "${java_published%-r*}" = "${java_wolfi%-r*}" ]; then
    java="$java_published"
fi
log "java: Wolfi $java_wolfi, published ${java_published:-none}, building with $java"

builds="[]"
add() {  # name image version java tag release latest moving...
    local name="$1" image="$2" version="$3" jv="$4" tag="$5" release="$6" latest="$7"; shift 7
    if [ "$EVENT" = schedule ] && docker manifest inspect "$REGISTRY/$image:$tag" >/dev/null 2>&1; then
        log "$image $tag: image exists"; return
    fi
    log "$image $tag: build"
    builds="$(echo "$builds" | jq -c --arg n "$name" --arg i "$image" --arg v "$version" --arg j "$jv" \
        --arg t "$tag" --arg r "$release" --argjson l "$latest" --args \
        '. + [{name: $n, image: $i, version: $v, java: $j, tag: $t, release: $r, latest: $l, moving: $ARGS.positional}]' "$@")"
}

for name in $wanted; do
    [ -f "images/$name/apko.yaml" ] || { log "unknown image: $name"; exit 2; }
    case "$name" in
    mongod)
        for v in ${VERSION:-$mongods}; do
            line="$(echo "$v" | cut -d. -f1,2)" latest=false
            [ "$line" = "$newest_line" ] && latest=true
            add mongod mongod "$v" "" "$v" "" "$latest" "$v" "$line"
        done ;;
    mongosh)
        for v in ${VERSION:-$mongosh}; do
            add mongosh mongosh "$v" "" "$v" mongosh- false "$v" "$(echo "$v" | cut -d. -f1,2)"
        done ;;
    java21-jre-headless)
        v="${VERSION:-$java}"
        add "$name" "$name" "$v" "" "$v" "$name-" false "$v" latest ;;
    java21-mongod)
        for v in ${VERSION:-$mongods}; do
            image="$name-$(echo "$v" | cut -d. -f1,2)"
            add "$name" "$image" "$v" "$java" "$java-$v" "$image-" false "$java-$v" latest
        done ;;
    *) log "no build rule for $name"; exit 2 ;;
    esac
done
echo "$builds"
