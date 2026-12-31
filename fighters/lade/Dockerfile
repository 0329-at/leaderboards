FROM debian:trixie-slim AS toolchain
ARG VERSION=v0.1.0
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl clang make libc6-dev \
 && mkdir /opt/lade \
 && curl -fsSL "https://github.com/lade-lang/ladec-native/releases/download/$VERSION/ladec-native-$VERSION-linux-$(uname -m).tar.gz" | tar -xz -C /opt/lade \
 && test -x /opt/lade/bin/ladec-native \
 && apt-get purge -y --auto-remove ca-certificates curl && rm -rf /var/lib/apt/lists/*
ENV PATH=/opt/lade/bin:/usr/local/bin:/usr/bin:/bin

FROM toolchain AS native-dev
RUN printf 'export fn main(): i32 { 0 }\n' > /tmp/hello.lade \
 && ladec-native --target c --emit-bin /tmp/hello /tmp/hello.lade \
 && /tmp/hello \
 && rm -rf /tmp/hello /tmp/hello.lade /tmp/lade-runtime-c-*

FROM debian:trixie-slim AS native-app
