package com.cosmeticanalysis.backend.analysis;

import com.cosmeticanalysis.backend.analysis.dto.AnalysisResponse.Candidate;
import com.cosmeticanalysis.backend.analysis.dto.AnalysisResponse.IngredientInfo;
import com.cosmeticanalysis.backend.analysis.dto.AnalysisResponse.Method;
import com.cosmeticanalysis.backend.analysis.dto.AnalysisResponse.Uncertainty;
import java.util.Comparator;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.regex.Pattern;

public class IngredientMatcher {

    private static final Pattern NON_DIGIT = Pattern.compile("[^0-9]");
    private final Map<String, IngredientInfo> canonical;
    private final Map<String, IngredientInfo> aliases;

    public IngredientMatcher(Map<String, IngredientInfo> canonical, Map<String, IngredientInfo> aliases) {
        this.canonical = Map.copyOf(canonical);
        this.aliases = Map.copyOf(aliases);
    }

    public Set<String> names() {
        var names = new HashSet<>(canonical.keySet());
        names.addAll(aliases.keySet());
        return names;
    }

    public Match match(String key) {
        var direct = canonical.get(key);
        if (direct != null) {
            return new Match(Method.EXACT, 1.0, direct, Uncertainty.NONE, List.of());
        }
        var alias = aliases.get(key);
        if (alias != null) {
            return new Match(Method.ALIAS, 1.0, alias, Uncertainty.NONE, List.of());
        }

        int maxEdits = key.length() >= 12 ? 2 : 1;
        // A digit between letters can be an OCR glyph. Never rewrite numeric locants or CI identifiers.
        String query = key.replaceAll("(?<=[a-z])0(?=[a-z])", "o")
                .replaceAll("(?<=[a-z])1(?=[a-z])", "i");
        String digits = digits(query);
        var candidates = key.length() < 5 ? List.<Candidate>of() : canonical.entrySet().stream()
                .filter(entry -> Math.abs(key.length() - entry.getKey().length()) <= maxEdits)
                .filter(entry -> digits.equals(digits(entry.getKey())))
                .map(entry -> candidate(key, entry.getKey(), entry.getValue(), maxEdits))
                .filter(candidate -> candidate != null)
                .sorted(Comparator.comparingDouble(Candidate::similarity).reversed()
                        .thenComparing(candidate -> candidate.ingredient().inciName()))
                .limit(3)
                .toList();
        return candidates.isEmpty()
                ? new Match(Method.NONE, null, null, Uncertainty.UNMATCHED, List.of())
                : new Match(Method.FUZZY, candidates.get(0).similarity(), null,
                        Uncertainty.CONFIRMATION_REQUIRED, candidates);
    }

    public IngredientInfo resolveName(String key) {
        return canonical.getOrDefault(key, aliases.get(key));
    }

    private static Candidate candidate(String input, String name, IngredientInfo ingredient, int maxEdits) {
        int distance = editDistance(input, name);
        double similarity = 1.0 - (double) distance / Math.max(input.length(), name.length());
        if (distance > maxEdits || similarity < 0.8) {
            return null;
        }
        return new Candidate(ingredient, similarity);
    }

    private static String digits(String value) {
        return NON_DIGIT.matcher(value).replaceAll("");
    }

    private static int editDistance(String left, String right) {
        int[] previous = new int[right.length() + 1];
        int[] older = new int[right.length() + 1];
        int[] current = new int[right.length() + 1];
        for (int col = 0; col <= right.length(); col++) {
            previous[col] = col;
        }
        for (int row = 1; row <= left.length(); row++) {
            current[0] = row;
            for (int col = 1; col <= right.length(); col++) {
                int cost = left.charAt(row - 1) == right.charAt(col - 1) ? 0 : 1;
                current[col] = Math.min(Math.min(previous[col] + 1, current[col - 1] + 1),
                        previous[col - 1] + cost);
                if (row > 1 && col > 1 && left.charAt(row - 1) == right.charAt(col - 2)
                        && left.charAt(row - 2) == right.charAt(col - 1)) {
                    current[col] = Math.min(current[col], older[col - 2] + 1);
                }
            }
            int[] swap = older;
            older = previous;
            previous = current;
            current = swap;
        }
        return previous[right.length()];
    }

    public record Match(Method method, Double similarity, IngredientInfo ingredient,
                        Uncertainty uncertainty, List<Candidate> candidates) {}
}
