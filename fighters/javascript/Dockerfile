FROM node:current-trixie-slim AS node-dev
FROM node-dev AS node-app

FROM oven/bun:1-debian AS bun-toolchain
FROM debian:trixie-slim AS bun-dev
COPY --from=bun-toolchain /usr/local/bin/bun /usr/local/bin/bun
FROM bun-dev AS bun-app
