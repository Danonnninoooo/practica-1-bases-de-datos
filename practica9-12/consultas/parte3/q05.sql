\echo === Q05: ¿Qué modelos no tienen cilindrada registrada? ===
SELECT id_modelo,marca,nombre FROM modelo WHERE litros_motor IS NULL ORDER BY marca,nombre,id_modelo;
