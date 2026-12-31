FROM debian:trixie-slim AS zig-dev
ARG VERSION=0.17.1
RUN apt-get update && apt-get install -y --no-install-recommends libpcre2-dev pkgconf ca-certificates curl xz-utils \
 && mkdir /opt/zig && curl -fsSL "https://ziglang.org/download/$VERSION/zig-$(uname -m)-linux-$VERSION.tar.xz" | tar -xJ --strip-components=1 -C /opt/zig \
 && ln -s /opt/zig/zig /usr/local/bin/zig \
 && apt-get purge -y --auto-remove ca-certificates curl xz-utils && rm -rf /var/lib/apt/lists/*

FROM debian:trixie-slim AS zig-app
RUN apt-get update && apt-get install -y --no-install-recommends libpcre2-8-0 && rm -rf /var/lib/apt/lists/*
