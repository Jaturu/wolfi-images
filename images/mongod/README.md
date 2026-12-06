# mongod

`ghcr.io/jaturu/mongod` holds mongod and the libraries it needs, for x86_64 and aarch64. No
shell and no package manager. mongod comes from the `mongod-8.0` and `mongod-9.0` apks built from
source in [mongodb-wolfi](https://github.com/Jaturu/mongodb-wolfi).

## Tags

| Tag | Contents |
| --- | --- |
| `8.0.38-r0-20261206` | mongod 8.0.38-r0 built on that UTC day. Never moves. |
| `8.0.38-r0-20261206-dev` | the same plus busybox and apk. Never moves. |
| `8.0.38-r0`, `8.0` | the newest build of that package, or of 8.0. Moves. |
| `8.0.38-r0-dev`, `8.0-dev` | the same for the -dev variant. Moves. |
| `9.0.8-r0`, `9.0`, `9.0-dev` | the same tags for MongoDB 9.0. |

A second build on the same day gets `.1` after the date. Each MongoDB line has its own tags, so
`8.0` never moves to 9.0. Use a dated tag or a digest when the image must never change.

## Run

The image runs as uid 999 with data in `/data/db`:

```sh
docker run -d -p 27017:27017 -v mongo-data:/data/db ghcr.io/jaturu/mongod:8.0
```

The entrypoint is `mongod-entrypoint`, which runs mongod with the arguments given. Arguments
replace the default `--bind_ip_all --dbpath /data/db`.

## Access control

To start with access control, set `MONGO_INITDB_ROOT_USERNAME` and `MONGO_INITDB_ROOT_PASSWORD`,
or the `_FILE` variants for a mounted secret, as with the official mongo image. On an empty data
directory the first start creates that user with the `root` role. Every start with them set adds
`--auth`.

```sh
docker run -d -p 27017:27017 -v mongo-data:/data/db \
  -v "$PWD/root-password:/run/secrets/mongo-root:ro" \
  -e MONGO_INITDB_ROOT_USERNAME=admin -e MONGO_INITDB_ROOT_PASSWORD_FILE=/run/secrets/mongo-root \
  ghcr.io/jaturu/mongod:8.0
```

The password file must be readable by uid 999. There is no `/docker-entrypoint-initdb.d`, since
the minimal image has no shell to run scripts.

## Kubernetes

The [mongod chart](../../charts/mongod) runs one standalone mongod from this image.
