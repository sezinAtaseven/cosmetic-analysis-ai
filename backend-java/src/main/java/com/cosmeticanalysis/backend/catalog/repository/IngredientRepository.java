package com.cosmeticanalysis.backend.catalog.repository;

import com.cosmeticanalysis.backend.catalog.entity.Ingredient;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;

public interface IngredientRepository extends JpaRepository<Ingredient, Long> {

    Optional<Ingredient> findByNormalizedName(String normalizedName);
}
