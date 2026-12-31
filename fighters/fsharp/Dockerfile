FROM mcr.microsoft.com/dotnet/sdk:11.0 AS toolchain

# .NET takes SHA-256 from OpenSSL. The compiler gets by without the ICU tables, like the program itself.
FROM debian:trixie-slim AS coreclr-dev
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates libssl3t64 libstdc++6 && rm -rf /var/lib/apt/lists/*
COPY --from=toolchain /usr/share/dotnet /usr/share/dotnet
ENV PATH=/usr/share/dotnet:/usr/local/bin:/usr/bin:/bin DOTNET_SYSTEM_GLOBALIZATION_INVARIANT=1 DOTNET_CLI_TELEMETRY_OPTOUT=1 DOTNET_NOLOGO=1

# The runtime without the web server, which this program doesn't use.
FROM debian:trixie-slim AS coreclr-app
RUN apt-get update && apt-get install -y --no-install-recommends libssl3t64 libstdc++6 && rm -rf /var/lib/apt/lists/*
COPY --from=toolchain /usr/share/dotnet/dotnet /usr/share/dotnet/
COPY --from=toolchain /usr/share/dotnet/host /usr/share/dotnet/host
COPY --from=toolchain /usr/share/dotnet/shared/Microsoft.NETCore.App /usr/share/dotnet/shared/Microsoft.NETCore.App
ENV PATH=/usr/share/dotnet:/usr/local/bin:/usr/bin:/bin

# The native compiler is a package of the project. It needs a linker.
FROM coreclr-dev AS aot-dev
RUN apt-get update && apt-get install -y --no-install-recommends gcc libc6-dev && rm -rf /var/lib/apt/lists/*

FROM debian:trixie-slim AS aot-app
RUN apt-get update && apt-get install -y --no-install-recommends libssl3t64 && rm -rf /var/lib/apt/lists/*
