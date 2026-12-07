package com.cosmeticanalysis.backend.bdd;

import com.cosmeticanalysis.backend.analysis.ScoringEngine;
import com.cosmeticanalysis.backend.analysis.ScoringEngine.Evidence;
import com.cosmeticanalysis.backend.analysis.ScoringEngine.ProductAssessment;
import com.cosmeticanalysis.backend.analysis.ScoringEngine.TagCategory;
import io.cucumber.java.en.Given;
import io.cucumber.java.en.Then;
import io.cucumber.java.en.When;
import java.math.BigDecimal;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import static org.assertj.core.api.Assertions.assertThat;

public class ScoringSteps {
    private final ScoringEngine engine = new ScoringEngine();
    private final Map<String, ScoringEngine.Assessment> reviewed = new HashMap<>();
    private ProductAssessment report;

    @Given("{string} has reviewed {string} evidence as {string}")
    public void reviewedIngredient(String name, String tag, String category) {
        reviewed.put(name, engine.assess(List.of(
                new Evidence(tag, TagCategory.valueOf(category), "Fixture", "", "Fixture", "", "Fixture"))));
    }

    @When("the label contains {string}")
    public void evaluateLabel(String label) {
        Map<String, ScoringEngine.Assessment> matched = new HashMap<>();
        for (String entry : label.split(", ")) {
            var assessment = reviewed.get(entry);
            if (assessment != null) {
                matched.put(entry, assessment);
            }
        }
        report = engine.summarize(matched);
    }

    @Then("{int} ingredient(s) count(s) toward the score")
    public void countScored(int count) {
        assertThat(report.scoredIngredients()).isEqualTo(count);
    }

    @Then("the product score is {string}")
    public void scoreIs(String score) {
        assertThat(report.score()).isEqualByComparingTo(new BigDecimal(score));
    }

    @Then("the product score is absent")
    public void noScore() {
        assertThat(report.score()).isNull();
    }

    @Then("{int} ingredient(s) need(s) attention")
    public void countConcerns(int count) {
        assertThat(report.concerningIngredients()).isEqualTo(count);
    }
}
