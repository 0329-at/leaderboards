FROM mcr.microsoft.com/dotnet/sdk:11.0 AS sdk
FROM mcr.microsoft.com/dotnet/runtime:11.0 AS runtime

# .NET leaves SHA-256 to the system's OpenSSL. A native program needs nothing else.
FROM debian:trixie-slim AS aot-app
RUN apt-get update && apt-get install -y --no-install-recommends libssl3t64 && rm -rf /var/lib/apt/lists/*

FROM aot-app AS coreclr-app
RUN apt-get update && apt-get install -y --no-install-recommends libstdc++6 && rm -rf /var/lib/apt/lists/*
COPY --from=runtime /usr/share/dotnet /usr/share/dotnet
ENV PATH=/usr/share/dotnet:/usr/local/bin:/usr/bin:/bin

FROM debian:trixie-slim AS coreclr-dev
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates libssl3t64 libstdc++6 && rm -rf /var/lib/apt/lists/*
COPY --from=sdk /usr/share/dotnet /usr/share/dotnet
ENV PATH=/usr/share/dotnet:/usr/local/bin:/usr/bin:/bin DOTNET_NOLOGO=1 DOTNET_CLI_TELEMETRY_OPTOUT=1 DOTNET_GENERATE_ASPNET_CERTIFICATE=0 DOTNET_SYSTEM_GLOBALIZATION_INVARIANT=1

# Native AOT links with clang.
FROM coreclr-dev AS aot-dev
RUN apt-get update && apt-get install -y --no-install-recommends clang zlib1g-dev && rm -rf /var/lib/apt/lists/*
