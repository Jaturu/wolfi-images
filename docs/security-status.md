# Security status

Grype re-scanned the newest images on 2027-01-01, linux/amd64. rescan.yml rewrites this page daily. A fixable High or Critical finding opens an issue that closes once a re-scan no longer finds it.

## mongod:8.0

Not counted: the libraries compiled into `mongod`, here or in the stock `mongo` image. [mongodb-wolfi](https://github.com/Jaturu/mongodb-wolfi/blob/main/docs/security-status.md#mongod-80) lists them.

| CVE | Severity | Packages | Fixed in |
|---|---|---|---|
| CVE-2026-154739 | High | sqlite-libs 3.55.0-r0 | No fix yet |
| CVE-2026-154740 | High | sqlite-libs 3.55.0-r0 | No fix yet |
| CVE-2026-152923 | Medium | sqlite-libs 3.55.0-r0 | No fix yet |
| CVE-2026-154741 | Medium | sqlite-libs 3.55.0-r0 | No fix yet |
| CVE-2026-154742 | Medium | sqlite-libs 3.55.0-r0 | No fix yet |

Only in the -dev variant:

| CVE | Severity | Packages | Fixed in |
|---|---|---|---|
| CVE-2026-157324 | High | busybox 1.38.0-r4 | No fix yet |
| CVE-2026-157325 | Medium | busybox 1.38.0-r4 | No fix yet |

Not affected according to mongodb-wolfi's VEX, not counted:

- CVE-2017-2665 in mongod-8.0 8.0.40-r0
- CVE-2014-8180 in mongod-8.0 8.0.40-r0

## mongod:9.0

Not counted: the libraries compiled into `mongod`, here or in the stock `mongo` image. [mongodb-wolfi](https://github.com/Jaturu/mongodb-wolfi/blob/main/docs/security-status.md#mongod-90) lists them.

| CVE | Severity | Packages | Fixed in |
|---|---|---|---|
| CVE-2026-154739 | High | sqlite-libs 3.55.0-r0 | No fix yet |
| CVE-2026-154740 | High | sqlite-libs 3.55.0-r0 | No fix yet |
| CVE-2026-152923 | Medium | sqlite-libs 3.55.0-r0 | No fix yet |
| CVE-2026-154741 | Medium | sqlite-libs 3.55.0-r0 | No fix yet |
| CVE-2026-154742 | Medium | sqlite-libs 3.55.0-r0 | No fix yet |

Only in the -dev variant:

| CVE | Severity | Packages | Fixed in |
|---|---|---|---|
| CVE-2026-157324 | High | busybox 1.38.0-r4 | No fix yet |
| CVE-2026-157325 | Medium | busybox 1.38.0-r4 | No fix yet |

Not affected according to mongodb-wolfi's VEX, not counted:

- CVE-2017-2665 in mongod-9.0 9.0.9-r0
- CVE-2014-8180 in mongod-9.0 9.0.9-r0

## mongosh:2.14

Not counted: the npm modules bundled into mongosh.

No known vulnerabilities.

Only in the -dev variant:

| CVE | Severity | Packages | Fixed in |
|---|---|---|---|
| CVE-2026-157324 | High | busybox 1.38.0-r4 | No fix yet |
| CVE-2026-157325 | Medium | busybox 1.38.0-r4 | No fix yet |

## java21-jre-headless:latest

No known vulnerabilities.

Only in the -dev variant:

| CVE | Severity | Packages | Fixed in |
|---|---|---|---|
| CVE-2026-157324 | High | busybox 1.38.0-r4 | No fix yet |
| CVE-2026-157325 | Medium | busybox 1.38.0-r4 | No fix yet |

## java21-mongod-8.0:latest

Not counted: the libraries compiled into `mongod`, here or in the stock `mongo` image. [mongodb-wolfi](https://github.com/Jaturu/mongodb-wolfi/blob/main/docs/security-status.md#mongod-80) lists them.

| CVE | Severity | Packages | Fixed in |
|---|---|---|---|
| CVE-2026-154739 | High | sqlite-libs 3.55.0-r0 | No fix yet |
| CVE-2026-154740 | High | sqlite-libs 3.55.0-r0 | No fix yet |
| CVE-2026-152923 | Medium | sqlite-libs 3.55.0-r0 | No fix yet |
| CVE-2026-154741 | Medium | sqlite-libs 3.55.0-r0 | No fix yet |
| CVE-2026-154742 | Medium | sqlite-libs 3.55.0-r0 | No fix yet |

Only in the -dev variant:

| CVE | Severity | Packages | Fixed in |
|---|---|---|---|
| CVE-2026-157324 | High | busybox 1.38.0-r4 | No fix yet |
| CVE-2026-157325 | Medium | busybox 1.38.0-r4 | No fix yet |

Not affected according to mongodb-wolfi's VEX, not counted:

- CVE-2017-2665 in mongod-8.0 8.0.40-r0
- CVE-2014-8180 in mongod-8.0 8.0.40-r0

## java21-mongod-9.0:latest

Not counted: the libraries compiled into `mongod`, here or in the stock `mongo` image. [mongodb-wolfi](https://github.com/Jaturu/mongodb-wolfi/blob/main/docs/security-status.md#mongod-90) lists them.

| CVE | Severity | Packages | Fixed in |
|---|---|---|---|
| CVE-2026-154739 | High | sqlite-libs 3.55.0-r0 | No fix yet |
| CVE-2026-154740 | High | sqlite-libs 3.55.0-r0 | No fix yet |
| CVE-2026-152923 | Medium | sqlite-libs 3.55.0-r0 | No fix yet |
| CVE-2026-154741 | Medium | sqlite-libs 3.55.0-r0 | No fix yet |
| CVE-2026-154742 | Medium | sqlite-libs 3.55.0-r0 | No fix yet |

Only in the -dev variant:

| CVE | Severity | Packages | Fixed in |
|---|---|---|---|
| CVE-2026-157324 | High | busybox 1.38.0-r4 | No fix yet |
| CVE-2026-157325 | Medium | busybox 1.38.0-r4 | No fix yet |

Not affected according to mongodb-wolfi's VEX, not counted:

- CVE-2017-2665 in mongod-9.0 9.0.9-r0
- CVE-2014-8180 in mongod-9.0 9.0.9-r0

