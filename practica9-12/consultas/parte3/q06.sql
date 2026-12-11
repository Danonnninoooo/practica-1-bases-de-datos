\echo === Q06: ¿Cuánto se cobró y cuál fue el pago promedio, mínimo y máximo? ===
SELECT COUNT(*) AS pagos,SUM(monto) AS total,ROUND(AVG(monto),2) AS promedio,MIN(monto) AS minimo,MAX(monto) AS maximo FROM pago_semanal;
