\echo === Q20: ¿Cuál es el promedio del total pagado por contrato? ===
SELECT ROUND(AVG(t.total),2) AS promedio_por_contrato FROM (SELECT id_contrato,SUM(monto) AS total FROM pago_semanal GROUP BY id_contrato) t;
