# mongosh

`ghcr.io/jaturu/mongosh` holds mongosh, built from source in
[mongodb-wolfi](https://github.com/Jaturu/mongodb-wolfi), and Wolfi's `mongo-tools`: mongodump,
mongorestore, mongoexport, mongoimport, mongostat, mongotop and mongofiles. No server. It runs as
uid 65532 and the entrypoint is `mongosh`.

## Tags

| Tag | Contents |
| --- | --- |
| `2.14.3-r0-20261206` | mongosh 2.14.3-r0 built on that UTC day. Never moves. |
| `2.14.3-r0`, `2.14` | the newest build of that package, or of 2.14. Moves. |

Every tag has a `-dev` variant that adds busybox and apk for scripts, such as `2.14-dev`.

## Run

```sh
docker run --rm -it ghcr.io/jaturu/mongosh:2.14 mongodb://mongod.example:27017
docker run --rm --entrypoint mongodump ghcr.io/jaturu/mongosh:2.14 --uri mongodb://mongod.example:27017 --archive > backup.archive
```

Client-side field level encryption and Queryable Encryption are not available in this mongosh,
since Wolfi has no libmongocrypt package.
