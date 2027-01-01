FROM debian:trixie-slim AS toolchain
ARG REV=325b281cab5050e1462957d8e2158fa9d59aa315
ARG SHA256=937f5390ae376794e596b4d32752f2cd777798178483ded09458a3ccf92ced91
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
