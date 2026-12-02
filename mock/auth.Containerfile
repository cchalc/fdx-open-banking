# Mastercard FDX mock auth server, built from pinned upstream source.
# Build context: vendor/Fdx-Mock-Auth-Server (`just mocks-fetch`).
# Mirrors upstream's Dockerfile, but swaps its EOL bases (maven:3-openjdk-17,
# alpine:3.17.3) for current Eclipse Temurin images.

# The jar is platform independent, so build it natively even for a cross-arch image.
FROM --platform=$BUILDPLATFORM maven:3-eclipse-temurin-17 AS build
WORKDIR /usr/src
COPY . .
# frontend-maven-plugin also downloads Node and Yarn here to build the consent UI.
RUN mvn -B -ntp package -Dmaven.test.skip=true

# Ubuntu-based: the Temurin 17 Alpine JRE is amd64-only, and podman on Apple Silicon needs arm64.
FROM eclipse-temurin:17-jre-noble
# curl is for the compose healthcheck.
RUN apt-get update \
 && apt-get install -y --no-install-recommends curl \
 && rm -rf /var/lib/apt/lists/* \
 && useradd --system --home-dir /usr/src --shell /usr/sbin/nologin app
USER app
WORKDIR /usr/src/app
COPY --from=build /usr/src/target/fdx-mock-auth-server-*.jar app.jar
# Upstream also copies its resources next to the jar. The app reads them from the
# classpath, so this is only for parity with upstream.
COPY src/main/resources src/main/resources
EXPOSE 8080 8081
CMD ["java", "--add-opens", "java.base/java.io=ALL-UNNAMED", "-jar", "app.jar"]
