FROM debian:trixie-slim AS toolchain
ARG REV=0e8d44e83761afd2d81afb4fb260c7828ee7f71f
ARG SHA256=8ec509680a976dd8d63de0152679d9dbdbc547a1fffd1cb600df34cf1d1eb5a9
WORKDIR /src
RUN apt-get update && apt-get install -y --no-install-recommends \
        ca-certificates curl gcc libc6-dev binutils musl-tools musl-dev tcc libtcc-dev xz-utils xzdec \
    && curl -fsSL --retry 3 "https://codeload.github.com/catoncat/goodboy/tar.gz/${REV}" -o /tmp/goodboy.tar.gz \
    && echo "${SHA256}  /tmp/goodboy.tar.gz" | sha256sum -c - \
    && tar -xzf /tmp/goodboy.tar.gz --strip-components=1 \
    && sh tools/kit-linux.sh /opt/goodboy

FROM debian:trixie-slim AS native-dev
COPY --from=toolchain /opt/goodboy /opt/goodboy
ENV PATH="/opt/goodboy:$PATH"
RUN goodboy --version

FROM debian:trixie-slim AS native-app
