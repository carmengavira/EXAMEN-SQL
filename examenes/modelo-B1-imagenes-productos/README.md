# Examen de laboratorio: modelo B1 (Tienda Online)

Se parte de la `tiendaOnline` de los laboratorios (aquí `Productos` tiene además una columna `stock`):

![Modelo conceptual](tiendaOnline.svg)

## Enunciado

**1. Creación de tabla (3 puntos).** Se desea poder mostrar varias imágenes de cada producto. Cada imagen tiene una url para guardar la ruta en el servidor (máximo 255 caracteres), que no puede ser nula. Se debe indicar cuál de las fotos es la "principal" para mostrarla en el catálogo general. Para cada imagen se guarda la fecha de subida, que es opcional. Si un producto cambia de `id`, sus imágenes se actualizan automáticamente, y si el producto se elimina, sus imágenes también desaparecen.

**2. Consulta (3 puntos).** Nombre del producto y número total de imágenes de cada uno, solo para los productos con menos de tres fotos (0, 1 o 2), ordenado de menor a mayor número de fotos.

**3. Trigger (4 puntos).** Regla de negocio: "Un producto no puede tener más de 5 fotos en total". Crear un trigger que se ejecute antes de insertar una imagen y muestre un mensaje si no se cumple.

**Extra (otroejercicio.md).** Nombre del producto y fecha de la última foto subida, solo para los productos de tipo 'Digitales'.

## Ficheros y orden de ejecución

1. `0.creacionTablas.sql` y `0.poblarBd.sql`: tablas y datos del examen.
2. `2.solucion.sql`: crea la tabla (ej. 1) y el trigger (ej. 3), y contiene la consulta (ej. 2).
3. `1.insertsFotos.sql`: fotos de prueba (la Laptop ya tiene 5, para probar el trigger).
4. Vuelve a ejecutar la consulta del ej. 2 y `3.otroEjercicio.sql`.

`README.pdf` es el enunciado original.

## Resultados comprobados en MariaDB

- Ej. 2: Camiseta 0, Documental 0, Película 1, Tableta Gráfica 1, Curso Online 2, Videojuego 2.
- Ej. 3: la 6ª foto de la Laptop da el error "Un producto no puede tener más de 5 fotos", y la 5ª del Libro Electrónico entra bien.
- Cascadas: al cambiar el id del Videojuego, sus fotos le siguen, y al borrarlo desaparecen.
- Extra: Libro Electrónico 2024-06-30, Curso Online 2024-03-15, Videojuego 2024-02-05, Película NULL. El Documental no sale porque no tiene fotos.
