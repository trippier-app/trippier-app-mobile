# Security Policy

## Supported versions

Security fixes land on `main` and the most recent tagged release.

## Reporting a vulnerability

Do not open a public issue for security problems. Report privately via GitHub
Security Advisories:

https://github.com/trippier-app/trippier-app-mobile/security/advisories/new

Or email the maintainer at ulyssemercadal@kakao.com.

Please include:

- a description of the issue and its impact,
- steps to reproduce (a proof of concept if you have one).

We aim to acknowledge reports within 72 hours and to ship a fix or mitigation
for confirmed issues as fast as is practical.

## Scope

In scope: token storage on the device, unsafe handling of API responses and deep
links, and any secret bundled into the app beyond the intentionally
client-exposed `MAPTILER_*` values.

Out of scope: issues requiring a rooted/jailbroken device, physical access, or an
already-compromised host.
