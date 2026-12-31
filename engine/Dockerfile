# Builds the clock so that it runs in any image.
FROM debian:trixie-slim
RUN apt-get update && apt-get install -y --no-install-recommends gcc libc6-dev
COPY clock.c /
RUN gcc -O2 -static clock.c -o clock
