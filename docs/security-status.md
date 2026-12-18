# Security status

Grype re-scanned the newest images on 2026-12-18, linux/amd64. rescan.yml rewrites this page daily. A fixable High or Critical finding opens an issue that closes once a re-scan no longer finds it.

## mongod:8.0

| CVE | Severity | Packages | Fixed in |
|---|---|---|---|
| CVE-2026-136270 | High | glibc-2.44 2.44-r35 | No fix yet |
| CVE-2026-146837 | High | glibc-2.44 2.44-r35 | No fix yet |
| CVE-2026-146838 | High | glibc-2.44 2.44-r35 | No fix yet |
| CVE-2026-145112 | Low | glibc-2.44 2.44-r35 | No fix yet |

Not affected according to mongodb-wolfi's VEX, not counted:

- CVE-2017-2665 in mongod-8.0 8.0.40-r0
- CVE-2014-8180 in mongod-8.0 8.0.40-r0

## mongod:9.0

| CVE | Severity | Packages | Fixed in |
|---|---|---|---|
| CVE-2026-136270 | High | glibc-2.44 2.44-r37 | No fix yet |
| CVE-2026-146837 | High | glibc-2.44 2.44-r37 | No fix yet |
| CVE-2026-146838 | High | glibc-2.44 2.44-r37 | No fix yet |
| CVE-2026-145112 | Low | glibc-2.44 2.44-r37 | No fix yet |

Not affected according to mongodb-wolfi's VEX, not counted:

- CVE-2017-2665 in mongod-9.0 9.0.8-r0
- CVE-2014-8180 in mongod-9.0 9.0.8-r0

## mongosh:2.14

| CVE | Severity | Packages | Fixed in |
|---|---|---|---|
| CVE-2026-136270 | High | glibc-2.44 2.44-r35 | No fix yet |
| CVE-2026-143941 | High | nodejs-24 24.22.3-r2 | 24.24.0-r0 |
| CVE-2026-143942 | High | nodejs-24 24.22.3-r2 | 24.24.0-r0 |
| CVE-2026-143943 | High | nodejs-24 24.22.3-r2 | 24.24.0-r0 |
| CVE-2026-143948 | High | nodejs-24 24.22.3-r2 | 24.24.0-r0 |
| CVE-2026-146837 | High | glibc-2.44 2.44-r35 | No fix yet |
| CVE-2026-146838 | High | glibc-2.44 2.44-r35 | No fix yet |
| CVE-2026-143884 | Medium | nodejs-24 24.22.3-r2 | 24.24.0-r0 |
| CVE-2026-143936 | Medium | nodejs-24 24.22.3-r2 | 24.24.0-r0 |
| CVE-2026-143937 | Medium | nodejs-24 24.22.3-r2 | 24.24.0-r0 |
| CVE-2026-143938 | Medium | nodejs-24 24.22.3-r2 | 24.24.0-r0 |
| CVE-2026-143940 | Medium | nodejs-24 24.22.3-r2 | 24.24.0-r0 |
| CVE-2026-143947 | Medium | nodejs-24 24.22.3-r2 | 24.24.0-r0 |
| CVE-2026-143949 | Medium | nodejs-24 24.22.3-r2 | 24.24.0-r0 |
| CVE-2026-144275 | Medium | nodejs-24 24.22.3-r2 | 24.24.0-r0 |
| CVE-2026-144276 | Medium | nodejs-24 24.22.3-r2 | 24.24.0-r0 |
| CVE-2026-144277 | Medium | nodejs-24 24.22.3-r2 | 24.24.0-r0 |
| CVE-2026-144283 | Medium | nodejs-24 24.22.3-r2 | 24.24.0-r0 |
| CVE-2026-123873 | Low | nodejs-24 24.22.3-r2 | 24.24.0-r0 |
| CVE-2026-145112 | Low | glibc-2.44 2.44-r35 | No fix yet |
| GHSA-24gr-q5gw-wc82 | Unknown | nodejs-24 24.22.3-r2 | 24.24.0-r0 |
| GHSA-2vp3-pp86-9qww | Unknown | nodejs-24 24.22.3-r2 | 24.24.0-r0 |
| GHSA-3479-wg9c-498m | Unknown | nodejs-24 24.22.3-r2 | 24.24.0-r0 |
| GHSA-58ww-26mh-px25 | Unknown | nodejs-24 24.22.3-r2 | 24.24.0-r0 |
| GHSA-6jgv-42mc-h5qq | Unknown | nodejs-24 24.22.3-r2 | 24.24.0-r0 |
| GHSA-89p5-9vjw-6269 | Unknown | nodejs-24 24.22.3-r2 | 24.24.0-r0 |
| GHSA-c2mc-f69h-26h2 | Unknown | nodejs-24 24.22.3-r2 | 24.24.0-r0 |
| GHSA-jj97-2fhq-h3wv | Unknown | nodejs-24 24.22.3-r2 | 24.24.0-r0 |
| GHSA-mvm9-crjf-84fh | Unknown | nodejs-24 24.22.3-r2 | 24.24.0-r0 |
| GHSA-prx2-6hv7-385f | Unknown | nodejs-24 24.22.3-r2 | 24.24.0-r0 |
| GHSA-qxfg-8x37-gh54 | Unknown | nodejs-24 24.22.3-r2 | 24.24.0-r0 |
| GHSA-r4mx-ww4m-rpjq | Unknown | nodejs-24 24.22.3-r2 | 24.24.0-r0 |
| GHSA-r88r-hhvc-ff4q | Unknown | nodejs-24 24.22.3-r2 | 24.24.0-r0 |
| GHSA-rgf9-prhm-37v7 | Unknown | nodejs-24 24.22.3-r2 | 24.24.0-r0 |
| GHSA-vh47-9q8p-682x | Unknown | nodejs-24 24.22.3-r2 | 24.24.0-r0 |
| GHSA-xx32-5xrf-97hj | Unknown | nodejs-24 24.22.3-r2 | 24.24.0-r0 |

## java21-jre-headless:latest

| CVE | Severity | Packages | Fixed in |
|---|---|---|---|
| CVE-2026-136270 | High | glibc-2.44 2.44-r35 | No fix yet |
| CVE-2026-146837 | High | glibc-2.44 2.44-r35 | No fix yet |
| CVE-2026-146838 | High | glibc-2.44 2.44-r35 | No fix yet |
| CVE-2026-145112 | Low | glibc-2.44 2.44-r35 | No fix yet |

## java21-mongod-8.0:latest

| CVE | Severity | Packages | Fixed in |
|---|---|---|---|
| CVE-2026-136270 | High | glibc-2.44 2.44-r35 | No fix yet |
| CVE-2026-146837 | High | glibc-2.44 2.44-r35 | No fix yet |
| CVE-2026-146838 | High | glibc-2.44 2.44-r35 | No fix yet |
| CVE-2026-145112 | Low | glibc-2.44 2.44-r35 | No fix yet |

Not affected according to mongodb-wolfi's VEX, not counted:

- CVE-2017-2665 in mongod-8.0 8.0.40-r0
- CVE-2014-8180 in mongod-8.0 8.0.40-r0

## java21-mongod-9.0:latest

| CVE | Severity | Packages | Fixed in |
|---|---|---|---|
| CVE-2026-136270 | High | glibc-2.44 2.44-r37 | No fix yet |
| CVE-2026-146837 | High | glibc-2.44 2.44-r37 | No fix yet |
| CVE-2026-146838 | High | glibc-2.44 2.44-r37 | No fix yet |
| CVE-2026-145112 | Low | glibc-2.44 2.44-r37 | No fix yet |

Not affected according to mongodb-wolfi's VEX, not counted:

- CVE-2017-2665 in mongod-9.0 9.0.8-r0
- CVE-2014-8180 in mongod-9.0 9.0.8-r0

