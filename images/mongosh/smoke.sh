# shellcheck shell=bash
# Sourced by images.sh. The client image against a running mongod: mongosh, then a dump and
# restore with the tools. MONGOD_IMAGE is the server it is tested against.

smoke() {
    local img="$1" cid out
    cid="$(docker run -d "${MONGOD_IMAGE:-ghcr.io/jaturu/mongod:8.0}")"
    trap 'docker rm -f "$cid" >/dev/null' RETURN
    [ "$(docker inspect -f '{{.Config.User}}' "$img")" = 65532 ] || { echo "$img: not running as 65532" >&2; return 1; }
    for _ in $(seq 60); do
        docker run --rm --network "container:$cid" "$img" --quiet --eval 'db.adminCommand({ping: 1}).ok' \
            >/dev/null 2>&1 && break
        sleep 1
    done
    out="$(docker run --rm --network "container:$cid" "$img" --quiet mongodb://127.0.0.1:27017/smoke \
        --eval 'db.t.insertMany([{x: 1}, {x: 2}]); print(db.t.countDocuments(), db.version())')"
    echo "smoke: $out"
    [ "${out%% *}" = 2 ] || { echo "$img: unexpected mongosh output" >&2; return 1; }
    docker run --rm --network "container:$cid" --entrypoint mongodump "$img" \
        --uri mongodb://127.0.0.1:27017 --db smoke --archive --gzip > work-images/smoke.archive
    docker run --rm -i --network "container:$cid" --entrypoint mongorestore "$img" \
        --uri mongodb://127.0.0.1:27017 --archive --gzip --nsFrom 'smoke.*' --nsTo 'restored.*' < work-images/smoke.archive
    out="$(docker run --rm --network "container:$cid" "$img" --quiet mongodb://127.0.0.1:27017/restored \
        --eval 'print(db.t.countDocuments())')"
    [ "$out" = 2 ] || { echo "$img: restore did not bring back the data" >&2; return 1; }
    echo "smoke: mongodump and mongorestore round trip"
}
