-- Intentos de meter datos malos. Hay que ejecutarlas una a una:
-- las que ponen FALLA tienen que dar error.
SET client_encoding TO 'UTF8';
SET timezone TO 'Europe/Madrid';

INSERT INTO pedido (mesa_id) VALUES (1);

-- FALLA: la mesa 1 ya tiene una cuenta abierta
INSERT INTO pedido (mesa_id) VALUES (1);

-- FALLA: el pedido 1 está cobrado
INSERT INTO linea_pedido (pedido_id, producto_id, cantidad) VALUES (1, 1, 1);

-- FALLA: lo mismo, pero subiendo la cantidad de algo que ya habían pedido
UPDATE linea_pedido SET cantidad = cantidad + 1 WHERE pedido_id = 1 AND producto_id = 2;

INSERT INTO reserva (mesa_id, nombre, personas, inicio, fin)
VALUES (1, 'Ana', 2, '2027-02-01 21:00', '2027-02-01 23:00');

-- FALLA: se pisa con la de Ana
INSERT INTO reserva (mesa_id, nombre, personas, inicio, fin)
VALUES (1, 'Luis', 2, '2027-02-01 22:00', '2027-02-01 23:30');

-- Esta sí entra, empieza justo cuando se va Ana
INSERT INTO reserva (mesa_id, nombre, personas, inicio, fin)
VALUES (1, 'Luis', 2, '2027-02-01 23:00', '2027-02-02 00:30');

-- Dejarlo como estaba
DELETE FROM pedido WHERE mesa_id = 1 AND cerrado_en IS NULL;
DELETE FROM reserva WHERE nombre IN ('Ana', 'Luis');
