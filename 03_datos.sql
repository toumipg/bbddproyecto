-- Datos inventados, solo para probar
SET client_encoding TO 'UTF8';
SET timezone TO 'Europe/Madrid';

-- 20 mesas de 2, 4 y 6 plazas
INSERT INTO mesa (numero, plazas)
SELECT n, 2 + (n % 3) * 2 FROM generate_series(1, 20) AS n;

INSERT INTO producto (nombre, categoria, precio) VALUES
  ('Croquetas', 'entrante', 8.50),
  ('Ensalada', 'entrante', 7.00),
  ('Calamares', 'entrante', 9.50),
  ('Hamburguesa', 'principal', 12.50),
  ('Lubina', 'principal', 16.00),
  ('Entrecot', 'principal', 19.00),
  ('Tarta de queso', 'postre', 5.50),
  ('Flan', 'postre', 4.00),
  ('Agua', 'bebida', 2.00),
  ('Cerveza', 'bebida', 2.50),
  ('Café', 'bebida', 1.50);

-- Los pedidos se meten abiertos (si no, el disparador no deja añadir líneas),
-- así que hay que quitar un momento la regla de una cuenta por mesa
DROP INDEX un_pedido_abierto_por_mesa;

INSERT INTO pedido (mesa_id, abierto_en)
SELECT 1 + n % 20, '2026-01-01 13:00'::timestamptz + n * interval '5 minutes'
FROM generate_series(1, 100000) AS n;

INSERT INTO linea_pedido (pedido_id, producto_id, cantidad)
SELECT p.id, pr.id, 1 + (p.id + pr.id) % 4
FROM pedido p JOIN producto pr ON (p.id + pr.id) % 3 = 0;

UPDATE pedido SET cerrado_en = abierto_en + interval '75 minutes';

CREATE UNIQUE INDEX un_pedido_abierto_por_mesa
  ON pedido (mesa_id) WHERE cerrado_en IS NULL;

INSERT INTO reserva (mesa_id, nombre, personas, inicio, fin) VALUES
  (1, 'Marta', 4, '2027-01-15 21:00', '2027-01-15 23:00'),
  (2, 'Javier', 5, '2027-01-15 20:30', '2027-01-15 22:30'),
  (4, 'Lucía', 3, '2027-01-15 22:00', '2027-01-15 23:30'),
  (5, 'Pablo', 6, '2027-01-15 14:00', '2027-01-15 16:00'),
  (7, 'Carmen', 4, '2027-01-16 21:00', '2027-01-16 23:00');

ANALYZE;
