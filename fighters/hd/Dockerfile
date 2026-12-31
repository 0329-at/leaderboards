FROM debian:trixie-slim AS hd-dev
ARG VERSION=v0.0.16
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl \
 && curl -fsSL "https://github.com/HerringtonDarkholme/hd-lang/releases/download/$VERSION/hd-$(uname -m)-unknown-linux-gnu.tar.gz" | tar -xz -C /opt \
 && mv "$(dirname "$(find /opt -type f -name hd -perm -u+x | head -n 1)")" /opt/hd \
 && apt-get purge -y --auto-remove ca-certificates curl && rm -rf /var/lib/apt/lists/*
ENV PATH=/opt/hd:/usr/local/bin:/usr/bin:/bin

FROM debian:trixie-slim AS hd-app
COPY --from=hd-dev /opt/hd /opt/hd
ENV PATH=/opt/hd:/usr/local/bin:/usr/bin:/bin
