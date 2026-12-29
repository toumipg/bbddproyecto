SET timezone TO 'Europe/Madrid';

-- Los dos productos que más ingresan de cada categoría
SELECT categoria, nombre, ingresos
FROM (
  SELECT pr.categoria, pr.nombre,
         sum(l.cantidad * l.precio_unitario) AS ingresos,
         rank() OVER (PARTITION BY pr.categoria
                      ORDER BY sum(l.cantidad * l.precio_unitario) DESC) AS puesto
  FROM linea_pedido l JOIN producto pr ON pr.id = l.producto_id
  GROUP BY pr.categoria, pr.nombre
) t
WHERE puesto <= 2
ORDER BY categoria, puesto;

-- Ingresos por mes
SELECT to_char(p.abierto_en, 'YYYY-MM') AS mes,
       count(DISTINCT p.id) AS pedidos,
       sum(l.cantidad * l.precio_unitario) AS ingresos
FROM pedido p JOIN linea_pedido l ON l.pedido_id = p.id
GROUP BY mes
ORDER BY mes;

-- Gasto medio por pedido en cada mesa.
-- Primero el total de cada pedido y luego la media, porque con un avg()
-- directo saldría la media por línea.
SELECT m.numero AS mesa, m.plazas, round(avg(t.total), 2) AS gasto_medio
FROM (
  SELECT p.id, p.mesa_id, sum(l.cantidad * l.precio_unitario) AS total
  FROM pedido p JOIN linea_pedido l ON l.pedido_id = p.id
  GROUP BY p.id
) t
JOIN mesa m ON m.id = t.mesa_id
GROUP BY m.numero, m.plazas
ORDER BY gasto_medio DESC, m.numero;

-- Mesas libres para 4 personas el 15 de enero a las 21:30,
-- contando con que se quedan dos horas
SELECT m.numero, m.plazas
FROM mesa m
WHERE m.plazas >= 4
  AND NOT EXISTS (
    SELECT 1 FROM reserva r
    WHERE r.mesa_id = m.id
      AND tstzrange(r.inicio, r.fin) && tstzrange('2027-01-15 21:30', '2027-01-15 23:30')
  )
ORDER BY m.plazas, m.numero;
