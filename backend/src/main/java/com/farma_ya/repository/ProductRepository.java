package com.farma_ya.repository;

import com.farma_ya.model.Product;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface ProductRepository extends JpaRepository<Product, Integer> {
    List<Product> findByNameContainingIgnoreCase(String name);

    List<Product> findByCategoriaContainingIgnoreCase(String categoria);

    List<Product> findByStockGreaterThanEqual(int stock);

    List<Product> findByStockLessThanEqual(int stock);
    boolean existsByCategoriaIgnoreCase(String categoria);

    @Query("select distinct p.categoria from Product p where p.categoria is not null and p.categoria <> ''")
    List<String> findCategoryNames();

    @Modifying
    @Query("update Product p set p.categoria = :replacement where lower(p.categoria) = lower(:current)")
    int reassignCategory(@Param("current") String current, @Param("replacement") String replacement);
}
