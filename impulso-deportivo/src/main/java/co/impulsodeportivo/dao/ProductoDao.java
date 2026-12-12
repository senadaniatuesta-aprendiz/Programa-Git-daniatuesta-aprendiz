package co.impulsodeportivo.dao;

import co.impulsodeportivo.modelo.Producto;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

public final class ProductoDao {
    private static final String CONSULTA_PRODUCTOS = """
            SELECT id_producto, codigo, nombre, descripcion, precio, stock_minimo, activo, id_categoria
            FROM Producto
            """;

    public long insertarProducto(Producto producto) throws SQLException {
        String sql = """
                INSERT INTO Producto (codigo, nombre, descripcion, precio, stock_minimo, activo, id_categoria)
                VALUES (?, ?, ?, ?, ?, ?, ?)
                """;
        try (Connection conexion = ConexionMysql.abrir();
                PreparedStatement sentencia = conexion.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            asignarCampos(sentencia, producto);
            sentencia.executeUpdate();
            try (ResultSet claves = sentencia.getGeneratedKeys()) {
                if (claves.next()) {
                    return claves.getLong(1);
                }
                throw new SQLException("MySQL no devolvió el identificador del producto creado.");
            }
        }
    }

    public Optional<Producto> buscarProducto(long idProducto) throws SQLException {
        String sql = CONSULTA_PRODUCTOS + "WHERE id_producto = ?";
        try (Connection conexion = ConexionMysql.abrir();
                PreparedStatement sentencia = conexion.prepareStatement(sql)) {
            sentencia.setLong(1, idProducto);
            try (ResultSet filas = sentencia.executeQuery()) {
                return filas.next() ? Optional.of(leerProducto(filas)) : Optional.empty();
            }
        }
    }

    public List<Producto> listarProductos() throws SQLException {
        String sql = CONSULTA_PRODUCTOS + "ORDER BY id_producto";
        List<Producto> productos = new ArrayList<>();
        try (Connection conexion = ConexionMysql.abrir();
                PreparedStatement sentencia = conexion.prepareStatement(sql);
                ResultSet filas = sentencia.executeQuery()) {
            while (filas.next()) {
                productos.add(leerProducto(filas));
            }
        }
        return productos;
    }

    public boolean actualizarProducto(Producto producto) throws SQLException {
        String sql = """
                UPDATE Producto
                SET codigo = ?, nombre = ?, descripcion = ?, precio = ?, stock_minimo = ?, activo = ?, id_categoria = ?
                WHERE id_producto = ?
                """;
        try (Connection conexion = ConexionMysql.abrir();
                PreparedStatement sentencia = conexion.prepareStatement(sql)) {
            asignarCampos(sentencia, producto);
            sentencia.setLong(8, producto.idProducto());
            return sentencia.executeUpdate() == 1;
        }
    }

    public boolean eliminarProducto(long idProducto) throws SQLException {
        try (Connection conexion = ConexionMysql.abrir();
                PreparedStatement sentencia = conexion.prepareStatement("DELETE FROM Producto WHERE id_producto = ?")) {
            sentencia.setLong(1, idProducto);
            return sentencia.executeUpdate() == 1;
        }
    }

    private void asignarCampos(PreparedStatement sentencia, Producto producto) throws SQLException {
        sentencia.setString(1, producto.codigo());
        sentencia.setString(2, producto.nombre());
        sentencia.setString(3, producto.descripcion());
        sentencia.setBigDecimal(4, producto.precio());
        sentencia.setLong(5, producto.stockMinimo());
        sentencia.setBoolean(6, producto.activo());
        sentencia.setLong(7, producto.idCategoria());
    }

    private Producto leerProducto(ResultSet fila) throws SQLException {
        return new Producto(
                fila.getLong("id_producto"),
                fila.getString("codigo"),
                fila.getString("nombre"),
                fila.getString("descripcion"),
                fila.getBigDecimal("precio"),
                fila.getLong("stock_minimo"),
                fila.getBoolean("activo"),
                fila.getLong("id_categoria"));
    }
}
