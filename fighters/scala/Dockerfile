FROM maven:3-eclipse-temurin-25 AS toolchain
ARG VERSION=3.10.1
# A JDK starts faster with an archive of its own classes, already loaded. It normally comes with one.
RUN test -f "$JAVA_HOME/lib/server/classes.jsa" || java -Xshare:dump
# The runtime a real deployment ships: only the modules this program uses, and the same archive for them.
RUN jlink --generate-cds-archive --add-modules java.base,jdk.unsupported --strip-debug --no-header-files --no-man-pages --output /jre
RUN file="scala3-$VERSION-$(uname -m)-pc-linux.tar.gz" && cd /tmp \
 && curl -fsSLO "https://github.com/scala/scala3/releases/download/$VERSION/$file" \
 && curl -fsSL "https://github.com/scala/scala3/releases/download/$VERSION/$file.sha256" | sha256sum -c - \
 && mkdir /opt/scala && tar -xzf "$file" --strip-components=1 -C /opt/scala && rm "$file"

FROM debian:trixie-slim AS jvm-dev
COPY --from=toolchain /opt/java/openjdk /opt/java
COPY --from=toolchain /opt/scala /opt/scala
ENV JAVA_HOME=/opt/java PATH=/opt/scala/bin:/opt/java/bin:/usr/local/bin:/usr/bin:/bin

FROM debian:trixie-slim AS jvm-app
COPY --from=toolchain /jre /opt/java
ENV PATH=/opt/java/bin:/usr/local/bin:/usr/bin:/bin
