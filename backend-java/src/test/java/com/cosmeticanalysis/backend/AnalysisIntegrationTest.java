package com.cosmeticanalysis.backend;

import com.cosmeticanalysis.backend.catalog.LegacyCatalogImporter;
import com.cosmeticanalysis.backend.catalog.EuGlossaryImporter;
import java.io.IOException;
import java.nio.file.Path;
import java.util.Collections;
import java.util.Map;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.context.WebApplicationContext;
import tools.jackson.databind.json.JsonMapper;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.options;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.content;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.header;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest(properties = "ANALYSIS_WEB_ORIGIN=http://localhost:7357")
@Transactional
class AnalysisIntegrationTest {

    private static final Path LEGACY_DATA = Path.of("..", "backend", "data");

    @Autowired private LegacyCatalogImporter importer;
    @Autowired private EuGlossaryImporter glossary;
    @Autowired private JdbcTemplate jdbc;
    @Autowired private JsonMapper mapper;
    @Autowired private WebApplicationContext context;
    private MockMvc mvc;

    @BeforeEach
    void setUp() {
        mvc = MockMvcBuilders.webAppContextSetup(context).build();
    }

    @Test
    void exposesReviewedLevelsAndKeepsUnconfirmedNamesGrey() throws Exception {
        importer.importDirectory(LEGACY_DATA);
        glossary.importGlossary();
        var result = mvc.perform(post("/api/v1/analysis").contentType(MediaType.APPLICATION_JSON)
                .content("""
                        {"text":"Brand\\nIngredients: Aqua, Glycerin, Genistein, Glycer1n, Unknown XYZ. Directions: rinse"}
                        """)).andExpect(status().isOk()).andReturn();
        var items = mapper.readTree(result.getResponse().getContentAsByteArray()).required("items");
        assertThat(items.size()).isEqualTo(5);
        assertThat(items.get(0).required("concern").asString()).isEqualTo("UNKNOWN");
        assertThat(items.get(1).required("concern").asString()).isEqualTo("LOW");
        assertThat(items.get(2).required("concern").asString()).isEqualTo("CAUTION");
        assertThat(items.get(3).required("concern").asString()).isEqualTo("UNKNOWN");
        assertThat(items.get(4).required("concern").asString()).isEqualTo("UNKNOWN");
        assertThat(jdbc.queryForObject("""
                SELECT count(*) FROM ingredient_tag_evidence WHERE tag_code='PROHIBITED'
                AND concern_level='HIGH' AND updated_on IS NOT NULL AND evidence_level='REGULATION'
                """, Integer.class)).isEqualTo(1);
    }

    @Test
    void permitsAnalysisPreflightOnlyFromTheConfiguredWebOrigin() throws Exception {
        mvc.perform(options("/api/v1/analysis")
                .header("Origin", "http://localhost:7357")
                .header("Access-Control-Request-Method", "POST")
                .header("Access-Control-Request-Headers", "content-type"))
                .andExpect(status().isOk())
                .andExpect(header().string("Access-Control-Allow-Origin", "http://localhost:7357"))
                .andExpect(header().doesNotExist("Access-Control-Allow-Credentials"));

        mvc.perform(options("/api/v1/analysis")
                .header("Origin", "https://other.example")
                .header("Access-Control-Request-Method", "POST"))
                .andExpect(status().isForbidden());
    }

    @Test
    void importsEvidenceWithSourceBoundariesAndCanonicalIdentities() {
        assertThat(jdbc.queryForObject("""
                select count(distinct normalized_name) from ingredient_tag_evidence
                where source_code='EU-2006-257' and evidence_kind='FUNCTION'
                """, Integer.class)).isGreaterThan(7_000);
        assertThat(jdbc.queryForObject("""
                select count(*) from ingredient_tag_evidence
                where source_code='EU-2006-257' and tag_code='HARSH_SURFACTANT'
                """, Integer.class)).isZero();
        assertThat(jdbc.queryForObject("""
                select count(*) from ingredient_tag_evidence
                where source_code='EU-2023-1545' and normalized_name='citral' and tag_code='POTENTIAL_ALLERGEN'
                """, Integer.class)).isEqualTo(1);
        assertThat(jdbc.queryForObject("""
                select count(*) from ingredient_tag_evidence
                where source_code='EU-CLP-20250901' and tag_code='CARCINOGENICITY'
                """, Integer.class)).isPositive();
        assertThat(jdbc.queryForObject("""
                select count(*) from ingredient_tag_evidence
                where source_code='EU-CLP-20250901' and score_eligible
                """, Integer.class)).isZero();
    }

    @Test
    void readsMultilingualWaterAndKeepsEndocrineEvidenceVisible() throws Exception {
        importer.importDirectory(LEGACY_DATA);
        glossary.importGlossary();
        var result = mvc.perform(post("/api/v1/analysis").contentType(MediaType.APPLICATION_JSON)
                .content("""
                        {"text":"Aqua / Water / Eau, Water, Panthenol, Genistein, Tocopherol"}
                        """)).andExpect(status().isOk()).andReturn();
        var response = mapper.readTree(result.getResponse().getContentAsByteArray());
        var product = response.required("productAssessment");
        assertThat(product.required("scoredIngredients").asInt()).isEqualTo(4);
        assertThat(product.required("score").asDouble()).isEqualTo(0.75);
        assertThat(product.required("concerningIngredients").asInt()).isEqualTo(1);
        var entries = response.required("items");
        assertThat(entries.get(0).required("method").asString()).isEqualTo("ALIAS");
        assertThat(entries.get(3).required("assessment").required("category").asString()).isEqualTo("CONCERN");
    }

    @Test
    void evaluatesOnlyReviewedMatchesAndCountsAnAliasOnce() throws Exception {
        importer.importDirectory(LEGACY_DATA);
        var result = mvc.perform(post("/api/v1/analysis").contentType(MediaType.APPLICATION_JSON)
                .content("""
                        {"text":"Aqua, Glycerin, Glycerol, Glycerln, Unknown XYZ"}
                        """)).andExpect(status().isOk()).andReturn();
        var response = mapper.readTree(result.getResponse().getContentAsByteArray());
        assertThat(response.required("productAssessment").required("scoredIngredients").asInt()).isEqualTo(2);
        assertThat(response.required("productAssessment").required("score").asDouble()).isEqualTo(1.0);
        assertThat(response.required("items").get(0).required("assessment").required("score").asInt()).isZero();
        assertThat(response.required("items").get(1).required("assessment").required("score").asInt()).isEqualTo(2);
        assertThat(response.required("items").get(3).get("assessment").isNull()).isTrue();
        assertThat(response.required("items").get(4).get("assessment").isNull()).isTrue();
    }

    @Test
    void importsTheOfficialGlossaryWithoutChangingLegacyRowsOrAddingClaims() throws IOException {
        importer.importDirectory(LEGACY_DATA);
        String aquaSource = jdbc.queryForObject(
                "select source_ref from ingredients where normalized_name='aqua'", String.class);
        var first = glossary.importGlossary();
        assertThat(first.sourceEntries()).isEqualTo(30_418);
        assertThat(first.addedIngredients()).isGreaterThan(30_000);
        assertThat(glossary.importGlossary().addedIngredients()).isZero();
        assertThat(jdbc.queryForObject("select source_ref from ingredients where normalized_name='aqua'",
                String.class)).isEqualTo(aquaSource);
        assertThat(jdbc.queryForObject("""
                select count(*) from ingredient_tag_evidence where source_code='EU-2025-1175'
                """, Integer.class)).isZero();
    }

    @Test
    void importsLegacyCatalogTwiceWithoutDuplicatingRows() throws Exception {
        var first = importer.importDirectory(LEGACY_DATA);
        assertThat(first.insertedIngredients()).isEqualTo(106);
        assertThat(first.insertedProducts()).isEqualTo(19);
        assertThat(first.deferredProducts()).isEqualTo(11);
        assertThat(first.unresolvedNames()).hasSize(22);
        assertThat(first.insertedLinks()).isEqualTo(154);
        assertThat(jdbc.queryForObject("select count(*) from products where source_status <> 'UNVERIFIED'",
                Long.class)).isZero();
        assertThat(jdbc.queryForObject("select count(*) from ingredients where source_status <> 'UNVERIFIED'",
                Long.class)).isZero();

        var again = importer.importDirectory(LEGACY_DATA);
        assertThat(again.insertedIngredients()).isZero();
        assertThat(again.insertedProducts()).isZero();
        assertThat(again.insertedLinks()).isZero();
        assertThat(again.existingIngredients()).isEqualTo(106);
        assertThat(again.existingProducts()).isEqualTo(19);
        assertThat(again.unresolvedNames()).isEqualTo(first.unresolvedNames());
        assertThat(jdbc.queryForObject("select count(*) from product_ingredients", Long.class))
                .isEqualTo((long) first.insertedLinks());
    }

    @Test
    void returnsTraceableResultsAndNeverInfersASensitivityFromASubstringOrCandidate() throws Exception {
        importer.importDirectory(LEGACY_DATA);
        jdbc.update("""
                insert into ingredient_aliases (ingredient_id, alias, normalized_alias)
                select id, 'Test water alias', 'test water alias' from ingredients
                where normalized_name = 'aqua'
                """);
        var result = mvc.perform(post("/api/v1/analysis").contentType(MediaType.APPLICATION_JSON).content("""
                {
                  "text":"Ingredients: Aqua\\n AQuA; Test water alias, Glycerln, Methylparaben, Unknown XYZ, 123",
                  "sensitivities":["Aqua","glycerin","paraben"]
                }
                """)).andExpect(status().isOk()).andExpect(header().string("Cache-Control", "no-store"))
                .andReturn();
        var response = mapper.readTree(result.getResponse().getContentAsByteArray());

        var items = response.required("items");
        assertThat(items.get(0).get("method").asString()).isEqualTo("EXACT");
        assertThat(items.get(0).get("fragments").size()).isEqualTo(2);
        assertThat(items.get(0).get("ingredient").get("sourceStatus").asString()).isEqualTo("UNVERIFIED");
        assertThat(items.get(0).get("ingredient").get("sourceRef").asString()).contains("ingredients.json@sha256:");
        assertThat(items.get(1).get("method").asString()).isEqualTo("ALIAS");
        assertThat(items.get(1).get("sensitivityMatch").asBoolean()).isTrue();
        assertThat(items.get(2).get("uncertainty").asString()).isEqualTo("CONFIRMATION_REQUIRED");
        assertThat(items.get(2).get("ingredient").isNull()).isTrue();
        assertThat(items.get(2).get("sensitivityMatch").asBoolean()).isFalse();
        assertThat(items.get(3).get("sensitivityMatch").asBoolean()).isFalse();
        assertThat(items.get(4).get("uncertainty").asString()).isEqualTo("UNMATCHED");
        assertThat(items.get(5).get("uncertainty").asString()).isEqualTo("INVALID");
        assertThat(response.get("coverage").get("duplicateFragments").asInt()).isEqualTo(1);
        assertThat(response.get("coverage").get("needsConfirmation").asInt()).isEqualTo(1);
        assertThat(response.get("claims").get("vegan").asString()).isEqualTo("INSUFFICIENT_EVIDENCE");
        assertThat(response.has("score")).isFalse();
        assertThat(jdbc.queryForObject("select count(*) from scan_history", Long.class)).isZero();
        assertThat(jdbc.queryForObject("select count(*) from users", Long.class)).isZero();
    }

    @Test
    void rejectsBlankInvalidOversizeAndOverCountRequestsWithProblemDetails() throws Exception {
        for (String input : new String[]{"   ", "123; ???", "a".repeat(10001),
                String.join(",", Collections.nCopies(101, "Aqua"))}) {
            mvc.perform(post("/api/v1/analysis").contentType(MediaType.APPLICATION_JSON)
                    .content(mapper.writeValueAsBytes(Map.of("text", input))))
                    .andExpect(status().isBadRequest())
                    .andExpect(content().contentTypeCompatibleWith(MediaType.APPLICATION_PROBLEM_JSON));
        }

        mvc.perform(post("/api/v1/analysis").contentType(MediaType.APPLICATION_JSON)
                .content(mapper.writeValueAsBytes(Map.of("text", "Aqua",
                        "sensitivities", Collections.nCopies(21, "Aqua")))))
                .andExpect(status().isBadRequest())
                .andExpect(content().contentTypeCompatibleWith(MediaType.APPLICATION_PROBLEM_JSON));
    }
}
