package com.cosmeticanalysis.backend.catalog.repository;

import com.cosmeticanalysis.backend.catalog.entity.ProductIngredient;
import java.util.List;
import org.springframework.data.jpa.repository.JpaRepository;

public interface ProductIngredientRepository extends JpaRepository<ProductIngredient, Long> {

    List<ProductIngredient> findByProductIdOrderByLabelPosition(Long productId);
}
