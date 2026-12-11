\pset pager off
BEGIN READ ONLY;
\echo === TRC 01: ¿Qué VIN corresponden a vehículos blancos? ===
SELECT DISTINCT v.vin FROM vehiculo v WHERE v.color = 'Blanco' ORDER BY v.vin;

\echo === TRC 02: ¿Qué marcas distintas existen en el catálogo? ===
SELECT DISTINCT m.marca FROM modelo m ORDER BY m.marca;

\echo === TRC 03: ¿Qué VIN pertenecen a modelos Honda? ===
SELECT DISTINCT v.vin FROM vehiculo v WHERE EXISTS (SELECT 1 FROM modelo m WHERE m.id_modelo = v.id_modelo AND m.marca = 'Honda') ORDER BY v.vin;

\echo === TRC 04: ¿Qué contratos cerrados tienen un pago registrado en la semana 4? ===
SELECT DISTINCT c.id_contrato FROM contrato c WHERE c.estado = 'CERRADO' AND EXISTS (SELECT 1 FROM pago_semanal p WHERE p.id_contrato = c.id_contrato AND p.num_semana = 4) ORDER BY c.id_contrato;

\echo === TRC 05: ¿Qué contratos tienen pagos registrados en todas las semanas 1 a 4? ===
SELECT DISTINCT p.id_contrato FROM pago_semanal p WHERE NOT EXISTS (SELECT 1 FROM (VALUES (1),(2),(3),(4)) AS s(num_semana) WHERE NOT EXISTS (SELECT 1 FROM pago_semanal q WHERE q.id_contrato = p.id_contrato AND q.num_semana = s.num_semana)) ORDER BY p.id_contrato;

\echo === CONTROL DE EQUIVALENCIA SQL (diferencias esperadas: 0) ===
WITH a AS (SELECT v.vin FROM vehiculo v WHERE EXISTS (SELECT 1 FROM modelo m WHERE m.id_modelo=v.id_modelo AND m.marca='Honda')), b AS (SELECT v.vin FROM vehiculo v JOIN modelo m USING(id_modelo) WHERE m.marca='Honda'), d AS ((SELECT * FROM a EXCEPT SELECT * FROM b) UNION ALL (SELECT * FROM b EXCEPT SELECT * FROM a)) SELECT '03' AS consulta,COUNT(*) AS diferencias FROM d;
WITH a AS (SELECT c.id_contrato FROM contrato c WHERE c.estado='CERRADO' AND EXISTS (SELECT 1 FROM pago_semanal p WHERE p.id_contrato=c.id_contrato AND p.num_semana=4)), b AS (SELECT c.id_contrato FROM contrato c JOIN pago_semanal p USING(id_contrato) WHERE c.estado='CERRADO' AND p.num_semana=4), d AS ((SELECT * FROM a EXCEPT SELECT * FROM b) UNION ALL (SELECT * FROM b EXCEPT SELECT * FROM a)) SELECT '04' AS consulta,COUNT(*) AS diferencias FROM d;
WITH a AS (SELECT DISTINCT p.id_contrato FROM pago_semanal p WHERE NOT EXISTS (SELECT 1 FROM (VALUES (1),(2),(3),(4)) s(num_semana) WHERE NOT EXISTS (SELECT 1 FROM pago_semanal q WHERE q.id_contrato=p.id_contrato AND q.num_semana=s.num_semana))), b AS (SELECT id_contrato FROM pago_semanal WHERE num_semana BETWEEN 1 AND 4 GROUP BY id_contrato HAVING COUNT(DISTINCT num_semana)=4), d AS ((SELECT * FROM a EXCEPT SELECT * FROM b) UNION ALL (SELECT * FROM b EXCEPT SELECT * FROM a)) SELECT '05' AS consulta,COUNT(*) AS diferencias FROM d;
COMMIT;
