# shellcheck shell=bash
# Sourced by images.sh. Java 21 starts as 65532 and its trust store holds the CA certificates.

smoke() {
    local img="$1" out
    [ "$(docker inspect -f '{{.Config.User}}' "$img")" = 65532 ] || { echo "$img: not running as 65532" >&2; return 1; }
    out="$(docker run --rm --read-only "$img" -version 2>&1)"
    echo "$out" | head -1
    echo "$out" | grep -q 'version "21\.' || { echo "$img: not Java 21" >&2; return 1; }
    smoke_cacerts "$img"
}

smoke_cacerts() {
    local img="$1" n
    n="$(docker run --rm --read-only --entrypoint keytool "$img" -list -cacerts -storepass changeit | grep -c trustedCertEntry)"
    echo "smoke: $n trusted CA certificates"
    [ "$n" -gt 100 ] || { echo "$img: trust store looks empty" >&2; return 1; }
}
