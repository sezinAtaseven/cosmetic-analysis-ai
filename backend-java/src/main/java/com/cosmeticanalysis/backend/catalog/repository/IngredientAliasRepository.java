package com.cosmeticanalysis.backend.catalog.repository;

import com.cosmeticanalysis.backend.catalog.entity.IngredientAlias;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;

public interface IngredientAliasRepository extends JpaRepository<IngredientAlias, Long> {

    Optional<IngredientAlias> findByNormalizedAlias(String normalizedAlias);
}
