package com.cosmeticanalysis.backend.catalog;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.HexFormat;
import java.util.List;
import java.util.Map;
import java.util.Set;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import tools.jackson.databind.DeserializationFeature;
import tools.jackson.databind.json.JsonMapper;
import tools.jackson.core.type.TypeReference;

@Service
public class LegacyCatalogImporter {

    private static final Set<String> FUNCTION_TAGS = Set.of(
            "UV filter", "absorbent", "antioxidant", "chelating", "colorant", "emollient",
            "emulsifier", "exfoliant", "film former", "fragrance", "humectant",
            "pH adjuster", "preservative", "solvent", "surfactant", "thickener");

    private final JdbcClient jdbc;
    private final JsonMapper mapper;

    public LegacyCatalogImporter(JdbcClient jdbc, JsonMapper mapper) {
        this.jdbc = jdbc;
        this.mapper = mapper;
    }

    @Transactional(rollbackFor = IOException.class)
    public ImportReport importDirectory(Path directory) throws IOException {
        var ingredientFile = read(directory, "ingredients.json", new TypeReference<List<LegacyIngredient>>() {});
        var productFile = read(directory, "products.json", new TypeReference<List<LegacyProduct>>() {});

        int insertedIngredients = 0;
        for (int index = 0; index < ingredientFile.rows().size(); index++) {
            LegacyIngredient row = ingredientFile.rows().get(index);
            String name = required(row.inci_name());
            var functions = row.categories().stream().filter(FUNCTION_TAGS::contains).distinct().sorted().toList();
            insertedIngredients += jdbc.sql("""
                    INSERT INTO ingredients (inci_name, normalized_name, source_ref, reported_functions)
                    VALUES (?, ?, ?, CAST(? AS jsonb)) ON CONFLICT (normalized_name) DO NOTHING
                    """).params(name, CatalogName.key(name), ingredientFile.reference(index),
                    mapper.writeValueAsString(functions)).update();
        }

        Map<String, Long> names = new HashMap<>();
        jdbc.sql("SELECT normalized_name, id FROM ingredients").query(
                (rs, i) -> Map.entry(rs.getString(1), rs.getLong(2))).list()
                .forEach(entry -> names.put(entry.getKey(), entry.getValue()));
        jdbc.sql("SELECT normalized_alias, ingredient_id FROM ingredient_aliases").query(
                (rs, i) -> Map.entry(rs.getString(1), rs.getLong(2))).list()
                .forEach(entry -> names.putIfAbsent(entry.getKey(), entry.getValue()));

        int insertedProducts = 0;
        int existingProducts = 0;
        int insertedLinks = 0;
        int deferredProducts = 0;
        var unresolved = new ArrayList<UnresolvedName>();
        for (int index = 0; index < productFile.rows().size(); index++) {
            LegacyProduct row = productFile.rows().get(index);
            String brand = required(row.brand());
            String name = required(row.name());
            String category = required(row.category());
            if (row.ingredients() == null || row.ingredients().isEmpty()) {
                throw new IllegalArgumentException("A catalog product requires a nonempty ingredient list.");
            }
            var ids = new ArrayList<Long>();
            for (String label : row.ingredients()) {
                Long id = names.get(CatalogName.key(required(label)));
                if (id == null) {
                    unresolved.add(new UnresolvedName(brand, name, ids.size() + 1, label));
                }
                ids.add(id);
            }
            if (ids.contains(null)) {
                deferredProducts++;
                continue;
            }

            var productId = jdbc.sql("""
                    INSERT INTO products (brand, name, category, source_ref)
                    VALUES (?, ?, ?, ?) ON CONFLICT (brand, name, category) DO NOTHING RETURNING id
                    """).params(brand, name, category, productFile.reference(index)).query(Long.class).optional();
            if (productId.isEmpty()) {
                existingProducts++;
                continue;
            }
            insertedProducts++;
            for (int position = 0; position < ids.size(); position++) {
                insertedLinks += jdbc.sql("""
                        INSERT INTO product_ingredients (product_id, ingredient_id, label_position)
                        VALUES (?, ?, ?)
                        """).params(productId.get(), ids.get(position), position + 1).update();
            }
        }

        return new ImportReport(insertedIngredients, ingredientFile.rows().size() - insertedIngredients,
                insertedProducts, existingProducts, deferredProducts, insertedLinks, List.copyOf(unresolved));
    }

    private <T> CatalogFile<T> read(Path directory, String name, TypeReference<List<T>> type) throws IOException {
        byte[] bytes = Files.readAllBytes(directory.resolve(name));
        var rows = mapper.readerFor(type).without(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES)
                .<List<T>>readValue(bytes);
        String digest;
        try {
            digest = HexFormat.of().formatHex(MessageDigest.getInstance("SHA-256").digest(bytes));
        } catch (NoSuchAlgorithmException failure) {
            throw new IllegalStateException("SHA-256 is unavailable.", failure);
        }
        return new CatalogFile<>(rows, name + "@sha256:" + digest);
    }

    private static String required(String value) {
        if (value == null || CatalogName.key(value).isBlank()) {
            throw new IllegalArgumentException("A required catalog name is blank.");
        }
        return value.strip();
    }

    private record CatalogFile<T>(List<T> rows, String source) {
        String reference(int index) {
            return source + "#row=" + (index + 1);
        }
    }

    private record LegacyIngredient(String inci_name, List<String> categories) {}
    private record LegacyProduct(String brand, String name, String category, List<String> ingredients) {}

    public record UnresolvedName(String brand, String product, int position, String ingredient) {}
    public record ImportReport(int insertedIngredients, int existingIngredients, int insertedProducts,
                               int existingProducts, int deferredProducts, int insertedLinks,
                               List<UnresolvedName> unresolvedNames) {}
}
