\echo === Q23: ¿Qué vehículos carecen de una revisión registrada? ===
SELECT v.vin FROM vehiculo v WHERE NOT EXISTS (SELECT 1 FROM revision r WHERE r.vin=v.vin) ORDER BY v.vin;
