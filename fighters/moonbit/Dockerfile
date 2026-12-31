FROM debian:trixie-slim AS toolchain
# git keeps the package index. gcc turns MoonBit's C into machine code.
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl gcc git libc6-dev && rm -rf /var/lib/apt/lists/*
ENV MOON_HOME=/opt/moon PATH=/opt/moon/bin:/usr/local/bin:/usr/bin:/bin
# MoonBit's own installer. It also compiles the standard library, once per machine.
RUN curl -fsSL https://cli.moonbitlang.com/install/unix.sh -o /tmp/install.sh && bash /tmp/install.sh && rm /tmp/install.sh && moon version --all

FROM toolchain AS native-dev

FROM debian:trixie-slim AS native-app
