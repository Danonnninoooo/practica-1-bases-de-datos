\echo === Q26: ¿Cómo se acumulan los pagos por semana dentro de cada contrato? ===
SELECT id_contrato,num_semana,monto,SUM(monto) OVER (PARTITION BY id_contrato ORDER BY num_semana ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS acumulado FROM pago_semanal ORDER BY id_contrato,num_semana;
