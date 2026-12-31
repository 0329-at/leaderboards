FROM gradle:9-jdk25 AS toolchain
# A JDK starts faster with an archive of its own classes, already loaded. It normally comes with one.
RUN test -f "$JAVA_HOME/lib/server/classes.jsa" || java -Xshare:dump
# The runtime a real deployment ships: only the modules this program uses, and the same archive for them.
RUN jlink --generate-cds-archive --add-modules java.base --strip-debug --no-header-files --no-man-pages --output /jre

# The compiler is a package of the project, like in any Kotlin project, so Gradle fetches it.
FROM debian:trixie-slim AS jvm-dev
COPY --from=toolchain /opt/java/openjdk /opt/java
COPY --from=toolchain /opt/gradle /opt/gradle
ENV JAVA_HOME=/opt/java PATH=/opt/java/bin:/opt/gradle/bin:/usr/local/bin:/usr/bin:/bin

FROM debian:trixie-slim AS jvm-app
COPY --from=toolchain /jre /opt/java
ENV PATH=/opt/java/bin:/usr/local/bin:/usr/bin:/bin
