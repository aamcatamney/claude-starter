# syntax=docker/dockerfile:1.7

# Stage 1: build Angular client
# package-lock.json is intentionally not copied: it is generated on the host
# (often Windows) and only locks host-platform optional native deps
# (lightningcss, tailwindcss/oxide). Resolving fresh in-container pulls the
# linux-x64-gnu binaries needed at build time.
FROM node:26-bookworm-slim AS client-build
WORKDIR /src/ClientApp
COPY ClientApp/package.json ./
# The cache mount keeps downloaded tarballs between builds on a persistent builder.
RUN --mount=type=cache,target=/root/.npm npm install --no-audit --no-fund
COPY ClientApp/ ./
RUN npm run build -- --configuration production

# Stage 2: build .NET backend
FROM mcr.microsoft.com/dotnet/sdk:11.0 AS server-build
# Release workflow passes the CalVer version; local builds get the default.
ARG VERSION=0.0.0
WORKDIR /src
COPY global.json claude-starter.csproj ./
# Restore and publish share the package cache mount: publish --no-restore reads from it.
RUN --mount=type=cache,target=/root/.nuget/packages dotnet restore claude-starter.csproj
COPY . .
RUN --mount=type=cache,target=/root/.nuget/packages dotnet publish claude-starter.csproj \
    -c Release \
    -o /app/publish \
    --no-restore \
    /p:UseAppHost=false \
    /p:Version=$VERSION

# Stage 3: runtime
FROM mcr.microsoft.com/dotnet/aspnet:11.0 AS runtime
WORKDIR /app
ENV ASPNETCORE_URLS=http://+:8080 \
    ASPNETCORE_ENVIRONMENT=Production \
    DOTNET_RUNNING_IN_CONTAINER=true

COPY --from=server-build /app/publish ./
COPY --from=client-build /src/ClientApp/dist ./ClientApp/dist

USER $APP_UID
EXPOSE 8080
ENTRYPOINT ["dotnet", "claude-starter.dll"]
