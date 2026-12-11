\echo === Q22: ¿Qué vehículos tienen indicios de reparación externa en alguna revisión? ===
SELECT v.vin FROM vehiculo v WHERE EXISTS (SELECT 1 FROM revision r WHERE r.vin=v.vin AND r.indicio_reparacion_externa) ORDER BY v.vin;
