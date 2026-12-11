\echo === Q11: ¿Qué marca y modelo corresponde a cada VIN? ===
SELECT v.vin,m.marca,m.nombre FROM vehiculo v INNER JOIN modelo m USING(id_modelo) ORDER BY v.vin;
