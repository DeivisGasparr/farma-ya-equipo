package com.farma_ya.service;

import com.farma_ya.exception.ResourceNotFoundException;
import com.farma_ya.model.Product;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.core.io.PathResource;
import org.springframework.core.io.Resource;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import javax.imageio.ImageIO;
import javax.imageio.ImageReader;
import javax.imageio.stream.MemoryCacheImageInputStream;
import java.awt.image.BufferedImage;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Iterator;
import java.util.Locale;
import java.util.UUID;
import java.util.function.Function;

@Service
public class ProductPhotoStorage {
    private static final Logger LOGGER = LoggerFactory.getLogger(ProductPhotoStorage.class);
    private static final long MAX_BYTES = 5L * 1024 * 1024;
    private static final int MAX_DIMENSION = 4096;
    private final Path directory;

    public ProductPhotoStorage(@Value("${farmaya.product-photos.directory}") String directory) {
        this.directory = Path.of(directory).toAbsolutePath().normalize();
    }

    public <T extends Product> Product saveWithPhoto(MultipartFile photo, T product, Function<T, Product> save) {
        Path stored = store(photo);
        try {
            product.setImageUrl("/api/products/photos/" + stored.getFileName());
            return save.apply(product);
        } catch (RuntimeException ex) {
            removeFailedUpload(stored);
            throw ex;
        }
    }

    private Path store(MultipartFile photo) {
        if (photo.isEmpty() || photo.getSize() > MAX_BYTES) {
            throw new IllegalArgumentException("Selecciona una foto de hasta 5 MB.");
        }

        BufferedImage image;
        String format;
        try (var input = new MemoryCacheImageInputStream(photo.getInputStream())) {
            Iterator<ImageReader> readers = ImageIO.getImageReaders(input);
            if (!readers.hasNext()) throw invalidPhoto();
            ImageReader reader = readers.next();
            try {
                format = reader.getFormatName().toLowerCase(Locale.ROOT);
                if (!format.equals("png") && !format.equals("jpeg")) throw invalidPhoto();
                reader.setInput(input, true, true);
                if (reader.getWidth(0) > MAX_DIMENSION || reader.getHeight(0) > MAX_DIMENSION) {
                    throw new IllegalArgumentException("La foto no puede superar 4096 × 4096 píxeles.");
                }
                image = reader.read(0);
            } finally {
                reader.dispose();
            }
        } catch (IOException ex) {
            throw invalidPhoto();
        }

        Path file = directory.resolve(UUID.randomUUID() + (format.equals("png") ? ".png" : ".jpg"));
        try {
            Files.createDirectories(directory);
            if (!ImageIO.write(image, format, file.toFile())) throw new IOException("No image writer");
            return file;
        } catch (IOException ex) {
            removeFailedUpload(file);
            throw new IllegalStateException("No se pudo guardar la foto del producto.", ex);
        }
    }

    public Resource read(String name) {
        if (!name.matches("[a-f0-9-]{36}\\.(?:png|jpg)")) {
            throw new ResourceNotFoundException("Foto no encontrada.");
        }
        Path file = directory.resolve(name);
        if (!Files.isRegularFile(file)) throw new ResourceNotFoundException("Foto no encontrada.");
        return new PathResource(file);
    }

    private IllegalArgumentException invalidPhoto() {
        return new IllegalArgumentException("Selecciona una foto JPG o PNG válida.");
    }

    private void removeFailedUpload(Path file) {
        try {
            Files.deleteIfExists(file);
        } catch (IOException ex) {
            LOGGER.warn("No se pudo eliminar la carga fallida {}", file.getFileName(), ex);
        }
    }
}
