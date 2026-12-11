\echo === Q25: ¿Cuánto se ha pagado por marca de vehículo? ===
WITH totales AS (SELECT id_contrato,SUM(monto) AS total FROM pago_semanal GROUP BY id_contrato) SELECT m.marca,SUM(t.total) AS cobrado FROM totales t JOIN contrato c USING(id_contrato) JOIN vehiculo v USING(vin) JOIN modelo m USING(id_modelo) GROUP BY m.marca ORDER BY cobrado DESC,m.marca;
