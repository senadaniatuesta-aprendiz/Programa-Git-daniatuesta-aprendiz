# Impulso Deportivo

Módulo de gestión de productos del catálogo, desarrollado en Java con acceso a MySQL mediante JDBC.

**Evidencia** GA7-220501096-AA2-EV01 · Codificación de módulos del software

**Aprendiz** Erika Daniela Atuesta Soto

**Programa** Tecnología en Análisis y Desarrollo de Software · Ficha 3336198

## Funcionamiento

El menú de consola registra productos, lista el catálogo, consulta por identificador, actualiza los campos de un producto y permite eliminarlo previa confirmación. La opción de categorías muestra los identificadores que se pueden usar para registrar o actualizar un producto. La aplicación valida los campos requeridos, los límites del precio y el stock mínimo.

El código conserva los nombres y las relaciones de las tablas `Producto` y `Categoria` del modelo físico de la Guía 6. Los paquetes `modelo`, `dao`, `servicio` y `consola` contienen, respectivamente, los datos, las consultas JDBC, la validación y el menú.

## Resultados de la prueba

El módulo se probó con MySQL 8.4.7 y MySQL Connector/J 8.4.0, usando el modelo físico incluido.

| Operación | Resultado observado |
| --- | --- |
| Consultar categorías | El menú mostró la categoría Balones y su identificador. |
| Registrar | El producto de ejemplo `BAL-PRUEBA-01` quedó registrado con un ID generado por MySQL. |
| Consultar | El producto apareció en el listado y en la búsqueda individual, con el precio `54900.50`. |
| Actualizar | La búsqueda individual mostró el nuevo precio `59900.00`, el stock mínimo de 6 y el estado inactivo. |
| Eliminar | El menú conservó el producto al cancelar y lo eliminó al confirmar. La consulta posterior indicó que el ID ya no existía. |

## Entorno de ejecución

- JDK 17 o posterior, Maven y MySQL 8.
- Clase principal `co.impulsodeportivo.consola.Aplicacion`.
- Comando de ejecución desde el directorio de `pom.xml`: `mvn compile exec:java`.
- El esquema `tienda_deportiva` se encuentra en `sql/01_Tienda_deportiva_modelo_fisico.sql`. El archivo `sql/02_Categorias_de_prueba.sql` contiene categorías de ejemplo.
- La conexión usa `IMPULSO_DB_USUARIO` e `IMPULSO_DB_CLAVE`. La variable opcional `IMPULSO_DB_URL` permite cambiar la dirección predeterminada, `jdbc:mysql://localhost:3306/tienda_deportiva`.
