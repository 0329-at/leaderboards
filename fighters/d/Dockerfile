FROM debian:trixie-slim AS toolchain
# LDC's own release. It brings dub and a compiled standard library along.
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl xz-utils \
 && version=$(curl -fsSL https://ldc-developers.github.io/LATEST) \
 && mkdir /opt/ldc && curl -fsSL "https://github.com/ldc-developers/ldc/releases/download/v$version/ldc2-$version-linux-$(uname -m).tar.xz" | tar -xJ --strip-components=1 -C /opt/ldc

# gcc links what LDC compiles.
FROM debian:trixie-slim AS ldc-dev
RUN apt-get update && apt-get install -y --no-install-recommends gcc libc6-dev && rm -rf /var/lib/apt/lists/*
COPY --from=toolchain /opt/ldc /opt/ldc
ENV PATH=/opt/ldc/bin:/usr/local/bin:/usr/bin:/bin

FROM debian:trixie-slim AS ldc-app
