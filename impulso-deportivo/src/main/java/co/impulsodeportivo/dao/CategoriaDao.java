package co.impulsodeportivo.dao;

import co.impulsodeportivo.modelo.Categoria;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public final class CategoriaDao {
    public List<Categoria> listarCategorias() throws SQLException {
        String sql = "SELECT id_categoria, nombre_categoria FROM Categoria ORDER BY nombre_categoria";
        List<Categoria> categorias = new ArrayList<>();
        try (Connection conexion = ConexionMysql.abrir();
                PreparedStatement sentencia = conexion.prepareStatement(sql);
                ResultSet filas = sentencia.executeQuery()) {
            while (filas.next()) {
                categorias.add(new Categoria(filas.getLong("id_categoria"), filas.getString("nombre_categoria")));
            }
        }
        return categorias;
    }
}
