package com.cosmeticanalysis.backend.analysis.dto;

import com.cosmeticanalysis.backend.analysis.ScoringEngine.Assessment;
import com.cosmeticanalysis.backend.analysis.ScoringEngine.ProductAssessment;
import com.cosmeticanalysis.backend.analysis.ScoringEngine.Concern;
import java.util.List;

public record AnalysisResponse(List<Item> items, Coverage coverage, Claims claims, List<String> limits,
                               ProductAssessment productAssessment) {

    public enum Method { EXACT, ALIAS, FUZZY, NONE }
    public enum Uncertainty { NONE, CONFIRMATION_REQUIRED, UNMATCHED, INVALID }
    public enum ClaimStatus { INSUFFICIENT_EVIDENCE }

    public record Item(List<String> fragments, Method method, Double similarity, IngredientInfo ingredient,
                       Uncertainty uncertainty, List<Candidate> candidates, boolean sensitivityMatch,
                       Assessment assessment) {
        @com.fasterxml.jackson.annotation.JsonProperty("concern")
        public Concern concern() {
            if (ingredient == null || assessment == null) {
                return Concern.UNKNOWN;
            }
            return assessment.tags().stream().map(tag -> tag.concernLevel())
                    .min(java.util.Comparator.naturalOrder())
                    .orElse(Concern.UNKNOWN);
        }
    }

    public record IngredientInfo(String inciName, String sourceRef, String sourceStatus,
                                 List<String> reportedFunctions) {}

    public record Candidate(IngredientInfo ingredient, double similarity) {}

    public record Coverage(int catalogSize, int uniqueValid, int matched, int needsConfirmation,
                           int unmatched, int invalidFragments, int duplicateFragments) {}

    public record Claims(ClaimStatus vegan, ClaimStatus organic, ClaimStatus natural) {}
}
