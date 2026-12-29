SET timezone TO 'Europe/Madrid';

DROP INDEX IF EXISTS pedido_abierto_en;

-- Pedidos de un día, sin índice
EXPLAIN ANALYZE
SELECT * FROM pedido
WHERE abierto_en >= '2026-06-01' AND abierto_en < '2026-06-02';

CREATE INDEX pedido_abierto_en ON pedido (abierto_en);

-- La misma consulta, con índice
EXPLAIN ANALYZE
SELECT * FROM pedido
WHERE abierto_en >= '2026-06-01' AND abierto_en < '2026-06-02';
