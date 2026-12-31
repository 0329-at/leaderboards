# The official image. Crystal's own guide links static programs on Alpine, where the C library is made for it.
FROM crystallang/crystal:latest-alpine AS crystal-dev
# The arena lists the files on the disk with GNU find, and Alpine comes with a smaller one.
RUN apk add --no-cache findutils

# The program is static, so a plain Debian runs it.
FROM debian:trixie-slim AS crystal-app
