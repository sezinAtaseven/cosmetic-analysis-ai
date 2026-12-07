package com.cosmeticanalysis.backend.analysis;

import com.cosmeticanalysis.backend.analysis.ScoringEngine.TagCategory;
import java.math.BigDecimal;
import java.util.List;
import java.util.Map;
import org.junit.jupiter.api.Test;
import static org.assertj.core.api.Assertions.assertThat;

class ScoringEngineTest {
    private final ScoringEngine engine = new ScoringEngine();

    @Test
    void capsScoresAndCountsEachTagOnlyOnce() {
        var humectant = tag("HUMECTANT", TagCategory.BENEFIT);
        assertThat(engine.assess(List.of(humectant, humectant)).score()).isEqualTo(2);
        var positive = engine.assess(List.of(humectant, tag("MOISTURIZING", TagCategory.BENEFIT),
                tag("BARRIER_SUPPORT", TagCategory.BENEFIT)));
        assertThat(positive.score()).isEqualTo(5);
        var concern = engine.assess(List.of(tag("CARCINOGENICITY", TagCategory.CONCERN)));
        assertThat(concern.score()).isZero();
        assertThat(concern.category()).isEqualTo(ScoringEngine.Category.CONCERN);
        var product = engine.summarize(Map.of("a", positive, "b", concern));
        assertThat(product.score()).isEqualByComparingTo(new BigDecimal("2.50"));
        assertThat(product.concerningIngredients()).isEqualTo(1);
    }

    @Test
    void distinguishesNeutralFromMissingEvidence() {
        assertThat(engine.assess(List.of())).isNull();
        assertThat(engine.summarize(Map.of()).score()).isNull();
        var solvent = engine.assess(List.of(tag("SOLVENT", TagCategory.FUNCTION)));
        assertThat(solvent.score()).isZero();
        assertThat(solvent.category()).isEqualTo(ScoringEngine.Category.NEUTRAL);
    }

    private static ScoringEngine.Evidence tag(String code, TagCategory category) {
        return new ScoringEngine.Evidence(code, category, "Fixture", "", "Fixture", "", "Fixture");
    }
}
