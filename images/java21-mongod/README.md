# java21-mongod

`ghcr.io/jaturu/java21-mongod-8.0` and `ghcr.io/jaturu/java21-mongod-9.0` hold the
[java21-jre-headless](../java21-jre-headless) contents plus mongod from
[mongodb-wolfi](https://github.com/Jaturu/mongodb-wolfi), for x86_64 and aarch64. They are bases
for apps that run on Java with a local mongod, so they have no entrypoint. They run as uid 65532
and `/data/db` belongs to that user. No shell.

## Tags

| Tag | Contents |
| --- | --- |
| `21.0.13.1-r2-8.0.38-r0-20261206` | OpenJDK and mongod at those versions, built on that UTC day. Never moves. |
| `21.0.13.1-r2-8.0.38-r0`, `latest` | the newest build of those versions, or of the image. Moves. |

The first part is the Wolfi OpenJDK version and the second the mongod version. The 9.0 image has
the same tags with its mongod version. Every tag has a `-dev` variant with busybox and apk, such as
`latest-dev`. A new mongod release or OpenJDK 21 update starts a build.

## Run

```sh
docker run --rm --entrypoint mongod ghcr.io/jaturu/java21-mongod-8.0 --version
```
