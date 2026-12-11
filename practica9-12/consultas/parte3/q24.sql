\echo === Q24: ¿Qué contratos tienen pagos para todas las semanas 1 a 4? ===
SELECT c.id_contrato FROM contrato c WHERE NOT EXISTS (SELECT 1 FROM generate_series(1,4) AS s(semana) WHERE NOT EXISTS (SELECT 1 FROM pago_semanal p WHERE p.id_contrato=c.id_contrato AND p.num_semana=s.semana)) ORDER BY c.id_contrato;
