-- Evidencia GA6-220501096-AA2-EV03
-- Modelo fisico de la tienda de productos deportivos
-- Exportado desde el modelo de MySQL Workbench de la evidencia EV02
-- Ejecutar en una base nueva o vacia

SET FOREIGN_KEY_CHECKS = 0;

CREATE SCHEMA IF NOT EXISTS `tienda_deportiva` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci ;

CREATE TABLE IF NOT EXISTS `tienda_deportiva`.`Usuario` (
  `id_usuario` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `nombre` VARCHAR(100) NOT NULL,
  `apellido` VARCHAR(100) NOT NULL,
  `correo` VARCHAR(254) NOT NULL,
  `contrasena_hash` VARCHAR(255) NOT NULL,
  `rol` VARCHAR(30) NOT NULL,
  `cedula` VARCHAR(25) NOT NULL,
  `fecha_nacimiento` DATE NOT NULL,
  `activo` TINYINT(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`id_usuario`),
  UNIQUE INDEX `uq_Usuario_correo` (`correo` ASC) VISIBLE,
  UNIQUE INDEX `uq_Usuario_cedula` (`cedula` ASC) VISIBLE)
ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS `tienda_deportiva`.`Cliente` (
  `id_cliente` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `id_usuario` INT UNSIGNED NOT NULL,
  `telefono` VARCHAR(25) NOT NULL,
  `direccion` VARCHAR(255) NOT NULL,
  `ciudad` VARCHAR(100) NOT NULL,
  PRIMARY KEY (`id_cliente`),
  UNIQUE INDEX `uq_Cliente_id_usuario` (`id_usuario` ASC) VISIBLE,
  CONSTRAINT `fk_Cliente_Usuario`
    FOREIGN KEY (`id_usuario`)
    REFERENCES `tienda_deportiva`.`Usuario` (`id_usuario`)
    ON DELETE RESTRICT
    ON UPDATE RESTRICT)
ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS `tienda_deportiva`.`Categoria` (
  `id_categoria` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `nombre_categoria` VARCHAR(100) NOT NULL,
  `descripcion` VARCHAR(255) NULL DEFAULT NULL,
  PRIMARY KEY (`id_categoria`),
  UNIQUE INDEX `uq_Categoria_nombre_categoria` (`nombre_categoria` ASC) VISIBLE)
ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS `tienda_deportiva`.`Producto` (
  `id_producto` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `codigo` VARCHAR(40) NOT NULL,
  `nombre` VARCHAR(100) NOT NULL,
  `descripcion` VARCHAR(255) NULL DEFAULT NULL,
  `precio` DECIMAL(12,2) NOT NULL,
  `stock_minimo` INT UNSIGNED NOT NULL DEFAULT 0,
  `activo` TINYINT(1) NOT NULL DEFAULT 1,
  `id_categoria` INT UNSIGNED NOT NULL,
  PRIMARY KEY (`id_producto`),
  UNIQUE INDEX `uq_Producto_codigo` (`codigo` ASC) VISIBLE,
  INDEX `fk_Producto_Categoria` (`id_categoria` ASC) VISIBLE,
  CONSTRAINT `fk_Producto_Categoria`
    FOREIGN KEY (`id_categoria`)
    REFERENCES `tienda_deportiva`.`Categoria` (`id_categoria`)
    ON DELETE RESTRICT
    ON UPDATE RESTRICT)
ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS `tienda_deportiva`.`Carrito` (
  `id_carrito` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `id_cliente` INT UNSIGNED NOT NULL,
  `fecha_creacion` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `estado` VARCHAR(30) NOT NULL,
  PRIMARY KEY (`id_carrito`),
  INDEX `fk_Carrito_Cliente` (`id_cliente` ASC) VISIBLE,
  CONSTRAINT `fk_Carrito_Cliente`
    FOREIGN KEY (`id_cliente`)
    REFERENCES `tienda_deportiva`.`Cliente` (`id_cliente`)
    ON DELETE RESTRICT
    ON UPDATE RESTRICT)
ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS `tienda_deportiva`.`DetalleCarrito` (
  `id_detalle_carrito` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `id_carrito` INT UNSIGNED NOT NULL,
  `id_producto` INT UNSIGNED NOT NULL,
  `cantidad` INT UNSIGNED NOT NULL,
  PRIMARY KEY (`id_detalle_carrito`),
  UNIQUE INDEX `uq_DetalleCarrito_combinacion` (`id_carrito` ASC, `id_producto` ASC) VISIBLE,
  INDEX `fk_DetalleCarrito_Producto` (`id_producto` ASC) VISIBLE,
  CONSTRAINT `fk_DetalleCarrito_Carrito`
    FOREIGN KEY (`id_carrito`)
    REFERENCES `tienda_deportiva`.`Carrito` (`id_carrito`)
    ON DELETE RESTRICT
    ON UPDATE RESTRICT,
  CONSTRAINT `fk_DetalleCarrito_Producto`
    FOREIGN KEY (`id_producto`)
    REFERENCES `tienda_deportiva`.`Producto` (`id_producto`)
    ON DELETE RESTRICT
    ON UPDATE RESTRICT)
ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS `tienda_deportiva`.`Pedido` (
  `id_pedido` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `id_cliente` INT UNSIGNED NOT NULL,
  `fecha_pedido` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `estado` VARCHAR(30) NOT NULL,
  `direccion_envio` VARCHAR(255) NOT NULL,
  `ciudad_envio` VARCHAR(100) NOT NULL,
  PRIMARY KEY (`id_pedido`),
  INDEX `fk_Pedido_Cliente` (`id_cliente` ASC) VISIBLE,
  CONSTRAINT `fk_Pedido_Cliente`
    FOREIGN KEY (`id_cliente`)
    REFERENCES `tienda_deportiva`.`Cliente` (`id_cliente`)
    ON DELETE RESTRICT
    ON UPDATE RESTRICT)
ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS `tienda_deportiva`.`DetallePedido` (
  `id_detalle_pedido` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `id_pedido` INT UNSIGNED NOT NULL,
  `id_producto` INT UNSIGNED NOT NULL,
  `cantidad` INT UNSIGNED NOT NULL,
  `precio_unitario_venta` DECIMAL(12,2) NOT NULL,
  `descuento_unitario` DECIMAL(12,2) NOT NULL DEFAULT 0,
  `tasa_impuesto` DECIMAL(5,4) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id_detalle_pedido`),
  UNIQUE INDEX `uq_DetallePedido_combinacion` (`id_pedido` ASC, `id_producto` ASC) VISIBLE,
  INDEX `fk_DetallePedido_Producto` (`id_producto` ASC) VISIBLE,
  CONSTRAINT `fk_DetallePedido_Pedido`
    FOREIGN KEY (`id_pedido`)
    REFERENCES `tienda_deportiva`.`Pedido` (`id_pedido`)
    ON DELETE RESTRICT
    ON UPDATE RESTRICT,
  CONSTRAINT `fk_DetallePedido_Producto`
    FOREIGN KEY (`id_producto`)
    REFERENCES `tienda_deportiva`.`Producto` (`id_producto`)
    ON DELETE RESTRICT
    ON UPDATE RESTRICT)
ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS `tienda_deportiva`.`Pago` (
  `id_pago` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `id_pedido` INT UNSIGNED NOT NULL,
  `referencia_transaccion` VARCHAR(100) NOT NULL,
  `metodo_pago` VARCHAR(40) NOT NULL,
  `fecha_pago` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `importe` DECIMAL(12,2) NOT NULL,
  `estado_pago` VARCHAR(30) NOT NULL,
  PRIMARY KEY (`id_pago`),
  UNIQUE INDEX `uq_Pago_referencia_transaccion` (`referencia_transaccion` ASC) VISIBLE,
  INDEX `fk_Pago_Pedido` (`id_pedido` ASC) VISIBLE,
  CONSTRAINT `fk_Pago_Pedido`
    FOREIGN KEY (`id_pedido`)
    REFERENCES `tienda_deportiva`.`Pedido` (`id_pedido`)
    ON DELETE RESTRICT
    ON UPDATE RESTRICT)
ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS `tienda_deportiva`.`Devolucion` (
  `id_devolucion` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `id_pedido` INT UNSIGNED NOT NULL,
  `fecha_devolucion` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `motivo` VARCHAR(255) NOT NULL,
  `estado` VARCHAR(30) NOT NULL,
  PRIMARY KEY (`id_devolucion`),
  INDEX `fk_Devolucion_Pedido` (`id_pedido` ASC) VISIBLE,
  CONSTRAINT `fk_Devolucion_Pedido`
    FOREIGN KEY (`id_pedido`)
    REFERENCES `tienda_deportiva`.`Pedido` (`id_pedido`)
    ON DELETE RESTRICT
    ON UPDATE RESTRICT)
ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS `tienda_deportiva`.`DetalleDevolucion` (
  `id_detalle_devolucion` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `id_devolucion` INT UNSIGNED NOT NULL,
  `id_detalle_pedido` INT UNSIGNED NOT NULL,
  `cantidad` INT UNSIGNED NOT NULL,
  PRIMARY KEY (`id_detalle_devolucion`),
  UNIQUE INDEX `uq_DetalleDevolucion_combinacion` (`id_devolucion` ASC, `id_detalle_pedido` ASC) VISIBLE,
  INDEX `fk_DetalleDevolucion_DetallePedido` (`id_detalle_pedido` ASC) VISIBLE,
  CONSTRAINT `fk_DetalleDevolucion_Devolucion`
    FOREIGN KEY (`id_devolucion`)
    REFERENCES `tienda_deportiva`.`Devolucion` (`id_devolucion`)
    ON DELETE RESTRICT
    ON UPDATE RESTRICT,
  CONSTRAINT `fk_DetalleDevolucion_DetallePedido`
    FOREIGN KEY (`id_detalle_pedido`)
    REFERENCES `tienda_deportiva`.`DetallePedido` (`id_detalle_pedido`)
    ON DELETE RESTRICT
    ON UPDATE RESTRICT)
ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS `tienda_deportiva`.`Proveedor` (
  `id_proveedor` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `identificacion` VARCHAR(30) NOT NULL,
  `nombre` VARCHAR(100) NOT NULL,
  `correo` VARCHAR(254) NOT NULL,
  `telefono` VARCHAR(25) NOT NULL,
  `direccion` VARCHAR(255) NOT NULL,
  PRIMARY KEY (`id_proveedor`),
  UNIQUE INDEX `uq_Proveedor_identificacion` (`identificacion` ASC) VISIBLE)
ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS `tienda_deportiva`.`ProductoProveedor` (
  `id_producto` INT UNSIGNED NOT NULL,
  `id_proveedor` INT UNSIGNED NOT NULL,
  `plazo_entrega_dias` INT UNSIGNED NOT NULL DEFAULT 0,
  PRIMARY KEY (`id_producto`, `id_proveedor`),
  INDEX `fk_ProductoProveedor_Proveedor` (`id_proveedor` ASC) VISIBLE,
  CONSTRAINT `fk_ProductoProveedor_Producto`
    FOREIGN KEY (`id_producto`)
    REFERENCES `tienda_deportiva`.`Producto` (`id_producto`)
    ON DELETE RESTRICT
    ON UPDATE RESTRICT,
  CONSTRAINT `fk_ProductoProveedor_Proveedor`
    FOREIGN KEY (`id_proveedor`)
    REFERENCES `tienda_deportiva`.`Proveedor` (`id_proveedor`)
    ON DELETE RESTRICT
    ON UPDATE RESTRICT)
ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS `tienda_deportiva`.`MovimientoInventario` (
  `id_movimiento` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `id_producto` INT UNSIGNED NOT NULL,
  `id_usuario` INT UNSIGNED NOT NULL,
  `fecha_movimiento` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `tipo` VARCHAR(30) NOT NULL,
  `cantidad` INT UNSIGNED NOT NULL,
  `motivo` VARCHAR(255) NOT NULL,
  `referencia_operacion` VARCHAR(100) NOT NULL,
  PRIMARY KEY (`id_movimiento`),
  UNIQUE INDEX `uq_MovimientoInventario_referencia_operacion` (`referencia_operacion` ASC) VISIBLE,
  INDEX `fk_MovimientoInventario_Producto` (`id_producto` ASC) VISIBLE,
  INDEX `fk_MovimientoInventario_Usuario` (`id_usuario` ASC) VISIBLE,
  CONSTRAINT `fk_MovimientoInventario_Producto`
    FOREIGN KEY (`id_producto`)
    REFERENCES `tienda_deportiva`.`Producto` (`id_producto`)
    ON DELETE RESTRICT
    ON UPDATE RESTRICT,
  CONSTRAINT `fk_MovimientoInventario_Usuario`
    FOREIGN KEY (`id_usuario`)
    REFERENCES `tienda_deportiva`.`Usuario` (`id_usuario`)
    ON DELETE RESTRICT
    ON UPDATE RESTRICT)
ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS `tienda_deportiva`.`Factura` (
  `id_factura` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `id_pedido` INT UNSIGNED NOT NULL,
  `numero_factura` VARCHAR(40) NOT NULL,
  `fecha_emision` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id_factura`),
  UNIQUE INDEX `uq_Factura_id_pedido` (`id_pedido` ASC) VISIBLE,
  UNIQUE INDEX `uq_Factura_numero_factura` (`numero_factura` ASC) VISIBLE,
  CONSTRAINT `fk_Factura_Pedido`
    FOREIGN KEY (`id_pedido`)
    REFERENCES `tienda_deportiva`.`Pedido` (`id_pedido`)
    ON DELETE RESTRICT
    ON UPDATE RESTRICT)
ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS `tienda_deportiva`.`Auditoria` (
  `id_auditoria` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `id_usuario` INT UNSIGNED NULL DEFAULT NULL,
  `fecha_evento` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `accion` VARCHAR(100) NOT NULL,
  `entidad_afectada` VARCHAR(100) NOT NULL,
  `identificador_registro` VARCHAR(255) NOT NULL,
  `resultado` VARCHAR(100) NOT NULL,
  PRIMARY KEY (`id_auditoria`),
  INDEX `fk_Auditoria_Usuario` (`id_usuario` ASC) VISIBLE,
  CONSTRAINT `fk_Auditoria_Usuario`
    FOREIGN KEY (`id_usuario`)
    REFERENCES `tienda_deportiva`.`Usuario` (`id_usuario`)
    ON DELETE RESTRICT
    ON UPDATE RESTRICT)
ENGINE = InnoDB;
SET FOREIGN_KEY_CHECKS = 1;
