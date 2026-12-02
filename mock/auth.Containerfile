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

FROM eclipse-temurin:17-jre-alpine
# curl is for the compose healthcheck.
RUN apk add --no-cache curl \
 && addgroup -S app && adduser -S -G app -h /usr/src app
USER app
WORKDIR /usr/src/app
COPY --from=build /usr/src/target/fdx-mock-auth-server-*.jar app.jar
# Upstream also copies its resources next to the jar. The app reads them from the
# classpath, so this is only for parity with upstream.
COPY src/main/resources src/main/resources
EXPOSE 8080 8081
CMD ["java", "--add-opens", "java.base/java.io=ALL-UNNAMED", "-jar", "app.jar"]
