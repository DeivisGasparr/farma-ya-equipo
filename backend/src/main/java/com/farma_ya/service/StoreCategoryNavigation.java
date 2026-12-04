package com.farma_ya.service;

import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.dao.DuplicateKeyException;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
public class StoreCategoryNavigation implements ApplicationRunner {
    private static final String SELECT = "SELECT categorias FROM barra_categorias_tienda WHERE id = 1";
    private static final TypeReference<List<String>> CATEGORY_NAMES = new TypeReference<>() {};

    private final JdbcTemplate jdbc;
    private final ObjectMapper json;

    public StoreCategoryNavigation(JdbcTemplate jdbc, ObjectMapper json) {
        this.jdbc = jdbc;
        this.json = json;
    }

    @Override
    public void run(ApplicationArguments args) throws JsonProcessingException {
        jdbc.execute("""
                CREATE TABLE IF NOT EXISTS barra_categorias_tienda (
                    id INT PRIMARY KEY,
                    categorias TEXT NOT NULL
                )
                """);
        String defaults = json.writeValueAsString(List.of("Analgésicos", "Vitaminas", "Dermatología", "Primeros Auxilios"));
        try {
            jdbc.update("""
                    INSERT INTO barra_categorias_tienda (id, categorias)
                    SELECT 1, ? WHERE NOT EXISTS (SELECT 1 FROM barra_categorias_tienda WHERE id = 1)
                    """, defaults);
        } catch (DuplicateKeyException ignored) {
            // Another instance initialized the setting first.
        }
    }

    public List<String> getSelection() {
        return read(SELECT);
    }

    public List<String> lockSelection() {
        return read(SELECT + " FOR UPDATE");
    }

    private List<String> read(String query) {
        try {
            return json.readValue(jdbc.queryForObject(query, String.class), CATEGORY_NAMES);
        } catch (JsonProcessingException ex) {
            throw new IllegalStateException("No se pudo leer la selección de categorías de la tienda.", ex);
        }
    }

    public void saveSelection(List<String> selection) {
        try {
            jdbc.update("UPDATE barra_categorias_tienda SET categorias = ? WHERE id = 1",
                    json.writeValueAsString(selection));
        } catch (JsonProcessingException ex) {
            throw new IllegalStateException("No se pudo guardar la selección de categorías de la tienda.", ex);
        }
    }
}
