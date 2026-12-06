package com.cosmeticanalysis.backend.catalog.repository;

import com.cosmeticanalysis.backend.catalog.entity.Product;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;

public interface ProductRepository extends JpaRepository<Product, Long> {

    Optional<Product> findByBrandAndNameAndCategory(String brand, String name, String category);
}
