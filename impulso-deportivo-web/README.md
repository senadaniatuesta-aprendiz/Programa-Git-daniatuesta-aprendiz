# Impulso Deportivo

Módulo web de gestión de productos del catálogo. Conserva el modelo físico de MySQL de la Guía 6 y reutiliza las clases de datos y el acceso JDBC de la evidencia anterior. La pantalla adapta la vista de gestión del prototipo con su cabecera azul, el área clara de trabajo y los controles en verde.

**Evidencia** GA7-220501096-AA2-EV02 · Módulos de software codificados y probados

**Aprendiz** Erika Daniela Atuesta Soto

**Programa** Tecnología en Análisis y Desarrollo de Software · Ficha 3336198

## Funcionamiento

El servlet `ProductoServlet` recibe las solicitudes en `/productos`. El método `doGet` carga el catálogo, filtra por código o nombre y recupera la referencia para editarla. El método `doPost` registra, actualiza o elimina productos y devuelve mensajes ante errores de validación. La vista JSP usa JSTL para mostrar las filas, las categorías y los mensajes que prepara el servlet.

El alcance es la gestión local de productos. Las operaciones usan las tablas `Producto` y `Categoria`. El stock mínimo es el umbral de inventario configurado para un producto.

## Entorno de ejecución

- Java 17 o posterior, Maven, Tomcat 10.1 y MySQL 8.
- El esquema se entrega en `sql/01_Tienda_deportiva_modelo_fisico.sql`. Las categorías de ejemplo están en `sql/02_Categorias_de_prueba.sql`.
- Tomcat lee las variables de entorno `IMPULSO_DB_USUARIO` y `IMPULSO_DB_CLAVE`. Su URL JDBC predeterminada es `jdbc:mysql://localhost:3306/tienda_deportiva`. Puede configurarse con `IMPULSO_DB_URL`.
- `mvn clean package` genera `target/impulso-deportivo-web.war`. En una instalación local de Tomcat, el WAR se despliega en `webapps`; la pantalla queda en `http://localhost:8080/impulso-deportivo-web/` si se usa el puerto predeterminado.

## Pruebas del módulo

Pruebas HTTP ejecutadas con Tomcat 10.1.63, MySQL 8.4.7 y el esquema incluido.

| Operación | Resultado observado |
| --- | --- |
| Abrir el módulo | Se cargaron la vista JSP, los estilos y las categorías de MySQL. |
| Registrar producto | El formulario guardó la referencia `EV02-001` y redirigió al catálogo. |
| Consultar catálogo | La búsqueda por código devolvió el producto y el precio `54900.50`. |
| Actualizar producto | El formulario mostró los datos existentes. El precio cambió a `59900.00` y el producto quedó inactivo. |
| Eliminar producto | La referencia dejó de aparecer en la búsqueda. La edición del ID eliminado devolvió una respuesta 404. |
| Validar formularios | El precio de cero se rechazó, un código duplicado devolvió 409 y un envío sin token de formulario devolvió 403. |
