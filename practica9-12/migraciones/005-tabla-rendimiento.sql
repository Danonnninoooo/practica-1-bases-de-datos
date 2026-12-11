-- 005: tabla auxiliar para medir rendimiento, no inventario de produccion.
CREATE TABLE IF NOT EXISTS vehiculo_rendimiento (
    vin CHAR(17) PRIMARY KEY,
    color VARCHAR(20) NOT NULL,
    anio SMALLINT NOT NULL CHECK (anio BETWEEN 2000 AND 2100),
    id_modelo INTEGER NOT NULL REFERENCES modelo(id_modelo)
);
