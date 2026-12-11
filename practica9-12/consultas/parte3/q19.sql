\echo === Q19: ¿Qué refacciones cuestan más que todos los precios de refacciones menores a 200 pesos? ===
SELECT cod_refaccion,nombre,costo FROM refaccion WHERE costo>ALL (SELECT costo FROM refaccion WHERE costo<200) ORDER BY costo,cod_refaccion;
