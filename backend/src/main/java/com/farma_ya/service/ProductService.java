
package com.farma_ya.service;

import com.farma_ya.dto.ProductUpdateDTO;
import com.farma_ya.model.Product;
import com.farma_ya.repository.ProductRepository;
import com.farma_ya.exception.ResourceNotFoundException;

import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Objects;

@Service
public class ProductService implements IProductService {

    private final ProductRepository productRepository;
    private final ProductValidator productValidator;

    public ProductService(ProductRepository productRepository, ProductValidator productValidator) {
        this.productRepository = productRepository;
        this.productValidator = productValidator;
    }

    public List<Product> getAllProducts() {
        return productRepository.findAll();
    }

    public Product getProductById(Integer id) {
        return productRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Producto no encontrado con ID: " + id));
    }

    public Product createProduct(Product product) {
        productValidator.validateProduct(product);
        return productRepository.save(product);
    }

    public Product updateProduct(Integer id, Product productDetails) {
        Product existingProduct = getProductById(id);

        productValidator.validateForUpdate(existingProduct, productDetails);

        existingProduct.setName(productDetails.getName());
        existingProduct.setDescription(productDetails.getDescription());
        existingProduct.setPrice(productDetails.getPrice());
        existingProduct.setStock(productDetails.getStock());
        existingProduct.setImageUrl(productDetails.getImageUrl());
        existingProduct.setCategoria(productDetails.getCategoria());

        if (productDetails.getFechaIngreso() != null) {
            existingProduct.setFechaIngreso(productDetails.getFechaIngreso());
        }
        if (productDetails.getFechaCaducidad() != null
                || (productDetails instanceof ProductUpdateDTO update && update.hasFechaCaducidad())) {
            if (!Objects.equals(existingProduct.getFechaCaducidad(), productDetails.getFechaCaducidad())) {
                existingProduct.setFechaCaducidadDePrueba(false);
            }
            existingProduct.setFechaCaducidad(productDetails.getFechaCaducidad());
        }

        if (productDetails.getSku() != null) {
            existingProduct.setSku(blankToNull(productDetails.getSku()));
        }
        if (productDetails.getPresentacion() != null) {
            existingProduct.setPresentacion(blankToNull(productDetails.getPresentacion()));
        }
        if (productDetails.getPrincipioActivo() != null) {
            existingProduct.setPrincipioActivo(blankToNull(productDetails.getPrincipioActivo()));
        }
        if (productDetails.getActivo() != null) {
            existingProduct.setActivo(productDetails.getActivo());
        }

        return productRepository.save(existingProduct);
    }

    private static String blankToNull(String value) {
        return value.isBlank() ? null : value;
    }

    public void deleteProduct(Integer id) {
        Product product = getProductById(id);
        productRepository.delete(product);
    }

    public List<Product> searchProducts(String name) {
        if (name == null || name.trim().isEmpty()) {
            return getAllProducts();
        }
        return productRepository.findByNameContainingIgnoreCase(name);
    }

    public List<Product> getProductsByCategory(String category) {
        return productRepository.findByCategoriaContainingIgnoreCase(category);
    }

}
