# shellcheck shell=bash
# Sourced by images.sh. The mongod image takes a write and a read, then the same with a root user.

smoke() {
    local img="$1" cid port=27099
    cid="$(docker run -d -p "127.0.0.1:$port:27017" "$img")"
    trap 'docker rm -f "$cid" >/dev/null' RETURN
    for _ in $(seq 60); do
        docker logs "$cid" 2>&1 | grep -q 'Waiting for connections' && break
        sleep 1
    done
    [ "$(docker inspect -f '{{.Config.User}}' "$img")" = 999 ] || { echo "$img: not running as 999" >&2; return 1; }
    [ -d work-images/venv ] || { python3 -m venv work-images/venv && work-images/venv/bin/pip -q install pymongo==4.10.1; }
    work-images/venv/bin/python - "$port" <<'PY'
import sys, pymongo
c = pymongo.MongoClient(f"mongodb://127.0.0.1:{sys.argv[1]}", serverSelectionTimeoutMS=30000)
assert c.admin.command("ping")["ok"] == 1
c.smoke.t.insert_one({"x": 1})
assert c.smoke.t.find_one({"x": 1})["x"] == 1
print("smoke:", c.server_info()["version"])
PY
    smoke_auth "$img"
}

# With MONGO_INITDB_ROOT_*, the first start creates the root user and access control is on.
smoke_auth() {
    local img="$1" cid port=27098
    cid="$(docker run -d -p "127.0.0.1:$port:27017" -e MONGO_INITDB_ROOT_USERNAME=smoke \
        -e MONGO_INITDB_ROOT_PASSWORD=smoke-password "$img")"
    trap 'docker rm -f "$cid" >/dev/null' RETURN
    for _ in $(seq 60); do
        docker logs "$cid" 2>&1 | grep -q 'created root user' && break
        sleep 1
    done
    work-images/venv/bin/python - "$port" <<'PY'
import sys, pymongo
url = f"127.0.0.1:{sys.argv[1]}"
anon = pymongo.MongoClient(f"mongodb://{url}", serverSelectionTimeoutMS=30000)
try:
    anon.smoke.t.insert_one({"x": 1})
    sys.exit("smoke: write without a user was allowed")
except pymongo.errors.OperationFailure:
    pass
c = pymongo.MongoClient(f"mongodb://smoke:smoke-password@{url}/?authSource=admin", serverSelectionTimeoutMS=30000)
c.smoke.t.insert_one({"x": 1})
print("smoke: root user created, access control on")
PY
}
