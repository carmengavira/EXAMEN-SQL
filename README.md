# EXAMEN-SQL

Prácticas de SQL de IISSI1 (Universidad de Sevilla) con MariaDB y HeidiSQL: los laboratorios de la tienda online y los exámenes, resueltos, corregidos y probados en MariaDB 10.11.

```
EXAMEN-SQL/
├── README.md                ← este fichero (esquema de SQL)
├── laboratorios/            ← tiendaOnline: lab2 DDL, lab3 DML, lab4 consultas, lab5 avanzado
└── examenes/                ← una carpeta por examen, con enunciado y solución
```

Cada carpeta tiene su README con el enunciado y el orden en que se ejecutan los scripts. Los scripts llevan comentarios con la explicación y con los errores corregidos.

---

# Esquema de SQL (MariaDB)

## 1. DDL: crear tablas

```sql
DROP TABLE IF EXISTS Hija;            -- borrar: hijas primero
CREATE TABLE Padre (
    id      INT NOT NULL AUTO_INCREMENT,
    nombre  VARCHAR(100) NOT NULL UNIQUE,
    precio  DECIMAL(10,2) DEFAULT 0,
    tipo    ENUM('A','B') NOT NULL,
    PRIMARY KEY (id),
    CONSTRAINT precioOk CHECK (precio >= 0)      -- sin coma final
);
CREATE TABLE Hija (
    id       INT NOT NULL AUTO_INCREMENT,
    padreId  INT NOT NULL,
    PRIMARY KEY (id),
    FOREIGN KEY (padreId) REFERENCES Padre(id) ON DELETE CASCADE
);
```

| Restricción | Para qué |
|---|---|
| `PRIMARY KEY` | Identifica la fila (única y no nula) |
| `AUTO_INCREMENT` | Genera 1, 2, 3… |
| `NOT NULL` | Obligatorio |
| `UNIQUE` / `UNIQUE(a,b)` | Sin repetidos |
| `DEFAULT v` | Valor por defecto |
| `CHECK (cond)` | Condición sobre la misma fila |
| `FOREIGN KEY … REFERENCES` | El valor existe en otra tabla |
| `ON DELETE / ON UPDATE CASCADE · SET NULL · RESTRICT` | Qué pasa con los hijos al borrar o cambiar el padre |

| Tipo | Uso |
|---|---|
| `INT`, `TINYINT`, `BIGINT` | Enteros |
| `DECIMAL(p,s)` | Dinero, valores exactos |
| `DOUBLE` | Reales aproximados |
| `CHAR(n)` / `VARCHAR(n)` / `TEXT` | Texto fijo / variable / largo |
| `DATE`, `TIME`, `DATETIME` | `'AAAA-MM-DD'`, `'HH:MM:SS'` |
| `BOOLEAN` | TRUE/FALSE (1/0) |
| `ENUM('x','y')` | Lista cerrada |

```sql
ALTER TABLE t ADD COLUMN c INT;
ALTER TABLE t DROP COLUMN c;
ALTER TABLE t MODIFY COLUMN c VARCHAR(50) NOT NULL;
ALTER TABLE t ADD CONSTRAINT nom CHECK (c > 0);
ALTER TABLE t DROP CONSTRAINT nom;
TRUNCATE TABLE t;   DROP TABLE IF EXISTS t;
```

Relaciones: en una 1:N la FK va en el lado N; una N:M necesita una tabla intermedia con dos FK. Un `CHECK` no puede mirar otras filas ni usar `CURDATE()`: eso va en un trigger.

## 2. DML: modificar datos

```sql
INSERT INTO t (c1, c2) VALUES (v1, v2), (v3, v4);
INSERT INTO t (c1, c2) SELECT ... ;
UPDATE t SET c1 = v1, c2 = c2 + 1 WHERE cond;     -- sin WHERE: todas las filas
DELETE FROM t WHERE cond;                          -- sin WHERE: todas las filas
SELECT LAST_INSERT_ID();                           -- último id generado
```

Inserta los padres antes que las hijas. Prueba el `WHERE` con un `SELECT` antes de un `UPDATE` o `DELETE`. `DELETE` conserva el contador de `AUTO_INCREMENT`; `TRUNCATE` lo reinicia.

## 3. SELECT

```sql
SELECT   [DISTINCT] col, expr AS alias, AGG(col)   -- 5
FROM     t1 a [LEFT] JOIN t2 b ON a.id = b.aId      -- 1
WHERE    cond_filas                                -- 2  (sin agregados)
GROUP BY col                                       -- 3
HAVING   cond_grupos                               -- 4  (con agregados)
ORDER BY col [ASC|DESC]                            -- 6
LIMIT    n [OFFSET m];                             -- 7
```
Los números indican el orden de ejecución. Toda columna no agregada del `SELECT` tiene que ir en el `GROUP BY`.

| Operador | Ejemplo |
|---|---|
| `= <> < > <= >=` | `precio >= 10` |
| `AND OR NOT` | `(a OR b) AND c` |
| `BETWEEN x AND y` (incluye extremos) | `edad BETWEEN 18 AND 30` |
| `IN` (lista o subconsulta) | `tipo IN ('A','B')` |
| `LIKE` (`%` cualquier cadena, `_` un carácter) | `nombre LIKE 'A%'` |
| `IS NULL` / `IS NOT NULL` | `fecha IS NULL` |

| Funciones | |
|---|---|
| Agregadas | `COUNT(*)`, `COUNT(col)`, `COUNT(DISTINCT col)`, `SUM`, `AVG`, `MAX`, `MIN` |
| Texto | `CONCAT`, `UPPER`, `LOWER`, `LENGTH`, `SUBSTRING(s,i,n)`, `TRIM`, `REPLACE` |
| Números | `ROUND(x,2)`, `TRUNCATE(x,2)`, `ABS`, `CEIL`, `FLOOR`, `MOD` |
| Fechas | `NOW()`, `CURDATE()`, `YEAR`, `MONTH`, `DAY`, `DATEDIFF(f1,f2)`, `TIMESTAMPDIFF(YEAR,f1,f2)`, `DATE_ADD(f, INTERVAL n DAY)`, `DATE_FORMAT` |
| Nulos / condición | `IFNULL(x,0)`, `COALESCE(a,b)`, `IF(c,x,y)`, `CASE WHEN … THEN … ELSE … END` |

| JOIN | Devuelve |
|---|---|
| `[INNER] JOIN` | Solo las filas con pareja |
| `LEFT JOIN` | Todas las de la izquierda (NULL si no hay pareja) |
| `RIGHT JOIN` | Todas las de la derecha |
| `CROSS JOIN` | Todas con todas |
| `t a JOIN t b` | Autojoin |

```sql
-- "los que no tienen" (dos formas)
SELECT a.* FROM A a LEFT JOIN B b ON b.aId = a.id WHERE b.id IS NULL;
SELECT a.* FROM A a WHERE NOT EXISTS (SELECT * FROM B b WHERE b.aId = a.id);

-- contar incluyendo 0  (COUNT(b.id), no COUNT(*))
SELECT a.nombre, COUNT(b.id) FROM A a LEFT JOIN B b ON b.aId = a.id GROUP BY a.id, a.nombre;

-- mayor que la media / el máximo
SELECT * FROM t WHERE precio > (SELECT AVG(precio) FROM t);
SELECT * FROM t WHERE precio >= ALL (SELECT precio FROM t);

-- subconsulta en FROM (alias obligatorio)
SELECT AVG(x.n) FROM (SELECT aId, COUNT(*) n FROM B GROUP BY aId) AS x;

-- UNION (quita duplicados) / UNION ALL (los deja)
SELECT nombre FROM A UNION SELECT nombre FROM B;
```

| Si el enunciado dice… | Usa… |
|---|---|
| "para cada", "número de", "total", "media" | `GROUP BY` + agregado |
| "con más de N…" (sobre el agregado) | `HAVING` |
| "que no tienen", "nunca" | `LEFT JOIN … IS NULL` / `NOT EXISTS` |
| "el que más", "el máximo" | `ORDER BY … DESC LIMIT 1` / `>= ALL` / `= (SELECT MAX…)` |
| "sin repetir" | `DISTINCT` |

## 4. Vistas, procedimientos, funciones, triggers y transacciones

```sql
-- VISTA
CREATE OR REPLACE VIEW vNombre AS SELECT ... ;

-- PROCEDIMIENTO
DELIMITER //
CREATE OR REPLACE PROCEDURE pNombre(IN p_a INT, OUT p_b INT)
BEGIN
    DECLARE v INT DEFAULT 0;
    SELECT COUNT(*) INTO v FROM t WHERE id = p_a;
    SET p_b = v;
END //
DELIMITER ;
CALL pNombre(1, @r);  SELECT @r;

-- FUNCIÓN
DELIMITER //
CREATE OR REPLACE FUNCTION fNombre(p_a INT) RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
    DECLARE v DECIMAL(10,2);
    SELECT SUM(x) INTO v FROM t WHERE id = p_a;
    RETURN IFNULL(v, 0);
END //
DELIMITER ;
SELECT fNombre(1);

-- TRIGGER
DELIMITER //
CREATE OR REPLACE TRIGGER tNombre
BEFORE INSERT ON t            -- BEFORE|AFTER  INSERT|UPDATE|DELETE
FOR EACH ROW
BEGIN
    IF NEW.c < 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error: ...';
    END IF;
END //
DELIMITER ;

-- TRANSACCIÓN (dentro de un procedimiento)
DECLARE EXIT HANDLER FOR SQLEXCEPTION
BEGIN
    ROLLBACK;
    RESIGNAL;        -- vuelve a lanzar el error original con su mensaje
END;
START TRANSACTION;
    ...;
COMMIT;
```

Control de flujo: `IF c THEN … ELSEIF c THEN … ELSE … END IF;` y `WHILE c DO … END WHILE;`. Variables: `DECLARE` (al principio del `BEGIN`), `SET`, `SELECT … INTO` (una sola fila) y `@var` de sesión.

> **Ojo:** no llames a una variable o a un parámetro igual que una columna. En `WHERE clienteId = clienteId` MariaDB usa la variable en los dos lados y la condición siempre es cierta. Usa prefijos: `v_clienteId`, `p_clienteId`.

| | Procedimiento | Función | Trigger |
|---|---|---|---|
| Se ejecuta | `CALL p()` | Dentro de una expresión | Solo, al hacer INSERT/UPDATE/DELETE |
| Devuelve | OUT o SELECT | Un valor (`RETURN`) | Nada |
| Parámetros | IN, OUT, INOUT | Solo entrada | Ninguno: usa NEW y OLD |

| Trigger | NEW | OLD | Uso |
|---|---|---|---|
| INSERT | Sí | No | |
| UPDATE | Sí | Sí | |
| DELETE | No | Sí | |
| BEFORE | Se puede cambiar (`SET NEW.c`) | | Validar con SIGNAL, corregir valores |
| AFTER | Solo lectura | | Actualizar otras tablas, históricos |

Un trigger no puede modificar su propia tabla, y cada trigger responde a un solo evento (para INSERT y UPDATE hacen falta dos).

## 5. Errores frecuentes en MariaDB

| Error / síntoma | Causa | Solución |
|---|---|---|
| `You have an error in your SQL syntax near ')'` | Coma antes del paréntesis final o falta `;` | Quitar la coma, poner `;` |
| El procedimiento o trigger se corta a la mitad | Falta `DELIMITER` | `DELIMITER //` … `END //` `DELIMITER ;` |
| `Cannot add or update a child row` | La FK no existe en el padre | Insertar antes el padre |
| `Cannot delete or update a parent row` | El padre tiene hijos (RESTRICT) | Borrar los hijos o usar `ON DELETE CASCADE` |
| `Can't create table (errno 150)` | La tabla referenciada no existe o los tipos de la FK no coinciden | Crear primero los padres, con los mismos tipos |
| `Duplicate entry … for key` | Viola PRIMARY KEY o UNIQUE | Cambiar el valor |
| `CONSTRAINT … failed` | No cumple un CHECK | Revisar el dato |
| `Column … is ambiguous` | La columna está en varias tablas del JOIN | Prefijar con el alias: `p.id` |
| `Invalid use of group function` | Agregado en el WHERE | Usar HAVING |
| `Result consisted of more than one row` | `SELECT … INTO` devuelve varias filas | Filtrar hasta dejar una fila |
| `Can't update table … in trigger` (1442) | El trigger modifica su propia tabla | Usar BEFORE y `SET NEW.c` |
| `Table '…' doesn't exist` (1146) con la tabla creada | Mayúsculas distintas (`pedidos` frente a `Pedidos`) en Linux/Mac | Escribir el nombre igual que en el CREATE |
| Comparar con NULL no devuelve nada | Usaste `= NULL` | `IS NULL` |
| `MONTH(CURDATE()) - 1` da 0 en enero | El mes no "da la vuelta" al año | `CURDATE() - INTERVAL 1 MONTH` o rangos de fechas |
