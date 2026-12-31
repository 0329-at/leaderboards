FROM debian:trixie-slim AS toolchain
ARG VERSION=0.17.1
RUN apt-get update && apt-get install -y --no-install-recommends libpcre2-dev pkgconf ca-certificates curl xz-utils \
 && mkdir /opt/zig && curl -fsSL "https://ziglang.org/download/$VERSION/zig-$(uname -m)-linux-$VERSION.tar.xz" | tar -xJ --strip-components=1 -C /opt/zig \
 && ln -s /opt/zig/zig /usr/local/bin/zig \
 && apt-get purge -y --auto-remove ca-certificates curl xz-utils && rm -rf /var/lib/apt/lists/*

# Once per machine, Zig compiles its own build system and its C translator, which takes minutes, and keeps
# them in ~/.cache/zig. A hello world that uses both does that here, so the cache holds nothing of this project.
FROM toolchain AS hello
WORKDIR /hello
COPY <<'EOF' build.zig
const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});
    const c = b.addTranslateC(.{ .root_source_file = b.path("src/c.h"), .target = target, .optimize = optimize });
    const root = b.createModule(.{
        .root_source_file = b.path("src/main.zig"),
        .target = target,
        .optimize = optimize,
        .link_libc = true,
        .imports = &.{.{ .name = "c", .module = c.createModule() }},
    });
    b.installArtifact(b.addExecutable(.{ .name = "hello", .root_module = root }));
}
EOF
COPY <<'EOF' src/c.h
#include <stdio.h>
EOF
COPY <<'EOF' src/main.zig
const c = @import("c");

pub fn main() void {
    _ = c.puts("Hello, world!");
}
EOF
RUN zig build && zig-out/bin/hello

FROM toolchain AS zig-dev
COPY --from=hello /root/.cache/zig /root/.cache/zig

FROM debian:trixie-slim AS zig-app
RUN apt-get update && apt-get install -y --no-install-recommends libpcre2-8-0 && rm -rf /var/lib/apt/lists/*
