FROM dart:stable AS toolchain

FROM debian:trixie-slim AS aot-dev
COPY --from=toolchain /usr/lib/dart /usr/lib/dart
# Dart has no certificates of its own, and pub needs them to fetch packages.
COPY --from=toolchain /etc/ssl/certs/ca-certificates.crt /etc/ssl/certs/ca-certificates.crt
ENV PATH=/usr/lib/dart/bin:/usr/local/bin:/usr/bin:/bin
RUN dart --disable-analytics

# The program brings its own runtime, so it runs on a plain Debian.
FROM debian:trixie-slim AS aot-app
