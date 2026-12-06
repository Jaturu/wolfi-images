# wolfi-images

Minimal container images on [Wolfi](https://wolfi.dev) for MongoDB and Java 21, and a Helm chart
for `mongod`. The images are assembled with [apko](https://github.com/chainguard-dev/apko) from
Wolfi's packages. MongoDB comes from the `mongod-8.0`, `mongod-9.0` and `mongosh` apks built from
source in [mongodb-wolfi](https://github.com/Jaturu/mongodb-wolfi), which also publishes its tests.
Each image has a folder under `images/`.

## Images

`ghcr.io/jaturu/mongod`, for x86_64 and aarch64:

| Tag | Contents |
| --- | --- |
| `8.0.38-r0-20261201` | mongod and the libraries it needs. No shell, no package manager. Never moves. |
| `8.0.38-r0-20261201-dev` | the same plus busybox and apk. Never moves. |
| `8.0.38-r0`, `8.0` | the newest build of that package, or of 8.0. Moves. |
| `8.0.38-r0-dev`, `8.0-dev` | the same for the -dev variant. Moves. |
| `9.0.8-r0`, `9.0`, `9.0-dev` | the same tags for MongoDB 9.0. |

The first part is the apk's version, the date is the UTC day the image was built. A second build
on the same day gets `.1` after the date. Use a dated tag or a digest when the image must never
change. Each MongoDB line has its own tags, so `8.0` never moves to 9.0.

Both run as uid 999 with data in `/data/db`:

```sh
docker run -d -p 27017:27017 -v mongo-data:/data/db ghcr.io/jaturu/mongod:8.0
```

The entrypoint is `mongod-entrypoint`, which runs mongod with the arguments given. Arguments replace
the default `--bind_ip_all --dbpath /data/db`.

To start with access control, set `MONGO_INITDB_ROOT_USERNAME` and `MONGO_INITDB_ROOT_PASSWORD`,
or the `_FILE` variants for a mounted secret, as with the official mongo image. On an empty data
directory the first start creates that user with the `root` role, and every start with them set
adds `--auth`:

```sh
docker run -d -p 27017:27017 -v mongo-data:/data/db \
  -v "$PWD/root-password:/run/secrets/mongo-root:ro" \
  -e MONGO_INITDB_ROOT_USERNAME=admin -e MONGO_INITDB_ROOT_PASSWORD_FILE=/run/secrets/mongo-root \
  ghcr.io/jaturu/mongod:8.0
```

The password file must be readable by uid 999. There is no `/docker-entrypoint-initdb.d`, since
the minimal image has no shell to run scripts.

### Client image

`ghcr.io/jaturu/mongosh` holds mongosh, built from source in mongodb-wolfi, and Wolfi's
`mongo-tools` (mongodump, mongorestore, mongoexport, mongoimport, mongostat, mongotop,
mongofiles). No server. It runs as uid 65532, and the entrypoint is `mongosh`. Tags follow the same
scheme with mongosh's version, such as `2.14.3-r0-20261201`, `2.14.3-r0` and `2.14`, each with a
`-dev` variant that adds busybox and apk for scripts.

```sh
docker run --rm -it ghcr.io/jaturu/mongosh:2.14 mongodb://mongod.example:27017
docker run --rm --entrypoint mongodump ghcr.io/jaturu/mongosh:2.14 --uri mongodb://mongod.example:27017 --archive > backup.archive
```

Client-side field level encryption and Queryable Encryption are not available in this mongosh,
since Wolfi has no libmongocrypt package.

### Java images

`ghcr.io/jaturu/java21-jre-headless` holds Wolfi's `openjdk-21-jre-headless` and the CA
certificates. No shell. It runs as uid 65532 in `/home/nonroot` and the entrypoint is `java`.

```sh
docker run --rm ghcr.io/jaturu/java21-jre-headless -version
```

`ghcr.io/jaturu/java21-mongod-8.0` and `ghcr.io/jaturu/java21-mongod-9.0` add mongod from
mongodb-wolfi. They are bases for apps that run on Java with a local mongod, so they have no
entrypoint. They run as uid 65532 and `/data/db` belongs to that user.

```sh
docker run --rm --entrypoint mongod ghcr.io/jaturu/java21-mongod-8.0 --version
```

| Image | Fixed tag | Moving tags |
| --- | --- | --- |
| `java21-jre-headless` | `21.0.13.1-r2-20261206` | `21.0.13.1-r2`, `latest` |
| `java21-mongod-8.0` | `21.0.13.1-r2-8.0.38-r0-20261206` | `21.0.13.1-r2-8.0.38-r0`, `latest` |

The first part is the Wolfi OpenJDK version and the second the mongod version. Every tag also has
a `-dev` variant with busybox and apk, such as `latest-dev`.

## When images are built

Images are built only when a package in them has a new version, when an image's folder here
changes, or by hand for an exception rebuild. `plan.sh` checks once a day for new mongod and
mongosh releases in mongodb-wolfi and new OpenJDK 21 updates in Wolfi. A new Wolfi revision of the
same OpenJDK update does not start a build. Images are never rebuilt on a schedule.

Every build is smoke tested on both architectures first. The mongod image takes writes and reads.
The client image runs mongosh and a mongodump and mongorestore round trip against the published
mongod image. The Java images run `java`, check the trust store and with mongod take a write and a
read.

## Security

A daily rescan checks the newest image of each folder against current vulnerability data. mongod
and mongosh are matched through their package SBOMs from mongodb-wolfi. Each table compares one of
our images with stock images that could take its place. A fixable High or Critical finding in our
images opens an issue. `./rescan.sh out && ./rescan.py out` runs the same rescan locally
and needs Docker and a signed in gh.

<!-- security-table:start -->
### mongod:8.0

| Image | Critical | High | Medium | Low |
|---|---|---|---|---|
| **`mongod:8.0`** | **0** | **0** | **0** | **0** |
| `mongo:8.0` | 0 | 3 | 48 | 5 |

### mongod:9.0

| Image | Critical | High | Medium | Low |
|---|---|---|---|---|
| **`mongod:9.0`** | **0** | **0** | **0** | **0** |
| `mongo:9.0` | 0 | 3 | 65 | 4 |

### mongosh:2.14

| Image | Critical | High | Medium | Low |
|---|---|---|---|---|
| **`mongosh:2.14`** | **0** | **0** | **0** | **0** |

### java21-jre-headless:latest

| Image | Critical | High | Medium | Low |
|---|---|---|---|---|
| **`java21-jre-headless:latest`** | **0** | **0** | **0** | **0** |
| `eclipse-temurin:21-jre` | 0 | 0 | 63 | 5 |
| `cgr.dev/chainguard/jre:latest (newest Java, not 21)` | 0 | 0 | 3 | 0 |
| `ubuntu:24.04 + openjdk-21-jre-headless` | 0 | 0 | 34 | 6 |
| `debian:12-slim + Temurin 21 JRE` | 1 | 34 | 66 | 11 |

### java21-mongod-8.0:latest

| Image | Critical | High | Medium | Low |
|---|---|---|---|---|
| **`java21-mongod-8.0:latest`** | **0** | **0** | **0** | **0** |
| `eclipse-temurin:21-jre` | 0 | 0 | 63 | 5 |
| `cgr.dev/chainguard/jre:latest (newest Java, not 21)` | 0 | 0 | 3 | 0 |
| `ubuntu:24.04 + openjdk-21-jre-headless` | 0 | 0 | 34 | 6 |
| `debian:12-slim + Temurin 21 JRE` | 1 | 34 | 66 | 11 |
| `mongo:8.0` | 0 | 3 | 48 | 5 |

### java21-mongod-9.0:latest

| Image | Critical | High | Medium | Low |
|---|---|---|---|---|
| **`java21-mongod-9.0:latest`** | **0** | **0** | **0** | **0** |
| `eclipse-temurin:21-jre` | 0 | 0 | 63 | 5 |
| `cgr.dev/chainguard/jre:latest (newest Java, not 21)` | 0 | 0 | 3 | 0 |
| `ubuntu:24.04 + openjdk-21-jre-headless` | 0 | 0 | 34 | 6 |
| `debian:12-slim + Temurin 21 JRE` | 1 | 34 | 66 | 11 |
| `mongo:9.0` | 0 | 3 | 65 | 4 |

Known vulnerabilities for linux/amd64 found by Grype on 2026-12-06. Each CVE counts once. The other rows are stock images that could stand in for ours. Re-scanned daily. [Full findings](docs/security-status.md).
<!-- security-table:end -->

Each build is a release in this repository with the image digests and a lock file listing every
package in each image at its exact version. Images are signed with cosign, keyless:

```sh
cosign verify ghcr.io/jaturu/mongod:8.0 \
  --certificate-identity-regexp '^https://github.com/Jaturu/(wolfi-images|mongodb-wolfi-docker)/' \
  --certificate-oidc-issuer https://token.actions.githubusercontent.com
```

Images built since the move to this name also carry apko's SPDX SBOM as a signed attestation and
SLSA build provenance. The release notes list the Grype counts at build time.

```sh
cosign verify-attestation --type spdxjson ghcr.io/jaturu/java21-jre-headless \
  --certificate-identity-regexp '^https://github.com/Jaturu/wolfi-images/' \
  --certificate-oidc-issuer https://token.actions.githubusercontent.com
gh attestation verify oci://ghcr.io/jaturu/java21-jre-headless --repo Jaturu/wolfi-images
```

## Helm chart

`charts/mongod` runs one standalone mongod from the minimal image, with a PersistentVolumeClaim,
a read only root filesystem and no service account token. Its README covers the values and how
to turn on authentication.

From the OCI registry:

```sh
helm install mongod oci://ghcr.io/jaturu/charts/mongod --namespace db --create-namespace
```

or from the Helm repository:

```sh
helm repo add wolfi-images https://jaturu.github.io/wolfi-images
helm install mongod wolfi-images/mongod --namespace db --create-namespace
```

The chart has its own workflow and versions. Chart changes run lint, template unit tests,
kubeconform and an install test on kind. A new chart version becomes a GitHub release, goes into
the Helm repository's index on GitHub Pages, and is pushed to the registry and signed.
Chart releases never rebuild the images, and image changes never touch the chart.

## Build locally

Needs Docker and Python 3. `./images.sh <name> <version> test` builds both variants of
`images/<name>` for the host's architecture from the published apk repository and runs the smoke test. The java21-mongod
images also need `JAVA_VERSION`, the `openjdk-21-jre-headless` version. `make test-all` runs
the chart checks and needs helm with the helm-unittest plugin, kubeconform, helm-docs and
shellcheck.

## License

The configuration, scripts and workflows are under the Apache License 2.0 in `LICENSE`. MongoDB
itself is under the Server Side Public License (SSPL) v1, and the images carry its license text.
