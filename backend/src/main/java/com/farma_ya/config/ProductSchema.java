package com.farma_ya.config;

import org.springframework.boot.ApplicationRunner;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.context.annotation.Profile;
import org.springframework.dao.DataAccessException;
import org.springframework.jdbc.core.JdbcTemplate;
import java.sql.SQLException;

@Configuration
@Profile("!test & !acceptance")
public class ProductSchema {
    @Bean
    ApplicationRunner ensureProductSchema(JdbcTemplate jdbc) {
        return args -> {
            jdbc.execute("""
                    CREATE TABLE IF NOT EXISTS categoria_producto (
                        categoria_id INT AUTO_INCREMENT PRIMARY KEY,
                        nombre VARCHAR(100) NOT NULL UNIQUE
                    )
                    """);
            addColumn(jdbc, "fecha_ingreso", "DATE NULL");
            addColumn(jdbc, "fecha_caducidad", "DATE NULL");
            addColumn(jdbc, "fecha_caducidad_de_prueba", "BOOLEAN NOT NULL DEFAULT FALSE");
        };
    }

    private void addColumn(JdbcTemplate jdbc, String column, String definition) {
        String lookup = """
                SELECT COUNT(*) FROM information_schema.columns
                WHERE table_schema = DATABASE() AND table_name = 'producto' AND column_name = ?
                """;
        Integer existingColumns = jdbc.queryForObject(lookup, Integer.class, column);
        if (existingColumns != null && existingColumns > 0) {
            return;
        }

        try {
            jdbc.execute("ALTER TABLE producto ADD COLUMN " + column + " " + definition);
        } catch (DataAccessException ex) {
            // MySQL can report a duplicate column if another application instance added it first.
            if (!(ex.getMostSpecificCause() instanceof SQLException sql) || sql.getErrorCode() != 1060) throw ex;
        }
    }
}
