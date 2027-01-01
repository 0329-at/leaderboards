FROM debian:trixie-slim AS toolchain
ARG REV=18e4e94037383b10b6756e9bb3e1be7711f5b51e
ARG SHA256=6bc8012218ed8bfd63c8a7f8c78929aa5b64b42e92195e916fdc3b54b457a197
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
