# Migrator image: the same artifact is promoted to qa, uat and prod.
# Build:  docker build -t platform-db-migrator:<git-sha> .
# Run:    see deploy/environments/README.md (deploy is not in use yet)
#
# Base images are pinned by digest, so a build next month is the build of today. To move to a newer one, on purpose:
#   docker buildx imagetools inspect eclipse-temurin:25-jre     (and the JDK image), then change the digest below.

FROM eclipse-temurin:25-jdk@sha256:a3004be8af9de358fb952d3535a3c3475d16d32430b9dff29f91a6fb8f9c8677 AS build
WORKDIR /src
COPY . .
# The Gradle cache is a BuildKit cache mount: it never enters an image layer
RUN --mount=type=cache,target=/root/.gradle chmod +x ./gradlew && ./gradlew --no-daemon installDist -x test

FROM eclipse-temurin:25-jre@sha256:daac5882d913911e9e6a8636545b89fa774963a97a2f18f57825d288246ff15a
LABEL org.opencontainers.image.title="platform-db-migrator" \
      org.opencontainers.image.source="https://github.com/brewflocktechnologies-ui/platform-db"
WORKDIR /app
COPY --from=build /src/build/install/platform-db/lib /app/lib
# Flyway reads migrations relative to the working directory (filesystem:db/migrations/...).
COPY db/migrations /app/db/migrations
# A one-off job: it holds database credentials, so it does not run as root, and it has no service to check.
USER 1001:1001
HEALTHCHECK NONE
ENTRYPOINT ["java", "-XX:+ExitOnOutOfMemoryError", "-cp", "/app/lib/*", "com.byteflock.platformdb.cli.MigrationRunner"]
# Pass the action as args, e.g. --action migrate | info | validate | verify
