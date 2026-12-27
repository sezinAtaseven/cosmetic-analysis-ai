package com.cosmeticanalysis.backend.analysis;

import com.cosmeticanalysis.backend.analysis.IngredientTextParser.Fragment;
import java.util.Set;
import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;

class IngredientTextParserTest {

    private final IngredientTextParser parser = new IngredientTextParser();

    @Test
    void isolatesLabelSection() {
        assertThat(parser.parse("Marka\nİçindekiler\nAqua, Glycerin. Kullanım şekli: masaj", Set.of()))
                .extracting(Fragment::key).containsExactly("aqua", "glycerin");
        assertThat(parser.parse("New formula INGREDIENTS: Aqua\nAddress: London", Set.of()))
                .extracting(Fragment::key).containsExactly("aqua");
    }

    @Test
    void preservesOriginalSpansAndHandlesUnicodeAndLineEndings() {
        var fragments = parser.parse("İÇİNDEKİLER: ＡＱＵＡ，\r\n  GlyceRin.;\nCI 77491", Set.of());
        assertThat(fragments).extracting(Fragment::key).containsExactly("aqua", "glycerin", "ci 77491");
        assertThat(fragments).extracting(Fragment::original)
                .containsExactly("İÇİNDEKİLER: ＡＱＵＡ", "  GlyceRin.", "CI 77491");
        assertThat(fragments).allMatch(Fragment::valid);
    }

    @Test
    void protectsNumericLocantsNestedBracketsAndKnownCommaNames() {
        var fragments = parser.parse(
                "1 , 2-Hexanediol, Blend (Water, Extract [A, B]), Alpha, Beta; Aqua",
                Set.of("alpha,beta"));
        assertThat(fragments).extracting(Fragment::key)
                .containsExactly("1,2-hexanediol", "blend(water,extract[a,b])", "alpha,beta", "aqua");
    }

    @Test
    void keepsDuplicatesAndInvalidFragmentsWithoutSwallowingLaterNames() {
        var fragments = parser.parse("; Aqua, aqua, 123, Bad (name; Glycerin, ;", Set.of());
        assertThat(fragments).extracting(Fragment::key)
                .containsExactly("aqua", "aqua", "123", "bad(name", "glycerin");
        assertThat(fragments).extracting(Fragment::valid).containsExactly(true, true, false, false, true);
        assertThat(parser.parse("Ingredients: ,;\n ", Set.of())).isEmpty();
    }
}
