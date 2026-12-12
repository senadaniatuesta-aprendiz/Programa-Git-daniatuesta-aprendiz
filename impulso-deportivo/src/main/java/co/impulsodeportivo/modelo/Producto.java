package co.impulsodeportivo.modelo;

import java.math.BigDecimal;

public record Producto(
        long idProducto,
        String codigo,
        String nombre,
        String descripcion,
        BigDecimal precio,
        long stockMinimo,
        boolean activo,
        long idCategoria) {
}
