\echo === Q17: ¿Qué contratos tienen pagos por encima del monto promedio de todos los pagos? ===
SELECT DISTINCT id_contrato FROM pago_semanal WHERE monto>(SELECT AVG(monto) FROM pago_semanal) ORDER BY id_contrato;
