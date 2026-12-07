Feature: Catalog-based ingredient scoring
  Scenario: Product average excludes a duplicate and an unscored name
    Given "aqua" has reviewed "SOLVENT" evidence as "FUNCTION"
    And "glycerin" has reviewed "HUMECTANT" evidence as "BENEFIT"
    And "methylisothiazolinone" has reviewed "POTENTIAL_ALLERGEN" evidence as "CONCERN"
    When the label contains "aqua, glycerin, glycerin, methylisothiazolinone, unknown"
    Then 3 ingredients count toward the score
    And the product score is "0.67"
    And 1 ingredient needs attention

  Scenario: A label without evidence has no score
    When the label contains "unknown"
    Then 0 ingredients count toward the score
    And the product score is absent
