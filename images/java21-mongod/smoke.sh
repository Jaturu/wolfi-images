# shellcheck shell=bash
# Sourced by images.sh. The java21-jre-headless checks, then mongod as 65532 takes a write and a read.

# shellcheck source=images/java21-jre-headless/smoke.sh
. images/java21-jre-headless/smoke.sh

smoke() {
    local img="$1" cid port=27097 out
    [ "$(docker inspect -f '{{.Config.User}}' "$img")" = 65532 ] || { echo "$img: not running as 65532" >&2; return 1; }
    out="$(docker run --rm --read-only --entrypoint java "$img" -version 2>&1)"
    echo "$out" | head -1
    echo "$out" | grep -q 'version "21\.' || { echo "$img: not Java 21" >&2; return 1; }
    smoke_cacerts "$img"
    cid="$(docker run -d -p "127.0.0.1:$port:27017" --entrypoint mongod "$img" --bind_ip_all --dbpath /data/db)"
    trap 'docker rm -f "$cid" >/dev/null' RETURN
    for _ in $(seq 60); do
        docker logs "$cid" 2>&1 | grep -q 'Waiting for connections' && break
        sleep 1
    done
    [ -d work-images/venv ] || { python3 -m venv work-images/venv && work-images/venv/bin/pip -q install pymongo==4.10.1; }
    work-images/venv/bin/python - "$port" <<'PY'
import sys, pymongo
c = pymongo.MongoClient(f"mongodb://127.0.0.1:{sys.argv[1]}", serverSelectionTimeoutMS=30000)
c.smoke.t.insert_one({"x": 1})
assert c.smoke.t.find_one({"x": 1})["x"] == 1
print("smoke: mongod", c.server_info()["version"])
PY
}
