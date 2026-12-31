FROM maven:3-eclipse-temurin-25 AS toolchain
# The runtime a real deployment ships: only the modules this program uses.
RUN jlink --add-modules java.base,java.desktop,java.sql,java.xml --strip-debug --no-header-files --no-man-pages --output /jre

FROM debian:trixie-slim AS hotspot-dev
COPY --from=toolchain /opt/java/openjdk /opt/java
COPY --from=toolchain /usr/share/maven /opt/maven
ENV JAVA_HOME=/opt/java PATH=/opt/java/bin:/opt/maven/bin:/usr/local/bin:/usr/bin:/bin

FROM debian:trixie-slim AS hotspot-app
COPY --from=toolchain /jre /opt/java
ENV PATH=/opt/java/bin:/usr/local/bin:/usr/bin:/bin
