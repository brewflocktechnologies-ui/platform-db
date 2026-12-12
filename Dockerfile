# Migrator image: the same artifact is promoted to qa, uat and prod.
# Build:  docker build -t platform-db-migrator:<git-sha> .
# Run:    see deploy/environments/README.md (deploy is not in use yet)

FROM eclipse-temurin:25-jdk AS build
WORKDIR /src
COPY . .
RUN chmod +x ./gradlew && ./gradlew --no-daemon installDist -x test

FROM eclipse-temurin:25-jre
WORKDIR /app
COPY --from=build /src/build/install/platform-db/lib /app/lib
# Flyway reads migrations relative to the working directory (filesystem:db/migrations/...).
COPY db/migrations /app/db/migrations
ENTRYPOINT ["java", "-cp", "/app/lib/*", "com.byteflock.platformdb.cli.MigrationRunner"]
# Pass the action as args, e.g. --action migrate | info | validate | verify
