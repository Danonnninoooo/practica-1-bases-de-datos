\echo === Q13: ¿Qué pares de vehículos comparten modelo y color? ===
SELECT a.vin AS vin_a,b.vin AS vin_b,a.id_modelo,a.color FROM vehiculo a JOIN vehiculo b ON a.id_modelo=b.id_modelo AND a.color=b.color AND a.vin<b.vin ORDER BY a.vin,b.vin;
