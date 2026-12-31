# Odin links with clang, and needs the C library's headers and start files for that.
FROM debian:trixie-slim AS odin-dev
ARG VERSION=dev-2026-12a
RUN apt-get update && apt-get install -y --no-install-recommends clang libc6-dev ca-certificates curl \
 && mkdir /opt/odin && curl -fsSL "https://github.com/odin-lang/Odin/releases/download/$VERSION/odin-linux-$(dpkg --print-architecture)-$VERSION-christmas.tar.gz" | tar -xz --strip-components=1 -C /opt/odin \
 && ln -s /opt/odin/odin /usr/local/bin/odin && odin version \
 && apt-get purge -y --auto-remove ca-certificates curl && rm -rf /var/lib/apt/lists/*

FROM debian:trixie-slim AS odin-app
