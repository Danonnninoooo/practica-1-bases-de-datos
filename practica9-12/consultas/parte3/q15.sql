\echo === Q15: ¿Qué vehículos tienen revisión o reparación registrada? ===
SELECT vin FROM revision UNION SELECT vin FROM reparacion ORDER BY vin;
