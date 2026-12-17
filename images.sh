#!/usr/bin/env bash
# Builds one image from images/<name>/ with apko from the published apk repository.
# Usage: ./images.sh <name> <version> test                   build both variants for this host and smoke test them
#        ./images.sh <name> <version> lock                   only resolve the package versions, into work-images/
#        ./images.sh <name> <version> publish <image> <tag>...  push both variants, -dev adds its suffix
# <version> is the image's package version. Its first two parts are the line, mongod-9.0 for 9.0.8-r0.
# JAVA_VERSION pins openjdk-21-jre-headless in the images that combine Java with another package.
# REPO overrides the apk repository, a URL or a local directory such as publish.sh's site/.
set -euo pipefail

APKO=cgr.dev/chainguard/apko@sha256:627d5cb31ef831748e2ae3528a0d7760276f823a6efc4f31b3a4cb87223fee73
VARIANTS=("" "-dev")

[ $# -ge 3 ] || { echo "usage: $0 <name> <version> test|lock|publish [<image> <tag>...]" >&2; exit 2; }
NAME="$1" version="$2" mode="$3"; shift 3
line="$(echo "$version" | cut -d. -f1,2)"
cd "$(dirname "$0")"
[ -f "images/$NAME/apko.yaml" ] || { echo "unknown image: $NAME" >&2; exit 2; }
repo="${REPO:-https://jaturu.github.io/mongodb-wolfi}"

rm -rf work-images && mkdir -p work-images
cp mongodb-wolfi.rsa.pub work-images/
mounts=(-v "$PWD/work-images":/work -w /work -e HOME=/work)
if [ -d "$repo" ]; then
    mounts+=(-v "$(realpath "$repo")":/repo:ro)
    repo=/repo
fi
[ -z "${DOCKER_CONFIG:-}" ] || mounts+=(-v "$DOCKER_CONFIG":/docker:ro -e DOCKER_CONFIG=/docker)
apko() { docker run --rm --user "$(id -u):$(id -g)" "${mounts[@]}" "$APKO" "$@"; }

# Each variant's config, with its package versions locked so tests and publishing match.
for v in "${VARIANTS[@]}"; do
    sed -e "s#@VERSION@#$version#" -e "s#@LINE@#$line#" -e "s#@REPO@#$repo#" -e "s#@JAVA_VERSION@#${JAVA_VERSION:-}#" "images/$NAME/apko$v.yaml" > "work-images/$NAME$v.yaml"
    apko lock "$NAME$v.yaml" --output "$NAME$v.lock.json"
done

case "$mode" in
lock) ;;
test)
    # Defines smoke <image>, the image's own test.
    # shellcheck source=/dev/null
    . "images/$NAME/smoke.sh"
    case "$(uname -m)" in x86_64) arch=x86_64 ;; aarch64|arm64) arch=aarch64 ;; esac
    for v in "${VARIANTS[@]}"; do
        apko build --lockfile "$NAME$v.lock.json" --arch "$arch" "$NAME$v.yaml" "$NAME-test:latest$v" "$NAME$v.tar"
        img="$(docker load -i "work-images/$NAME$v.tar" | sed -n 's/^Loaded image: //p' | tail -1)"
        echo "testing $img"
        smoke "$img"
        if [ "$v" = -dev ]; then
            docker run --rm --entrypoint sh "$img" -c 'apk --version && id -u'
        fi
    done
    ;;
publish)
    [ $# -ge 2 ] || { echo "publish needs <image> and at least one tag" >&2; exit 2; }
    image="$1"; shift
    for v in "${VARIANTS[@]}"; do
        refs=()
        for t in "$@"; do refs+=("$image:$t$v"); done
        mkdir -p "work-images/sbom$v"
        apko publish --lockfile "$NAME$v.lock.json" --sbom-path "sbom$v" --image-refs "refs$v.txt" \
            "$NAME$v.yaml" "${refs[@]}"
        cat "work-images/refs$v.txt"
    done
    ;;
*) echo "unknown mode: $mode" >&2; exit 2 ;;
esac
