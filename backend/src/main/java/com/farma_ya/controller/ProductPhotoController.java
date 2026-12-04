package com.farma_ya.controller;

import com.farma_ya.dto.ProductUpdateDTO;
import com.farma_ya.model.Product;
import com.farma_ya.service.IProductService;
import com.farma_ya.service.ProductPhotoStorage;
import jakarta.validation.Valid;
import org.springframework.core.io.Resource;
import org.springframework.http.CacheControl;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.util.concurrent.TimeUnit;

@RestController
@RequestMapping("/api/products")
public class ProductPhotoController {
    private final IProductService products;
    private final ProductPhotoStorage photos;

    public ProductPhotoController(IProductService products, ProductPhotoStorage photos) {
        this.products = products;
        this.photos = photos;
    }

    @PostMapping(consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ResponseEntity<Product> create(@Valid @RequestPart("product") Product product,
                                          @RequestPart("photo") MultipartFile photo) {
        return ResponseEntity.status(201).body(photos.saveWithPhoto(photo, product, products::createProduct));
    }

    @PutMapping(path = "/{id}", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public Product update(@PathVariable Integer id, @Valid @RequestPart("product") ProductUpdateDTO product,
                          @RequestPart("photo") MultipartFile photo) {
        return photos.saveWithPhoto(photo, product, details -> products.updateProduct(id, details));
    }

    @GetMapping("/photos/{name}")
    public ResponseEntity<Resource> getPhoto(@PathVariable String name) {
        Resource photo = photos.read(name);
        return ResponseEntity.ok()
                .contentType(name.endsWith(".png") ? MediaType.IMAGE_PNG : MediaType.IMAGE_JPEG)
                .cacheControl(CacheControl.maxAge(7, TimeUnit.DAYS).cachePublic())
                .body(photo);
    }
}
