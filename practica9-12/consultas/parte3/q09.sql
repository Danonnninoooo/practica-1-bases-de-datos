\echo === Q09: ¿Qué contratos tienen al menos 9000 pesos registrados en pagos? ===
SELECT id_contrato,SUM(monto) AS total FROM pago_semanal GROUP BY id_contrato HAVING SUM(monto)>=9000 ORDER BY id_contrato;
