package com.cosmeticanalysis.backend.catalog;

import java.io.BufferedReader;
import java.io.IOException;
import java.io.InputStreamReader;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.List;
import org.springframework.core.io.ClassPathResource;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class EuGlossaryImporter {
    static final String SOURCE = "EU-2025-1175";
    static final int ENTRY_COUNT = 30_418;
    private static final String URL = "https://eur-lex.europa.eu/eli/dec_impl/2025/1175/oj/eng";
    private final JdbcTemplate jdbc;

    public EuGlossaryImporter(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Transactional(rollbackFor = IOException.class)
    public Report importGlossary() throws IOException {
        jdbc.update("""
                INSERT INTO catalog_sources (code, title, source_url, release, reuse_url)
                VALUES (?, 'European Commission cosmetic ingredient names glossary', ?, '2025/1175',
                        'https://eur-lex.europa.eu/content/legal-notice/legal-notice.html?locale=en')
                ON CONFLICT (code) DO NOTHING
                """, SOURCE, URL);
        // Serialize repeat imports of the same release.
        jdbc.queryForObject("SELECT code FROM catalog_sources WHERE code = ? FOR UPDATE", String.class, SOURCE);
        int count = jdbc.queryForObject(
                "SELECT count(*) FROM ingredient_source_entries WHERE source_code = ?", Integer.class, SOURCE);
        if (count == ENTRY_COUNT) {
            return new Report(0, count);
        }

        jdbc.execute("""
                CREATE TEMP TABLE glossary_stage (
                    entry_number integer PRIMARY KEY, name text NOT NULL, normalized text NOT NULL
                ) ON COMMIT DROP
                """);
        try (var reader = new BufferedReader(new InputStreamReader(
                new ClassPathResource("catalog/eu-2025-1175.tsv").getInputStream(), StandardCharsets.UTF_8))) {
            jdbc.batchUpdate("INSERT INTO glossary_stage VALUES (?, ?, ?)", readRows(reader), 500,
                    (statement, row) -> {
                        statement.setInt(1, row.number());
                        statement.setString(2, row.name());
                        statement.setString(3, CatalogName.key(row.name()));
                    });
        }
        int added = jdbc.update("""
                INSERT INTO ingredients (inci_name, normalized_name, source_ref)
                SELECT DISTINCT ON (s.normalized) s.name, s.normalized,
                       ? || '#annex-entry-' || s.entry_number
                FROM glossary_stage s
                WHERE NOT EXISTS (
                    SELECT 1 FROM ingredient_aliases a WHERE a.normalized_alias = s.normalized
                )
                ORDER BY s.normalized, s.entry_number
                ON CONFLICT (normalized_name) DO NOTHING
                """, URL);
        jdbc.update("""
                INSERT INTO ingredient_source_entries (source_code, entry_number, ingredient_id, published_name)
                SELECT ?, s.entry_number, coalesce(i.id, a.ingredient_id), s.name
                FROM glossary_stage s
                LEFT JOIN ingredients i ON i.normalized_name = s.normalized
                LEFT JOIN ingredient_aliases a ON a.normalized_alias = s.normalized
                ON CONFLICT (source_code, entry_number) DO NOTHING
                """, SOURCE);
        return new Report(added, ENTRY_COUNT);
    }

    private static List<Row> readRows(BufferedReader reader) throws IOException {
        var rows = new ArrayList<Row>(ENTRY_COUNT);
        for (String line; (line = reader.readLine()) != null;) {
            var fields = line.split("\\t", -1);
            int expected = rows.size() + 1;
            if (fields.length != 2 || !Integer.toString(expected).equals(fields[0]) || fields[1].isBlank()) {
                throw new IOException("Invalid glossary entry at line " + expected);
            }
            rows.add(new Row(expected, fields[1]));
        }
        if (rows.size() != ENTRY_COUNT) {
            throw new IOException("Unexpected glossary entry count: " + rows.size());
        }
        return rows;
    }

    private record Row(int number, String name) {}

    public record Report(int addedIngredients, int sourceEntries) {}
}
