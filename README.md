# Base de datos de un restaurante

Base de datos en PostgreSQL para llevar las mesas, las reservas y los pedidos de un restaurante. La idea es que los errores típicos del día a día (dos reservas a la misma hora, dos cuentas abiertas en una mesa, añadir platos a una cuenta ya cobrada) los pare la propia base de datos y no dependan de que la aplicación se acuerde de comprobarlos.

```mermaid
erDiagram
    mesa ||--o{ pedido : tiene
    mesa ||--o{ reserva : tiene
    pedido ||--o{ linea_pedido : lleva
    producto ||--o{ linea_pedido : aparece_en

    mesa {
        int id PK
        int numero
        int plazas
    }
    producto {
        int id PK
        text nombre
        text categoria
        numeric precio
    }
    pedido {
        int id PK
        int mesa_id FK
        timestamptz abierto_en
        timestamptz cerrado_en
    }
    linea_pedido {
        int pedido_id PK, FK
        int producto_id PK, FK
        int cantidad
        numeric precio_unitario
    }
    reserva {
        int id PK
        int mesa_id FK
        text nombre
        int personas
        timestamptz inicio
        timestamptz fin
    }
```

## Cómo ponerlo en marcha

Hace falta PostgreSQL (probado con la versión 16). Desde la carpeta del repositorio:

```
createdb -U postgres restaurante
psql -U postgres -d restaurante -f 01_esquema.sql
psql -U postgres -d restaurante -f 02_disparador.sql
psql -U postgres -d restaurante -f 03_datos.sql
```

También se puede hacer desde pgAdmin: crear la base de datos `restaurante` y ejecutar los tres archivos en ese orden.

Los datos son ficticios: 100.000 pedidos generados con una fórmula, así que las cifras de ventas no significan nada. Sirven para tener volumen y poder medir.

| Archivo | Qué tiene |
| --- | --- |
| `01_esquema.sql` | Tablas y restricciones |
| `02_disparador.sql` | Disparador que protege los pedidos cerrados y copia el precio |
| `03_datos.sql` | Datos de prueba |
| `04_pruebas.sql` | Intentos de meter datos malos |
| `05_consultas.sql` | Consultas de negocio |
| `06_rendimiento.sql` | La misma consulta con y sin índice |

## Qué pasa si intentas romperla

Abrir una segunda cuenta en la misma mesa:

```
ERROR:  duplicate key value violates unique constraint "un_pedido_abierto_por_mesa"
DETAIL:  Key (mesa_id)=(1) already exists.
```

Añadir un plato a un pedido cobrado, o subir la cantidad de uno que ya estaba:

```
ERROR:  El pedido 1 ya está cerrado
```

Reservar la mesa 1 de 22:00 a 23:30 cuando ya está cogida de 21:00 a 23:00:

```
ERROR:  conflicting key value violates exclusion constraint "reserva_mesa_id_tstzrange_excl"
```

Una reserva que empieza a las 23:00 en punto sí entra, porque el rango no incluye la hora de fin.

## Consultas

En `05_consultas.sql` están los dos productos que más ingresan de cada categoría, los ingresos por mes, el gasto medio por pedido en cada mesa y las mesas libres para cuatro personas en una fecha y hora.

## Rendimiento

Buscar los pedidos de un día entre los 100.000:

| | Plan | Tiempo |
| --- | --- | --- |
| Sin índice | `Seq Scan` | 5,6 ms |
| Con índice en `abierto_en` | `Index Scan` | 0,08 ms |

Sin índice, PostgreSQL lee la tabla entera y descarta 99.712 filas para quedarse con 288. Con el índice va directo a ellas. A cambio, el índice ocupa espacio y hay que actualizarlo con cada pedido nuevo. Los tiempos cambian según el ordenador.

## Decisiones

**El precio se guarda en la línea del pedido, aunque ya esté en el producto.** Si mañana sube la hamburguesa, las cuentas antiguas tienen que seguir igual.

**Las reservas solapadas se evitan con una restricción `EXCLUDE`.** Comprobarlo antes con un `SELECT` falla si dos personas reservan a la vez, porque las dos ven la mesa libre. Con la restricción, la segunda recibe un error.

## Qué mejoraría

- Comprobar que el número de personas de una reserva cabe en la mesa.
- Impedir también que se borren líneas de un pedido cerrado. Ahora solo se controla al añadir y al modificar.
- Guardar el historial de precios de cada producto.
