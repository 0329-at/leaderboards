FROM debian:trixie-slim AS toolchain
ARG VERSION=0.5.3
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl unzip \
 && case "$(uname -m)" in x86_64) zip=v_linux ;; aarch64) zip=v_linux_arm64 ;; *) echo "V has no release for $(uname -m)" >&2; exit 1 ;; esac \
 && curl -fsSL "https://github.com/vlang/v/releases/download/$VERSION/$zip.zip" -o /tmp/v.zip && unzip -q /tmp/v.zip -d /opt

# V brings TCC for debug builds. GCC is for the optimized one.
FROM debian:trixie-slim AS gcc-dev
RUN apt-get update && apt-get install -y --no-install-recommends gcc libc6-dev && rm -rf /var/lib/apt/lists/*
COPY --from=toolchain /opt/v /opt/v
RUN ln -s /opt/v/v /usr/local/bin/v
# Once per machine, V compiles its own test runner and garbage collector. A hello world does that here.
RUN mkdir /hello && cd /hello && echo "println('Hello, world!')" > hello.v && echo 'fn test_hello() {}' > hello_test.v \
 && v -o hello . && v test . && v -prod -o hello . && ./hello && rm -r /hello

FROM debian:trixie-slim AS gcc-app
