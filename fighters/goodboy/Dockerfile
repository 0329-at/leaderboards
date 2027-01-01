FROM debian:trixie-slim AS toolchain
ARG REV=b534068e1083b3119bee12e0c837695cb7acd0cd
ARG SHA256=14d38529b479857af8bf92f566fe776a4d77007edce65e51a3a6ca48fa20dd82
WORKDIR /src
RUN apt-get update && apt-get install -y --no-install-recommends \
        ca-certificates curl gcc libc6-dev binutils musl-tools musl-dev tcc \
    && curl -fsSL --retry 3 "https://codeload.github.com/catoncat/goodboy/tar.gz/${REV}" -o /tmp/goodboy.tar.gz \
    && echo "${SHA256}  /tmp/goodboy.tar.gz" | sha256sum -c - \
    && tar -xzf /tmp/goodboy.tar.gz --strip-components=1 \
    && sh tools/kit-linux.sh /opt/goodboy

FROM debian:trixie-slim AS native-dev
COPY --from=toolchain /opt/goodboy /opt/goodboy
ENV PATH="/opt/goodboy:$PATH"
RUN goodboy --version

FROM debian:trixie-slim AS native-app
