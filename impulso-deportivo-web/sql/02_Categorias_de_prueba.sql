-- Datos de ejemplo para una base local de prueba. Conserva las categorías existentes.
USE tienda_deportiva;

INSERT INTO Categoria (nombre_categoria, descripcion)
SELECT 'Balones', 'Balones para distintas disciplinas'
WHERE NOT EXISTS (SELECT 1 FROM Categoria WHERE nombre_categoria = 'Balones');

INSERT INTO Categoria (nombre_categoria, descripcion)
SELECT 'Accesorios', 'Accesorios para entrenamiento'
WHERE NOT EXISTS (SELECT 1 FROM Categoria WHERE nombre_categoria = 'Accesorios');
