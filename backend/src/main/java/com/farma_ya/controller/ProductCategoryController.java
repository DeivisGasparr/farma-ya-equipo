package com.farma_ya.controller;

import com.farma_ya.model.ProductCategory;
import com.farma_ya.repository.ProductCategoryRepository;
import com.farma_ya.repository.ProductRepository;
import com.farma_ya.service.StoreCategoryNavigation;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.*;

import java.text.Normalizer;
import java.util.List;
import java.util.Map;
import java.util.stream.Stream;

@RestController
@RequestMapping("/api/products/categories")
public class ProductCategoryController {
    private final ProductCategoryRepository categories;
    private final ProductRepository products;
    private final StoreCategoryNavigation navigation;

    public ProductCategoryController(ProductCategoryRepository categories, ProductRepository products,
                                     StoreCategoryNavigation navigation) {
        this.categories = categories;
        this.products = products;
        this.navigation = navigation;
    }

    @GetMapping
    public List<String> listCategories() {
        return Stream.concat(categories.findAll().stream().map(ProductCategory::getName),
                products.findCategoryNames().stream()).distinct().sorted().toList();
    }

    @GetMapping("/navigation")
    public List<String> getNavigation() {
        List<String> available = listCategories();
        return navigation.getSelection().stream().filter(available::contains).toList();
    }

    @PutMapping("/navigation")
    @Transactional
    public ResponseEntity<?> updateNavigation(@RequestBody List<String> names) {
        navigation.lockSelection();
        if (!listCategories().containsAll(names)) {
            return error(HttpStatus.BAD_REQUEST, "Hay categorías que ya no están disponibles. Recarga la lista.");
        }
        List<String> selection = names.stream().distinct().toList();
        navigation.saveSelection(selection);
        return ResponseEntity.ok(selection);
    }

    @PostMapping
    public ResponseEntity<?> createCategory(@RequestBody CategoryName input) {
        String name = normalize(input.name());
        if (!validName(name)) {
            return error(HttpStatus.BAD_REQUEST, "Ingresa un nombre válido de hasta 100 caracteres.");
        }
        if (categories.existsByNameIgnoreCase(name) || products.existsByCategoriaIgnoreCase(name)) {
            return duplicateCategory();
        }
        categories.saveAndFlush(new ProductCategory(name));
        return ResponseEntity.status(HttpStatus.CREATED).body(new CategoryName(name));
    }

    @PutMapping
    @Transactional
    public ResponseEntity<?> renameCategory(@RequestParam String current, @RequestBody CategoryName input) {
        String name = normalize(input.name());
        if (!validName(name)) {
            return error(HttpStatus.BAD_REQUEST, "Ingresa un nombre válido de hasta 100 caracteres.");
        }
        List<String> selection = navigation.lockSelection();
        if (!listCategories().contains(current)) {
            return error(HttpStatus.NOT_FOUND, "La categoría ya no está disponible.");
        }
        if (current.equals(name)) return ResponseEntity.ok(new CategoryName(name));
        if (!current.equalsIgnoreCase(name)
                && (categories.existsByNameIgnoreCase(name) || products.existsByCategoriaIgnoreCase(name))) {
            return duplicateCategory();
        }

        ProductCategory category = categories.findByNameIgnoreCase(current).orElseGet(() -> new ProductCategory(name));
        category.setName(name);
        categories.saveAndFlush(category);
        products.reassignCategory(current, name);
        if (selection.contains(current)) {
            navigation.saveSelection(selection.stream().map(entry -> entry.equals(current) ? name : entry).distinct().toList());
        }
        return ResponseEntity.ok(new CategoryName(name));
    }

    @DeleteMapping
    @Transactional
    public ResponseEntity<?> deleteCategory(@RequestParam String name, @RequestParam(required = false) String replacement) {
        List<String> selection = navigation.lockSelection();
        List<String> available = listCategories();
        if (!available.contains(name)) {
            return error(HttpStatus.NOT_FOUND, "La categoría ya no está disponible.");
        }
        if (replacement != null) {
            if (name.equalsIgnoreCase(replacement) || !available.contains(replacement)) {
                return error(HttpStatus.BAD_REQUEST, "Selecciona otra categoría para mover los productos.");
            }
            products.reassignCategory(name, replacement);
        } else if (products.existsByCategoriaIgnoreCase(name)) {
            return error(HttpStatus.CONFLICT, "La categoría tiene productos. Elige otra categoría para moverlos.");
        }

        categories.findByNameIgnoreCase(name).ifPresent(categories::delete);
        if (selection.contains(name)) {
            navigation.saveSelection(selection.stream().filter(entry -> !entry.equals(name)).toList());
        }
        return ResponseEntity.noContent().build();
    }

    private String normalize(String name) {
        return name == null ? "" : Normalizer.normalize(name, Normalizer.Form.NFC).replaceAll("(?U)\\s+", " ").strip();
    }

    private boolean validName(String name) {
        return !name.isEmpty() && name.length() <= 100 && name.chars().noneMatch(Character::isISOControl);
    }

    @ExceptionHandler(DataIntegrityViolationException.class)
    public ResponseEntity<Map<String, String>> duplicateCategory() {
        return error(HttpStatus.CONFLICT, "Ya existe una categoría con ese nombre.");
    }

    private ResponseEntity<Map<String, String>> error(HttpStatus status, String message) {
        return ResponseEntity.status(status).body(Map.of("message", message));
    }

    public record CategoryName(String name) {
    }
}
