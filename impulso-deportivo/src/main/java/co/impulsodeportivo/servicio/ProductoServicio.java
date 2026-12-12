package co.impulsodeportivo.servicio;

import co.impulsodeportivo.dao.CategoriaDao;
import co.impulsodeportivo.dao.ProductoDao;
import co.impulsodeportivo.modelo.Categoria;
import co.impulsodeportivo.modelo.Producto;
import java.math.BigDecimal;
import java.sql.SQLException;
import java.util.List;
import java.util.Optional;
import java.util.regex.Pattern;

public final class ProductoServicio {
    private static final long MAX_ENTERO_MYSQL = 4_294_967_295L;
    private static final BigDecimal MAX_PRECIO = new BigDecimal("9999999999.99");
    private static final Pattern FORMATO_CODIGO = Pattern.compile("[A-Za-z0-9_-]{1,40}");
    private final ProductoDao productos = new ProductoDao();
    private final CategoriaDao categorias = new CategoriaDao();

    public long registrarProducto(Producto producto) throws SQLException {
        validarProducto(producto);
        return productos.insertarProducto(producto);
    }

    public Optional<Producto> buscarProducto(long idProducto) throws SQLException {
        validarIdentificador(idProducto);
        return productos.buscarProducto(idProducto);
    }

    public List<Producto> listarProductos() throws SQLException {
        return productos.listarProductos();
    }

    public List<Categoria> listarCategorias() throws SQLException {
        return categorias.listarCategorias();
    }

    public boolean actualizarProducto(Producto producto) throws SQLException {
        validarIdentificador(producto.idProducto());
        validarProducto(producto);
        return productos.actualizarProducto(producto);
    }

    public boolean eliminarProducto(long idProducto) throws SQLException {
        validarIdentificador(idProducto);
        return productos.eliminarProducto(idProducto);
    }

    private void validarProducto(Producto producto) {
        if (!FORMATO_CODIGO.matcher(producto.codigo()).matches()) {
            throw new IllegalArgumentException("El código debe tener entre 1 y 40 letras, números, guiones o guiones bajos.");
        }
        if (producto.nombre().isBlank() || longitud(producto.nombre()) > 100) {
            throw new IllegalArgumentException("El nombre es obligatorio y admite hasta 100 caracteres.");
        }
        if (producto.descripcion() != null && longitud(producto.descripcion()) > 255) {
            throw new IllegalArgumentException("La descripción admite hasta 255 caracteres.");
        }
        BigDecimal precio = producto.precio();
        if (precio.signum() <= 0 || precio.scale() > 2 || precio.compareTo(MAX_PRECIO) > 0) {
            throw new IllegalArgumentException("El precio debe ser positivo y tener hasta 10 dígitos enteros y 2 decimales.");
        }
        if (producto.stockMinimo() < 0 || producto.stockMinimo() > MAX_ENTERO_MYSQL) {
            throw new IllegalArgumentException("El stock mínimo debe estar entre 0 y 4294967295.");
        }
        validarIdentificador(producto.idCategoria());
    }

    private void validarIdentificador(long identificador) {
        if (identificador <= 0 || identificador > MAX_ENTERO_MYSQL) {
            throw new IllegalArgumentException("El identificador debe estar entre 1 y 4294967295.");
        }
    }

    private int longitud(String texto) {
        return texto.codePointCount(0, texto.length());
    }
}
