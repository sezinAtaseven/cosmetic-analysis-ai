package com.cosmeticanalysis.backend.analysis;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.stream.Collectors;
import org.springframework.stereotype.Component;

@Component
public class ScoringEngine {
    public static final String VERSION = "1";
    private static final Map<String, Integer> WEIGHTS = Map.ofEntries(
            Map.entry("MOISTURIZING", 2), Map.entry("HUMECTANT", 2),
            Map.entry("BARRIER_SUPPORT", 2), Map.entry("EMOLLIENT", 1),
            Map.entry("ANTIOXIDANT", 1), Map.entry("SOOTHING", 1),
            Map.entry("ENDOCRINE_CONCERN", -3), Map.entry("CARCINOGENICITY", -3),
            Map.entry("POTENTIAL_ALLERGEN", -1), Map.entry("IRRITATION", -1),
            Map.entry("HARSH_SURFACTANT", -1), Map.entry("TOXICOLOGY_CONCERN", -2),
            Map.entry("REGULATORY_RESTRICTION", -2));

    public Assessment assess(List<Evidence> evidence) {
        if (evidence.isEmpty()) {
            return null;
        }
        Set<String> codes = evidence.stream().filter(Evidence::scoreEligible)
                .map(Evidence::code).collect(Collectors.toSet());
        int points = codes.stream().mapToInt(code -> WEIGHTS.getOrDefault(code, 0)).sum();
        var category = evidence.stream().anyMatch(tag -> tag.category() == TagCategory.CONCERN)
                ? Category.CONCERN
                : evidence.stream().anyMatch(tag -> tag.category() == TagCategory.BENEFIT)
                    ? Category.BENEFIT : Category.NEUTRAL;
        return new Assessment(codes.isEmpty() ? null : Math.max(0, Math.min(5, points)),
                category, List.copyOf(evidence));
    }

    public ProductAssessment summarize(Map<String, Assessment> uniqueIngredients) {
        return summarize(uniqueIngredients, uniqueIngredients.size());
    }

    public ProductAssessment summarize(Map<String, Assessment> uniqueIngredients, int totalIngredients) {
        var scores = uniqueIngredients.values().stream().map(Assessment::score)
                .filter(java.util.Objects::nonNull).mapToInt(Integer::intValue).summaryStatistics();
        int count = Math.toIntExact(scores.getCount());
        var score = count == 0 ? null
                : BigDecimal.valueOf(scores.getSum()).divide(BigDecimal.valueOf(count), 2, RoundingMode.HALF_UP);
        int concerns = (int) uniqueIngredients.values().stream()
                .filter(assessment -> assessment.category() == Category.CONCERN).count();
        return new ProductAssessment(score, count, concerns, VERSION, totalIngredients,
                count < totalIngredients);
    }

    public enum TagCategory { BENEFIT, CONCERN, FUNCTION }
    public enum Category { BENEFIT, CONCERN, NEUTRAL }

    public enum Concern { HIGH, CAUTION, LOW, UNKNOWN }

    public record Evidence(String code, TagCategory category, String explanation, String useConditions,
                           String sourceTitle, String sourceUrl, String citation, String evidenceKind,
                           boolean scoreEligible, String evidenceLevel, Concern concernLevel,
                           java.time.LocalDate updatedOn, String sourceRelease) {
        public Evidence(String code, TagCategory category, String explanation, String useConditions,
                        String sourceTitle, String sourceUrl, String citation, String evidenceKind,
                        boolean scoreEligible) {
            this(code, category, explanation, useConditions, sourceTitle, sourceUrl, citation, evidenceKind,
                    scoreEligible, "DESCRIPTIVE", Concern.UNKNOWN, null, "");
        }

        public Evidence(String code, TagCategory category, String explanation, String useConditions,
                        String sourceTitle, String sourceUrl, String citation) {
            this(code, category, explanation, useConditions, sourceTitle, sourceUrl, citation, "SCIENTIFIC", true);
        }
    }
    public record Assessment(Integer score, Category category, List<Evidence> tags) {}
    public record ProductAssessment(BigDecimal score, int scoredIngredients, int concerningIngredients,
                                    String ruleVersion, int totalIngredients, boolean partial) {}
}
