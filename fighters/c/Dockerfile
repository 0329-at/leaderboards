# Every stage starts from the same empty Linux image, so what a stage adds is what C needs.
FROM debian:trixie-slim AS libraries
RUN apt-get update && apt-get install -y --no-install-recommends make libc6-dev libcjson-dev libgmp-dev libssl-dev uthash-dev

FROM libraries AS gcc-dev
RUN apt-get install -y --no-install-recommends gcc && rm -rf /var/lib/apt/lists/*

FROM libraries AS clang-dev
RUN apt-get install -y --no-install-recommends clang && rm -rf /var/lib/apt/lists/*

FROM debian:trixie-slim AS gcc-app
RUN apt-get update && apt-get install -y --no-install-recommends libcjson1 libgmp10 libssl3t64 && rm -rf /var/lib/apt/lists/*

FROM gcc-app AS clang-app
