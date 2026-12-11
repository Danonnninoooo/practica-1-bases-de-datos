\echo === PREPARACION: 300000 VEHICULOS SINTETICOS ===
DROP INDEX IF EXISTS ix_rendimiento_color_anio;
TRUNCATE vehiculo_rendimiento;
INSERT INTO vehiculo_rendimiento(vin,color,anio,id_modelo)
SELECT 'BENCH' || lpad(g::text,12,'0'),
       CASE WHEN g%100=0 THEN 'Blanco' WHEN g%100=1 THEN 'Azul'
            WHEN g%2=0 THEN 'Gris' ELSE 'Negro' END,
       (2018+g%7)::smallint,
       ids.a[1+(g%cardinality(ids.a))]
FROM generate_series(1,300000) AS s(g)
CROSS JOIN (SELECT array_agg(id_modelo ORDER BY id_modelo) AS a FROM modelo) ids;
ANALYZE vehiculo_rendimiento;
SELECT count(*) AS filas,pg_size_pretty(pg_relation_size('vehiculo_rendimiento')) AS tamano_tabla FROM vehiculo_rendimiento;
SELECT count(*) AS coincidencias FROM vehiculo_rendimiento WHERE anio BETWEEN 2020 AND 2022 AND color IN ('Blanco','Azul');
\echo === PLAN SIN INDICE COMPUESTO ===
EXPLAIN (ANALYZE, BUFFERS) SELECT vin,anio,color FROM vehiculo_rendimiento WHERE anio BETWEEN 2020 AND 2022 AND color IN ('Blanco','Azul') ORDER BY anio,vin;
\echo === INSERT MASIVO SIN INDICE COMPUESTO (50000 FILAS) ===
BEGIN;
EXPLAIN (ANALYZE, BUFFERS) INSERT INTO vehiculo_rendimiento(vin,color,anio,id_modelo)
SELECT 'BENCH' || lpad(g::text,12,'0'),
       CASE WHEN g%100=0 THEN 'Blanco' WHEN g%100=1 THEN 'Azul'
            WHEN g%2=0 THEN 'Gris' ELSE 'Negro' END,
       (2018+g%7)::smallint,
       ids.a[1+(g%cardinality(ids.a))]
FROM generate_series(300001,350000) AS s(g)
CROSS JOIN (SELECT array_agg(id_modelo ORDER BY id_modelo) AS a FROM modelo) ids;
ROLLBACK;
VACUUM (ANALYZE) vehiculo_rendimiento;
\echo === CREAR INDICE COMPUESTO ===
