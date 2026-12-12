package co.impulsodeportivo.dao;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

final class ConexionMysql {
    private ConexionMysql() {
    }

    static Connection abrir() throws SQLException {
        String urlPredeterminada = "jdbc:mysql://localhost:3306/tienda_deportiva?connectTimeout=5000";
        String url = System.getenv().getOrDefault("IMPULSO_DB_URL", urlPredeterminada);
        String usuario = System.getenv("IMPULSO_DB_USUARIO");
        String clave = System.getenv("IMPULSO_DB_CLAVE");
        if (usuario == null || usuario.isBlank()) {
            throw new IllegalStateException("Configura IMPULSO_DB_USUARIO con tu usuario de MySQL.");
        }
        return DriverManager.getConnection(url, usuario, clave);
    }
}
