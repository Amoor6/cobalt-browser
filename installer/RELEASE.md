# Cobalt release process

Cobalt is a Linux x86_64 Firefox fork distributed as manually installed tagged packages.

1. Fetch `upstream`, check out the exact tested Firefox stable tag, and rebase the linear `cobalt` patch stack onto it.
2. Build with `MOZCONFIG=cobalt/mozconfig ./mach build`.
3. Run the focused DevTools tests and `./mach test --auto`.
4. Package with `MOZCONFIG=cobalt/mozconfig ./mach package`.
5. Record the Firefox source tag, Cobalt commit, build environment, and test results in the release notes.
6. Generate a SHA-256 checksum for the package and verify it on a second Linux x86_64 device.
7. Tag the source as `cobalt-v0.x.y` and publish the package, checksum, and notes in the private `cobalt-builds` repository.

Users can install a local package with `cobalt/install.sh path/to/cobalt-*.tar.xz`. A small network installer can use `cobalt/install.sh --url PACKAGE_URL SHA256_URL` and download the full browser package from a release.

Mozilla Sync, Safe Browsing, telemetry, Chrome import, extensions, downloads, and private browsing remain Firefox-compatible. Cobalt has no built-in updater; security releases must be rebuilt and installed promptly.

Cobalt is based on Mozilla open-source technology and is not officially associated with Mozilla.
