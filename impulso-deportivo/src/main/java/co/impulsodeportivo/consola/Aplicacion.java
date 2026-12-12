package co.impulsodeportivo.consola;

import co.impulsodeportivo.modelo.Categoria;
import co.impulsodeportivo.modelo.Producto;
import co.impulsodeportivo.servicio.ProductoServicio;
import java.math.BigDecimal;
import java.sql.SQLException;
import java.util.List;
import java.util.NoSuchElementException;
import java.util.Scanner;

public final class Aplicacion {
    private final ProductoServicio servicio = new ProductoServicio();
    private final Scanner entrada;

    private Aplicacion(Scanner entrada) {
        this.entrada = entrada;
    }

    public static void main(String[] argumentos) {
        try (Scanner entrada = new Scanner(System.in)) {
            new Aplicacion(entrada).ejecutar();
        }
    }

    private void ejecutar() {
        System.out.println("Impulso Deportivo | Gestión de productos");
        while (true) {
            System.out.println("""

                    1. Registrar producto
                    2. Listar productos
                    3. Buscar producto por ID
                    4. Actualizar producto
                    5. Eliminar producto
                    6. Listar categorías
                    0. Salir
                    """);
            try {
                switch (leer("Opción")) {
                    case "1" -> registrarProducto();
                    case "2" -> listarProductos();
                    case "3" -> consultarProducto();
                    case "4" -> actualizarProducto();
                    case "5" -> eliminarProducto();
                    case "6" -> mostrarCategorias(servicio.listarCategorias());
                    case "0" -> {
                        return;
                    }
                    default -> System.out.println("Elige una opción del menú.");
                }
            } catch (NumberFormatException error) {
                System.out.println("Ingresa un número válido en el campo solicitado.");
            } catch (IllegalArgumentException | IllegalStateException error) {
                System.out.println(error.getMessage());
            } catch (SQLException error) {
                mostrarErrorMysql(error);
            } catch (NoSuchElementException finDeEntrada) {
                return;
            }
        }
    }

    private void registrarProducto() throws SQLException {
        List<Categoria> categorias = servicio.listarCategorias();
        if (categorias.isEmpty()) {
            System.out.println("Primero registra una categoría en MySQL. Puedes usar el archivo 02 de la carpeta sql.");
            return;
        }
        mostrarCategorias(categorias);
        long idProducto = servicio.registrarProducto(leerProducto(0));
        System.out.println("Producto registrado con ID " + idProducto + ".");
    }

    private void listarProductos() throws SQLException {
        List<Producto> productos = servicio.listarProductos();
        if (productos.isEmpty()) {
            System.out.println("Todavía no hay productos registrados.");
        }
        productos.forEach(this::mostrarProducto);
    }

    private void consultarProducto() throws SQLException {
        long idProducto = Long.parseLong(leer("ID del producto"));
        servicio.buscarProducto(idProducto).ifPresentOrElse(
                this::mostrarProducto, () -> System.out.println("No existe un producto con ese ID."));
    }

    private void actualizarProducto() throws SQLException {
        long idProducto = Long.parseLong(leer("ID del producto"));
        var productoActual = servicio.buscarProducto(idProducto);
        if (productoActual.isEmpty()) {
            System.out.println("No existe un producto con ese ID.");
            return;
        }
        mostrarProducto(productoActual.get());
        mostrarCategorias(servicio.listarCategorias());
        System.out.println("Digita los datos completos que quieres guardar.");
        boolean actualizado = servicio.actualizarProducto(leerProducto(idProducto));
        System.out.println(actualizado ? "Producto actualizado." : "No se encontró el producto para actualizar.");
    }

    private void eliminarProducto() throws SQLException {
        long idProducto = Long.parseLong(leer("ID del producto"));
        if (!leer("Escribe SI para confirmar la eliminación").equalsIgnoreCase("SI")) {
            System.out.println("Eliminación cancelada.");
            return;
        }
        boolean eliminado = servicio.eliminarProducto(idProducto);
        System.out.println(eliminado ? "Producto eliminado." : "No existe un producto con ese ID.");
    }

    private Producto leerProducto(long idProducto) {
        String codigo = leer("Código");
        String nombre = leer("Nombre");
        String descripcion = leer("Descripción opcional");
        String precioIngresado = leer("Precio sin separadores de miles, por ejemplo 54900.50");
        if (!precioIngresado.matches("[0-9]+([.,][0-9]{1,2})?")) {
            throw new IllegalArgumentException("Escribe el precio con hasta dos decimales y sin separadores de miles.");
        }
        BigDecimal precio = new BigDecimal(precioIngresado.replace(',', '.'));
        long stockMinimo = Long.parseLong(leer("Stock mínimo"));
        long idCategoria = Long.parseLong(leer("ID de la categoría"));
        String estado = leer("Activo (S/N)");
        if (!estado.equalsIgnoreCase("S") && !estado.equalsIgnoreCase("N")) {
            throw new IllegalArgumentException("Escribe S para activo o N para inactivo.");
        }
        return new Producto(idProducto, codigo, nombre, descripcion.isEmpty() ? null : descripcion,
                precio, stockMinimo, estado.equalsIgnoreCase("S"), idCategoria);
    }

    private void mostrarCategorias(List<Categoria> categorias) {
        if (categorias.isEmpty()) {
            System.out.println("No hay categorías registradas.");
        }
        for (Categoria categoria : categorias) {
            System.out.printf("%d | %s%n", categoria.idCategoria(), categoria.nombreCategoria());
        }
    }

    private void mostrarProducto(Producto producto) {
        String estado = producto.activo() ? "Activo" : "Inactivo";
        String descripcion = producto.descripcion() == null ? "" : producto.descripcion();
        System.out.printf("%d | %s | %s | %s | Precio %s | Stock mínimo %d | Categoría %d | %s%n",
                producto.idProducto(), producto.codigo(), producto.nombre(), descripcion,
                producto.precio().toPlainString(), producto.stockMinimo(), producto.idCategoria(), estado);
    }

    private String leer(String campo) {
        System.out.print(campo + ": ");
        return entrada.nextLine().strip();
    }

    private void mostrarErrorMysql(SQLException error) {
        String mensaje = switch (error.getErrorCode()) {
            case 1045 -> "Revisa el usuario y la contraseña de MySQL.";
            case 1049, 1146 -> "Revisa que se haya ejecutado el modelo físico de tienda_deportiva.";
            case 1062 -> "Ya existe un producto con ese código.";
            case 1451 -> "El producto tiene registros asociados. Puedes cambiar su estado a inactivo.";
            case 1452 -> "La categoría seleccionada no existe.";
            default -> "No se pudo consultar MySQL. Revisa el servidor, la conexión y el controlador JDBC.";
        };
        System.out.println(mensaje + " (Código MySQL: " + error.getErrorCode() + ")");
    }
}
