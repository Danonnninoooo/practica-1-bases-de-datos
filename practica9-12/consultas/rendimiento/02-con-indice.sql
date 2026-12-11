ANALYZE vehiculo_rendimiento;
\echo === PLAN CON INDICE COMPUESTO ===
EXPLAIN (ANALYZE, BUFFERS) SELECT vin,anio,color FROM vehiculo_rendimiento WHERE anio BETWEEN 2020 AND 2022 AND color IN ('Blanco','Azul') ORDER BY anio,vin;
SELECT count(*) AS coincidencias FROM vehiculo_rendimiento WHERE anio BETWEEN 2020 AND 2022 AND color IN ('Blanco','Azul');
\echo === ESPACIO DEL INDICE ===
SELECT pg_relation_size('ix_rendimiento_color_anio') AS bytes_indice,pg_size_pretty(pg_relation_size('ix_rendimiento_color_anio')) AS tamano_indice;
\echo === CONSULTA QUE NO APROVECHA EL INDICE ===
EXPLAIN (ANALYZE, BUFFERS) SELECT vin,anio,color FROM vehiculo_rendimiento WHERE id_modelo=(SELECT min(id_modelo) FROM modelo);
\echo === INSERT MASIVO CON INDICE COMPUESTO (50000 FILAS) ===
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
SELECT count(*) AS filas_finales FROM vehiculo_rendimiento;
\echo === RENDIMIENTO COMPLETO ===
