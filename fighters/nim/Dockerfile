FROM nimlang/nim:2 AS toolchain

# Nim writes C and gcc turns it into machine code. nimble fetches packages with git.
FROM debian:trixie-slim AS nim-dev
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates gcc git libc6-dev && rm -rf /var/lib/apt/lists/*
COPY --from=toolchain /opt/nim/bin /opt/nim/bin
COPY --from=toolchain /opt/nim/config /opt/nim/config
COPY --from=toolchain /opt/nim/lib /opt/nim/lib
ENV PATH=/opt/nim/bin:/usr/local/bin:/usr/bin:/bin

FROM debian:trixie-slim AS nim-app
