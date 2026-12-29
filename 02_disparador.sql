SET client_encoding TO 'UTF8';

CREATE FUNCTION preparar_linea() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
  IF EXISTS (SELECT 1 FROM pedido
             WHERE id = NEW.pedido_id AND cerrado_en IS NOT NULL) THEN
    RAISE EXCEPTION 'El pedido % ya está cerrado', NEW.pedido_id;
  END IF;

  -- El precio se copia solo al crear la línea. Si luego se cambia la
  -- cantidad, se queda el precio que tenía.
  IF TG_OP = 'INSERT' THEN
    SELECT precio INTO NEW.precio_unitario
    FROM producto WHERE id = NEW.producto_id;
  END IF;

  RETURN NEW;
END;
$$;

-- También en UPDATE: pedir otro café es subir la cantidad de una línea que
-- ya existe, y eso tampoco se puede hacer con la cuenta cobrada
CREATE TRIGGER antes_de_guardar_linea
BEFORE INSERT OR UPDATE ON linea_pedido
FOR EACH ROW EXECUTE FUNCTION preparar_linea();
