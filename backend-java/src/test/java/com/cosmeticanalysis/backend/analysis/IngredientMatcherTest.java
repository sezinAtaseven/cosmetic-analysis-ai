package com.cosmeticanalysis.backend.analysis;

import com.cosmeticanalysis.backend.analysis.dto.AnalysisResponse.Candidate;
import com.cosmeticanalysis.backend.analysis.dto.AnalysisResponse.IngredientInfo;
import com.cosmeticanalysis.backend.analysis.dto.AnalysisResponse.Method;
import com.cosmeticanalysis.backend.analysis.dto.AnalysisResponse.Uncertainty;
import java.util.List;
import java.util.Map;
import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;

class IngredientMatcherTest {

    private final IngredientInfo aqua = info("Aqua");
    private final IngredientInfo glycerin = info("Glycerin");
    private final IngredientInfo limonene = info("Limonene");
    private final IngredientMatcher matcher = new IngredientMatcher(Map.of(
            "aqua", aqua, "glycerin", glycerin, "limonene", limonene,
            "ci 77491", info("CI 77491"), "methylparaben", info("Methylparaben")),
            Map.of("water", aqua, "aqua", glycerin));

    @Test
    void keepsExactAliasAndFuzzyOutcomesDistinctOnTheRegressionSet() {
        var rows = List.of(
                new Expected("aqua", Method.EXACT, aqua),
                new Expected("water", Method.ALIAS, aqua),
                new Expected("glyceirn", Method.FUZZY, glycerin),
                new Expected("glycer1n", Method.FUZZY, glycerin),
                new Expected("glycerln", Method.FUZZY, glycerin),
                new Expected("limonene", Method.EXACT, limonene),
                new Expected("ci 77492", Method.NONE, null),
                new Expected("paraben", Method.NONE, null),
                new Expected("unknown botanical", Method.NONE, null),
                new Expected("glyxrynn", Method.NONE, null));
        for (Expected row : rows) {
            var actual = matcher.match(row.key());
            assertThat(actual.method()).as(row.key()).isEqualTo(row.method());
            if (row.method() == Method.FUZZY) {
                assertThat(actual.ingredient()).isNull();
                assertThat(actual.uncertainty()).isEqualTo(Uncertainty.CONFIRMATION_REQUIRED);
                assertThat(actual.candidates()).extracting(Candidate::ingredient).containsExactly(row.target());
            } else {
                assertThat(actual.ingredient()).isEqualTo(row.target());
            }
        }
    }

    @Test
    void ranksEquallyCloseCandidatesByName() {
        var first = info("ABCDE");
        var second = info("ABCDG");
        var tied = new IngredientMatcher(Map.of("abcdg", second, "abcde", first), Map.of());
        assertThat(tied.match("abcdf").candidates()).extracting(Candidate::ingredient).containsExactly(first, second);
    }

    private static IngredientInfo info(String name) {
        return new IngredientInfo(name, "test", "UNVERIFIED", List.of());
    }

    private record Expected(String key, Method method, IngredientInfo target) {}
}
