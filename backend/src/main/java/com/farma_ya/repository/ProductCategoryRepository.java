package com.farma_ya.repository;

import com.farma_ya.model.ProductCategory;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.Optional;

public interface ProductCategoryRepository extends JpaRepository<ProductCategory, Integer> {
    boolean existsByNameIgnoreCase(String name);
    Optional<ProductCategory> findByNameIgnoreCase(String name);
}
