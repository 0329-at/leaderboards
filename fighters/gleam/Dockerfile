FROM ghcr.io/gleam-lang/gleam:v1.20.0-scratch AS compiler
FROM erlang:slim AS beam-dev
# gleam fetches packages over HTTPS, and this image has no root certificates.
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates && rm -rf /var/lib/apt/lists/*
COPY --from=compiler /bin/gleam /usr/local/bin/gleam

# The runtime a real deployment ships: the virtual machine without its debug symbols, and only the libraries this program uses.
FROM erlang:slim AS runtime
RUN apt-get update && apt-get install -y --no-install-recommends binutils
RUN cd /usr/local/lib/erlang && mkdir /otp && cp -a --parents bin releases erts-*/bin lib/kernel-*/ebin lib/stdlib-*/ebin lib/crypto-*/ebin lib/crypto-*/priv /otp && strip /otp/erts-*/bin/beam.smp

FROM debian:trixie-slim AS beam-app
RUN apt-get update && apt-get install -y --no-install-recommends libsctp1 libssl3t64 libstdc++6 libtinfo6 && rm -rf /var/lib/apt/lists/*
COPY --from=runtime /otp /usr/local/lib/erlang
RUN ln -s ../lib/erlang/bin/erl /usr/local/bin/erl
