FROM golang:1-trixie AS toolchain

# The compiler alone: this program needs no C.
FROM debian:trixie-slim AS gc-dev
COPY --from=toolchain /usr/local/go /usr/local/go
ENV PATH=/usr/local/go/bin:/usr/local/bin:/usr/bin:/bin CGO_ENABLED=0 GOTOOLCHAIN=local
# Go compiles its own standard library once per machine and keeps it.
RUN go build std && go vet errors

FROM debian:trixie-slim AS gc-app
