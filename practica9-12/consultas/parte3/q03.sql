\echo === Q03: ¿Qué modelos Chevrolet comienzan con la letra C? ===
SELECT id_modelo,marca,nombre FROM modelo WHERE marca='Chevrolet' AND nombre LIKE 'C%' ORDER BY nombre,id_modelo;
