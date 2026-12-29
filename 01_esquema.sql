-- Hace falta para mezclar "=" y "&&" en la restricción de las reservas
CREATE EXTENSION IF NOT EXISTS btree_gist;

CREATE TABLE mesa (
  id     int GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  numero int NOT NULL UNIQUE,
  plazas int NOT NULL CHECK (plazas > 0)
);

CREATE TABLE producto (
  id        int GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  nombre    text NOT NULL UNIQUE,
  categoria text NOT NULL CHECK (categoria IN ('entrante', 'principal', 'postre', 'bebida')),
  precio    numeric(8,2) NOT NULL CHECK (precio >= 0)
);

-- cerrado_en a NULL = la mesa todavía no ha pagado
CREATE TABLE pedido (
  id         int GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  mesa_id    int NOT NULL REFERENCES mesa(id),
  abierto_en timestamptz NOT NULL DEFAULT now(),
  cerrado_en timestamptz,
  CHECK (cerrado_en >= abierto_en)
);

-- Una mesa no puede tener dos cuentas abiertas
CREATE UNIQUE INDEX un_pedido_abierto_por_mesa
  ON pedido (mesa_id) WHERE cerrado_en IS NULL;

CREATE TABLE linea_pedido (
  pedido_id       int NOT NULL REFERENCES pedido(id) ON DELETE CASCADE,
  producto_id     int NOT NULL REFERENCES producto(id),
  cantidad        int NOT NULL CHECK (cantidad > 0),
  precio_unitario numeric(8,2) NOT NULL,
  PRIMARY KEY (pedido_id, producto_id)
);

CREATE TABLE reserva (
  id       int GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  mesa_id  int NOT NULL REFERENCES mesa(id),
  nombre   text NOT NULL,
  personas int NOT NULL CHECK (personas > 0),
  inicio   timestamptz NOT NULL,
  fin      timestamptz NOT NULL,
  CHECK (fin > inicio),
  -- La misma mesa no admite dos reservas que se pisen
  EXCLUDE USING gist (mesa_id WITH =, tstzrange(inicio, fin) WITH &&)
);
