package com.byteflock.platformdb.cli;

import org.flywaydb.core.Flyway;
import org.flywaydb.core.api.FlywayException;
import org.flywaydb.core.api.MigrationInfo;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.*;

/**
 * MigrationRunner: Orchestrates DDL and DML migration streams independently.
 *
 * Each stream has its own Flyway configuration, migration directory, and history table.
 * This ensures DDL and DML can be deployed independently while maintaining version control.
 */
public class MigrationRunner {

    private final String dbUrl;
    private final String dbUser;
    private final String dbPassword;
    private final String environment;

    /** Allowed values for ENVIRONMENT. Only "local" may fall back to dev defaults. */
    static final Set<String> ENVIRONMENTS = Set.of("local", "stage", "qa", "uat", "prod");

    public MigrationRunner() {
        this.environment = System.getenv().getOrDefault("ENVIRONMENT", "local");
        if (!ENVIRONMENTS.contains(environment)) {
            throw new IllegalStateException("ENVIRONMENT must be one of " + ENVIRONMENTS + ", got: " + environment);
        }
        boolean local = environment.equals("local");
        this.dbUrl = requireOrDefault("DB_URL", local, "jdbc:postgresql://localhost:5432/platform");
        this.dbUser = requireOrDefault("DB_USER", local, "postgres");
        this.dbPassword = requireOrDefault("DB_PASSWORD", local, "postgres");
    }

    /** Reads a required env var. Dev defaults are allowed only for ENVIRONMENT=local. */
    private static String requireOrDefault(String name, boolean allowDefault, String devDefault) {
        String value = System.getenv(name);
        if (value != null && !value.isBlank()) {
            return value;
        }
        if (allowDefault) {
            return devDefault;
        }
        throw new IllegalStateException(name + " is required for non-local environments");
    }

    /**
     * Create a Flyway instance configured for a specific migration stream.
     * @param stream "ddl" or "dml"
     * @return Configured Flyway instance
     */
    private Flyway createFlywayForStream(String stream) {
        String migrationPath = "filesystem:db/migrations/" + stream;
        String historyTable = stream.equals("ddl")
                ? "flyway_ddl_history"
                : "flyway_dml_history";

        return Flyway.configure()
                .dataSource(dbUrl, dbUser, dbPassword)
                .locations(migrationPath)
                .table(historyTable)
                // Baselining is restricted: an unknown non-empty DB must fail, not be adopted silently.
                // DML may baseline only when this repo's DDL history already exists (DDL and DML share the default schema),
                // or when BASELINE_ON_MIGRATE=true is set for a one-time adoption.
                .baselineOnMigrate(allowBaseline(stream))
                .baselineVersion("0")
                .baselineDescription("Baseline")
                // A wrong working directory must fail, not report "up to date" with nothing found
                .failOnMissingLocations(true)
                .outOfOrder(false)
                .validateOnMigrate(true)
                .cleanDisabled(true)  // Never allow flyway clean, in any environment
                .load();
    }

    private boolean allowBaseline(String stream) {
        if (Boolean.parseBoolean(System.getenv().getOrDefault("BASELINE_ON_MIGRATE", "false"))) {
            return true;
        }
        if (!stream.equals("dml")) {
            return false;
        }
        try (Connection c = DriverManager.getConnection(dbUrl, dbUser, dbPassword);
             ResultSet rs = c.createStatement().executeQuery("select to_regclass('flyway_ddl_history') is not null")) {
            rs.next();
            return rs.getBoolean(1);
        } catch (SQLException e) {
            throw new FlywayException("Could not check for DDL history table: " + e.getMessage(), e);
        }
    }

    /**
     * Display migration information for a stream.
     */
    public void info(String stream) {
        try {
            Flyway flyway = createFlywayForStream(stream);
            MigrationInfo[] migrations = flyway.info().all();

            System.out.println("\n=== " + stream.toUpperCase() + " Migration History ===");
            System.out.println("History Table: " + (stream.equals("ddl") ? "flyway_ddl_history" : "flyway_dml_history"));
            System.out.println("Pending Migrations: " + flyway.info().pending().length);
            System.out.println();

            if (migrations.length == 0) {
                System.out.println("No migrations found.");
            } else {
                System.out.printf("%-15s %-40s %-12s %s\n", "Version", "Description", "Type", "State");
                System.out.println("----------------------------------------------------------------------");
                for (MigrationInfo m : migrations) {
                    System.out.printf("%-15s %-40s %-12s %s\n",
                            m.getVersion(),
                            m.getDescription(),
                            m.getType().name(),
                            m.getState().name());
                }
            }
            System.out.println();
        } catch (FlywayException e) {
            System.err.println("Error retrieving migration info: " + e.getMessage());
            System.exit(1);
        }
    }

    /**
     * Validate migration history for consistency.
     */
    public void validate(String stream) {
        try {
            Flyway flyway = createFlywayForStream(stream);
            flyway.validate();
            System.out.println("✓ " + stream.toUpperCase() + " migration history is valid.");
        } catch (FlywayException e) {
            System.err.println("✗ Validation failed: " + e.getMessage());
            System.exit(1);
        }
    }

    /**
     * Execute pending migrations for a stream.
     */
    public void migrate(String stream) {
        try {
            Flyway flyway = createFlywayForStream(stream);
            int migrationsRun = flyway.migrate().migrationsExecuted;

            if (migrationsRun == 0) {
                System.out.println("✓ " + stream.toUpperCase() + " is up to date. No migrations executed.");
            } else {
                System.out.println("✓ Applied " + migrationsRun + " " + stream.toUpperCase() + " migration(s).");
            }
        } catch (FlywayException e) {
            System.err.println("✗ Migration failed: " + e.getMessage());
            System.exit(1);
        }
    }

    /**
     * Run database verification checks.
     */
    public void verify() {
        try {
            System.out.println("\n=== Database Verification ===");
            System.out.println("Environment: " + environment);
            System.out.println("Database: " + dbUrl);

            // Verify both streams are valid
            validate("ddl");
            validate("dml");

            System.out.println("\n✓ Database verification complete.");
        } catch (Exception e) {
            System.err.println("✗ Verification failed: " + e.getMessage());
            System.exit(1);
        }
    }

    /**
     * Parse command-line arguments and execute appropriate action.
     */
    private static void printUsage() {
        System.out.println("Usage: MigrationRunner [OPTIONS]");
        System.out.println("\nOptions:");
        System.out.println("  --stream <ddl|dml>      Migration stream (default: both)");
        System.out.println("  --action <action>       Action to perform: info, validate, migrate, verify");
        System.out.println("\nEnvironment Variables:");
        System.out.println("  DB_URL                  PostgreSQL JDBC URL");
        System.out.println("  DB_USER                 Database user");
        System.out.println("  DB_PASSWORD             Database password");
        System.out.println("  ENVIRONMENT             Environment name (local, staging, production)");
    }

    public static void main(String[] args) {
        Map<String, String> options = new HashMap<>();

        for (int i = 0; i < args.length; i++) {
            if (args[i].startsWith("--")) {
                String key = args[i].substring(2);
                String value = i + 1 < args.length ? args[i + 1] : "";
                options.put(key, value);
                i++;
            }
        }

        String stream = options.getOrDefault("stream", "");
        String action = options.getOrDefault("action", "info");

        // Empty --stream means both streams (ddl first, then dml) for info/validate/migrate.
        if (action.isEmpty() || !Set.of("info", "validate", "migrate", "verify").contains(action)) {
            printUsage();
            System.exit(1);
        }

        MigrationRunner runner = new MigrationRunner();

        try {
            if (action.equals("info")) {
                if (!stream.isEmpty()) {
                    runner.info(stream);
                } else {
                    runner.info("ddl");
                    runner.info("dml");
                }
            } else if (action.equals("validate")) {
                if (!stream.isEmpty()) {
                    runner.validate(stream);
                } else {
                    runner.validate("ddl");
                    runner.validate("dml");
                }
            } else if (action.equals("migrate")) {
                if (!stream.isEmpty()) {
                    runner.migrate(stream);
                } else {
                    runner.migrate("ddl");
                    runner.migrate("dml");
                }
            } else if (action.equals("verify")) {
                runner.verify();
            } else {
                System.err.println("Unknown action: " + action);
                printUsage();
                System.exit(1);
            }
        } catch (Exception e) {
            System.err.println("Fatal error: " + e.getMessage());
            e.printStackTrace();
            System.exit(1);
        }
    }
}
