\pset pager off
BEGIN READ ONLY;
\echo === TRC 05 alternativa: marcas sin Aveo ===
SELECT DISTINCT a.marca FROM modelo a WHERE NOT EXISTS (SELECT 1 FROM modelo m WHERE m.marca = a.marca AND m.nombre = 'Aveo') ORDER BY a.marca;
WITH a AS (SELECT DISTINCT a.marca FROM modelo a WHERE NOT EXISTS (SELECT 1 FROM modelo m WHERE m.marca=a.marca AND m.nombre='Aveo')), b AS (SELECT marca FROM modelo EXCEPT SELECT marca FROM modelo WHERE nombre='Aveo'), d AS ((SELECT * FROM a EXCEPT SELECT * FROM b) UNION ALL (SELECT * FROM b EXCEPT SELECT * FROM a)) SELECT COUNT(*) AS diferencias FROM d;
COMMIT;
