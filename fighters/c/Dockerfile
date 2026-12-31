# Every stage starts from the same empty Linux image, so what a stage adds is what C needs.
FROM debian:trixie-slim AS libraries
RUN apt-get update && apt-get install -y --no-install-recommends make libc6-dev libcjson-dev libgmp-dev libssl-dev uthash-dev

# GCC brings its static analyzer and the sanitizers along.
FROM libraries AS gcc-dev
RUN apt-get install -y --no-install-recommends gcc && rm -rf /var/lib/apt/lists/*

# Clang keeps its analyzer in clang-tidy, and the sanitizers in libclang-rt-dev.
FROM libraries AS clang-dev
RUN apt-get install -y --no-install-recommends clang clang-tidy libclang-rt-dev && rm -rf /var/lib/apt/lists/*

FROM debian:trixie-slim AS gcc-app
RUN apt-get update && apt-get install -y --no-install-recommends libcjson1 libgmp10 libssl3t64 && rm -rf /var/lib/apt/lists/*

FROM gcc-app AS clang-app
