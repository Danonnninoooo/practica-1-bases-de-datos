\echo === Q12: ¿Qué vehículos tienen o no contrato vigente? ===
SELECT v.vin,c.id_contrato AS contrato_vigente FROM vehiculo v LEFT JOIN contrato c ON c.vin=v.vin AND c.estado='VIGENTE' ORDER BY v.vin;
