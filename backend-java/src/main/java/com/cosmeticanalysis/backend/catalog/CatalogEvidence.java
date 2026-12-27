package com.cosmeticanalysis.backend.catalog;

import com.cosmeticanalysis.backend.analysis.ScoringEngine.Evidence;
import com.cosmeticanalysis.backend.analysis.ScoringEngine.TagCategory;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Repository;

@Repository
public class CatalogEvidence {
    private final JdbcClient jdbc;

    public CatalogEvidence(JdbcClient jdbc) {
        this.jdbc = jdbc;
    }

    public Map<String, String> findAliases() {
        Map<String, String> aliases = new HashMap<>();
        jdbc.sql("SELECT normalized_alias, normalized_name FROM reviewed_ingredient_aliases")
                .query(row -> { aliases.put(row.getString(1), row.getString(2)); });
        return aliases;
    }

    public Map<String, List<Evidence>> findReviewed(Set<String> names) {
        if (names.isEmpty()) {
            return Map.of();
        }
        Map<String, List<Evidence>> evidence = new HashMap<>();
        jdbc.sql("""
                SELECT coalesce(e.normalized_name, i.normalized_name) AS name, e.tag_code, t.category,
                       e.explanation, e.use_conditions, s.title, s.source_url, e.citation,
                       e.evidence_kind, e.score_eligible, e.evidence_level, e.concern_level, e.updated_on, s.release
                FROM ingredient_tag_evidence e
                LEFT JOIN ingredients i ON i.id = e.ingredient_id
                JOIN ingredient_tags t ON t.code = e.tag_code
                JOIN catalog_sources s ON s.code = e.source_code
                WHERE e.review_status = 'REVIEWED'
                  AND (e.normalized_name IN (:names) OR i.normalized_name IN (:names))
                ORDER BY e.tag_code, s.code, e.citation
                """).param("names", names).query(row -> {
            evidence.computeIfAbsent(row.getString("name"), ignored -> new ArrayList<>())
                    .add(new Evidence(row.getString("tag_code"), TagCategory.valueOf(row.getString("category")),
                            row.getString("explanation"), row.getString("use_conditions"),
                            row.getString("title"), row.getString("source_url"), row.getString("citation"),
                            row.getString("evidence_kind"), row.getBoolean("score_eligible"),
                            row.getString("evidence_level"),
                            com.cosmeticanalysis.backend.analysis.ScoringEngine.Concern.valueOf(row.getString("concern_level")),
                            row.getObject("updated_on", java.time.LocalDate.class), row.getString("release")));
        });
        return evidence;
    }
}
