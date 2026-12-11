-- 006: indice compuesto para el filtro de Q04.
CREATE INDEX IF NOT EXISTS ix_rendimiento_color_anio ON vehiculo_rendimiento (color,anio);
