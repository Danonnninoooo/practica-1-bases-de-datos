SELECT current_database() AS base;
SELECT 'administrativo' AS tabla,count(*) AS filas FROM administrativo
UNION ALL SELECT 'cliente',count(*) FROM cliente
UNION ALL SELECT 'cliente_telefono',count(*) FROM cliente_telefono
UNION ALL SELECT 'contrato',count(*) FROM contrato
UNION ALL SELECT 'empleado',count(*) FROM empleado
UNION ALL SELECT 'inspeccion',count(*) FROM inspeccion
UNION ALL SELECT 'mecanico',count(*) FROM mecanico
UNION ALL SELECT 'modelo',count(*) FROM modelo
UNION ALL SELECT 'pago_semanal',count(*) FROM pago_semanal
UNION ALL SELECT 'refaccion',count(*) FROM refaccion
UNION ALL SELECT 'reparacion',count(*) FROM reparacion
UNION ALL SELECT 'revision',count(*) FROM revision
UNION ALL SELECT 'vehiculo',count(*) FROM vehiculo
ORDER BY tabla;
