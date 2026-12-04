package com.farma_ya.dto;

import com.farma_ya.model.Product;
import java.time.LocalDate;

public class ProductUpdateDTO extends Product {
    private boolean fechaCaducidadProvided;

    public ProductUpdateDTO() {
        // When the client omits the status, keep the product's current value.
        setActivo(null);
    }

    @Override
    public void setFechaCaducidad(LocalDate fechaCaducidad) {
        super.setFechaCaducidad(fechaCaducidad);
        fechaCaducidadProvided = true;
    }

    public boolean hasFechaCaducidad() {
        return fechaCaducidadProvided;
    }
}
