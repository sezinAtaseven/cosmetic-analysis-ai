package com.cosmeticanalysis.backend.bdd;

import io.cucumber.core.cli.Main;
import org.junit.jupiter.api.Test;
import static org.assertj.core.api.Assertions.assertThat;

class ScoringFeatureTest {
    @Test
    void runsIngredientScoringScenarios() {
        byte result = Main.run(new String[] {"--glue", "com.cosmeticanalysis.backend.bdd",
                "--plugin", "summary", "classpath:features/scoring.feature"},
                getClass().getClassLoader());
        assertThat(result).isZero();
    }
}
