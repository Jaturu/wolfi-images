# wolfi-images

[![Vulnerabilities](https://img.shields.io/endpoint?url=https://raw.githubusercontent.com/Jaturu/wolfi-images/main/docs/security-status.json)](docs/security-status.md)
[![Rescanned](https://img.shields.io/github/last-commit/Jaturu/wolfi-images/main?path=docs%2Fsecurity-status.md&label=rescanned)](docs/security-status.md)
[![Signed](https://img.shields.io/badge/signed-cosign%20keyless-blue)](#verify-an-image)
[![Base](https://img.shields.io/badge/base-Wolfi%2C%20no%20shell-blue)](#images)

Minimal container images on [Wolfi](https://wolfi.dev), assembled with
[apko](https://github.com/chainguard-dev/apko), and a Helm chart for `mongod`. MongoDB comes from
the apks built from source in [mongodb-wolfi](https://github.com/Jaturu/mongodb-wolfi), which also
publishes its tests. Every image is built for x86_64 and aarch64.

## Images

| Image | Contents |
| --- | --- |
| [`ghcr.io/jaturu/mongod`](images/mongod) | MongoDB server 8.0 and 9.0 |
| [`ghcr.io/jaturu/mongosh`](images/mongosh) | mongosh and the MongoDB database tools |
| [`ghcr.io/jaturu/java21-jre-headless`](images/java21-jre-headless) | OpenJDK 21 runtime |
| [`ghcr.io/jaturu/java21-mongod-8.0`](images/java21-mongod) | OpenJDK 21 runtime with mongod 8.0 |
| [`ghcr.io/jaturu/java21-mongod-9.0`](images/java21-mongod) | OpenJDK 21 runtime with mongod 9.0 |

The rescan keeps this list of tags current:

<!-- image-tags:start -->
| Image | Moving tags | Newest fixed tag |
|---|---|---|
| [`ghcr.io/jaturu/mongod`](images/mongod) | `8.0`, `8.0.40-r0` | `8.0.40-r0-20261217` |
| [`ghcr.io/jaturu/mongod`](images/mongod) | `9.0`, `9.0.9-r0` | `9.0.9-r0-20261218.1` |
| [`ghcr.io/jaturu/mongosh`](images/mongosh) | `2.14`, `2.14.4-r1` | `2.14.4-r1-20261220` |
| [`ghcr.io/jaturu/java21-jre-headless`](images/java21-jre-headless) | `latest`, `21.0.13.1-r2` | `21.0.13.1-r2-20261217` |
| [`ghcr.io/jaturu/java21-mongod-8.0`](images/java21-mongod) | `latest`, `21.0.13.1-r2-8.0.40-r0` | `21.0.13.1-r2-8.0.40-r0-20261217` |
| [`ghcr.io/jaturu/java21-mongod-9.0`](images/java21-mongod) | `latest`, `21.0.13.1-r2-9.0.9-r0` | `21.0.13.1-r2-9.0.9-r0-20261218.1` |
<!-- image-tags:end -->

Moving tags follow each new build. A fixed tag ends in the UTC build date and never moves. A
second build on the same day gets `.1` after the date. Every tag has a `-dev` variant that adds
busybox and apk, such as `8.0-dev`. The minimal images have no shell and no package manager. Each
image's folder has how to run it. All tags are listed on the
[packages page](https://github.com/Jaturu?tab=packages&repo_name=wolfi-images).

## When images are built

`plan.sh` checks once a day, and right after a mongodb-wolfi release. It builds an image when:

- mongodb-wolfi has a new mongod or mongosh release, or Wolfi has a new OpenJDK 21 update.
- Any package in the image is behind Wolfi and the image is at least a week old.
- A newer package fixes an open High or Critical finding. This does not wait for the week. Findings
  in Go's standard library do wait, because the scan does not name the package that holds them.

An image whose packages are all current is not rebuilt. A change to an image's folder here also
builds it, and any image can be built by hand.

Every build is smoke tested on both architectures first. The mongod image takes writes and reads.
The client image runs mongosh and a mongodump and mongorestore round trip against the published
mongod image. The Java images run `java`, check the trust store and with mongod take a write and a
read.

## Security

A daily rescan checks the newest image of each folder against current vulnerability data. mongod is
matched by its MongoDB version through its package SBOM from mongodb-wolfi. A note under a table
says what its counts leave out. Each table compares one of our images with stock images that could
take its place. A fixable High or Critical finding in our images opens an issue. `./rescan.sh out &&
./rescan.py out` runs the same rescan locally and needs Docker and a signed in gh.

<!-- security-table:start -->
### mongod:8.0

| Image | Critical | High | Medium | Low |
|---|---|---|---|---|
| **`ghcr.io/jaturu/mongod:8.0`** | **0** | **1** | **0** | **1** |
| `docker.io/library/mongo:8.0` | 0 | 8 | 55 | 7 |

Not counted: the libraries compiled into `mongod`, here or in the stock `mongo` image. [mongodb-wolfi](https://github.com/Jaturu/mongodb-wolfi/blob/main/docs/security-status.md#mongod-80) lists them.

### mongod:9.0

| Image | Critical | High | Medium | Low |
|---|---|---|---|---|
| **`ghcr.io/jaturu/mongod:9.0`** | **0** | **1** | **0** | **1** |
| `docker.io/library/mongo:9.0` | 0 | 9 | 88 | 5 |

Not counted: the libraries compiled into `mongod`, here or in the stock `mongo` image. [mongodb-wolfi](https://github.com/Jaturu/mongodb-wolfi/blob/main/docs/security-status.md#mongod-90) lists them.

### mongosh:2.14

| Image | Critical | High | Medium | Low |
|---|---|---|---|---|
| **`ghcr.io/jaturu/mongosh:2.14`** | **0** | **1** | **0** | **1** |

Not counted: the npm modules bundled into mongosh.

### java21-jre-headless:latest

| Image | Critical | High | Medium | Low |
|---|---|---|---|---|
| **`ghcr.io/jaturu/java21-jre-headless:latest`** | **0** | **1** | **0** | **1** |
| `docker.io/library/eclipse-temurin:21-jre` | 0 | 6 | 102 | 6 |
| `cgr.dev/chainguard/jre:latest (newest Java, not 21)` | 0 | 1 | 3 | 1 |
| `docker.io/library/ubuntu:24.04 + openjdk-21-jre-headless` | 0 | 1 | 41 | 6 |
| `docker.io/library/debian:12-slim + Temurin 21 JRE` | 3 | 25 | 61 | 11 |

### java21-mongod-8.0:latest

| Image | Critical | High | Medium | Low |
|---|---|---|---|---|
| **`ghcr.io/jaturu/java21-mongod-8.0:latest`** | **0** | **1** | **0** | **1** |
| `docker.io/library/eclipse-temurin:21-jre` | 0 | 6 | 102 | 6 |
| `cgr.dev/chainguard/jre:latest (newest Java, not 21)` | 0 | 1 | 3 | 1 |
| `docker.io/library/ubuntu:24.04 + openjdk-21-jre-headless` | 0 | 1 | 41 | 6 |
| `docker.io/library/debian:12-slim + Temurin 21 JRE` | 3 | 25 | 61 | 11 |
| `docker.io/library/mongo:8.0` | 0 | 8 | 55 | 7 |

Not counted: the libraries compiled into `mongod`, here or in the stock `mongo` image. [mongodb-wolfi](https://github.com/Jaturu/mongodb-wolfi/blob/main/docs/security-status.md#mongod-80) lists them.

### java21-mongod-9.0:latest

| Image | Critical | High | Medium | Low |
|---|---|---|---|---|
| **`ghcr.io/jaturu/java21-mongod-9.0:latest`** | **0** | **1** | **0** | **1** |
| `docker.io/library/eclipse-temurin:21-jre` | 0 | 6 | 102 | 6 |
| `cgr.dev/chainguard/jre:latest (newest Java, not 21)` | 0 | 1 | 3 | 1 |
| `docker.io/library/ubuntu:24.04 + openjdk-21-jre-headless` | 0 | 1 | 41 | 6 |
| `docker.io/library/debian:12-slim + Temurin 21 JRE` | 3 | 25 | 61 | 11 |
| `docker.io/library/mongo:9.0` | 0 | 9 | 88 | 5 |

Not counted: the libraries compiled into `mongod`, here or in the stock `mongo` image. [mongodb-wolfi](https://github.com/Jaturu/mongodb-wolfi/blob/main/docs/security-status.md#mongod-90) lists them.

Known vulnerabilities for linux/amd64 found by Grype on 2026-12-22. Each CVE counts once. The first row is the image from this repository and the other rows are stock images that could stand in for it. Re-scanned daily. [Full findings](docs/security-status.md).
<!-- security-table:end -->

Each build is a release in this repository with the image digests and a lock file listing every
package in each image at its exact version. The release notes list the Grype counts at build time.

## Verify an image

Images are signed with cosign, keyless:

```sh
cosign verify ghcr.io/jaturu/mongod:8.0 \
  --certificate-identity-regexp '^https://github.com/Jaturu/(wolfi-images|mongodb-wolfi-docker)/' \
  --certificate-oidc-issuer https://token.actions.githubusercontent.com
```

Images built since the move to this name also carry apko's SPDX SBOM as a signed attestation and
SLSA build provenance:

```sh
cosign verify-attestation --type spdxjson ghcr.io/jaturu/java21-jre-headless \
  --certificate-identity-regexp '^https://github.com/Jaturu/wolfi-images/' \
  --certificate-oidc-issuer https://token.actions.githubusercontent.com
gh attestation verify oci://ghcr.io/jaturu/java21-jre-headless --repo Jaturu/wolfi-images
```

## Helm chart

[`charts/mongod`](charts/mongod) runs one standalone mongod from the minimal image. Its README
covers the values and how to turn on authentication.

```sh
helm install mongod oci://ghcr.io/jaturu/charts/mongod --namespace db --create-namespace
```

The chart has its own workflow and versions. Chart releases never rebuild the images, and image
changes never touch the chart.

## Build locally

Needs Docker and Python 3. `./images.sh <name> <version> test` builds both variants of
`images/<name>` for the host's architecture from the published apk repository and runs the smoke
test. The java21-mongod images also need `JAVA_VERSION`, the `openjdk-21-jre-headless` version.
`make test-all` runs the chart checks and needs helm with the helm-unittest plugin, kubeconform,
helm-docs and shellcheck.

## License

The configuration, scripts and workflows are under the Apache License 2.0 in `LICENSE`. MongoDB
itself is under the Server Side Public License (SSPL) v1, and the images carry its license text.
