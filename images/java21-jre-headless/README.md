# java21-jre-headless

`ghcr.io/jaturu/java21-jre-headless` holds Wolfi's `openjdk-21-jre-headless` and the CA
certificates, for x86_64 and aarch64. No shell. It runs as uid 65532 in `/home/nonroot`, the
entrypoint is `java` and `JAVA_HOME` is `/usr/lib/jvm/default-jvm`.

## Tags

| Tag | Contents |
| --- | --- |
| `21.0.13.1-r2-20261206` | OpenJDK 21.0.13.1-r2 built on that UTC day. Never moves. |
| `21.0.13.1-r2`, `latest` | the newest build of that version, or of Java 21. Moves. |

Every tag has a `-dev` variant with busybox and apk, such as `latest-dev`. A new OpenJDK 21 update
in Wolfi starts a build. A new Wolfi revision of the same update does not.

## Run

```sh
docker run --rm ghcr.io/jaturu/java21-jre-headless -version
```
