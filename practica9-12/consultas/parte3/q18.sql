\echo === Q18: ¿Qué vehículos pertenecen a modelos Honda o Toyota? ===
SELECT vin,id_modelo FROM vehiculo WHERE id_modelo IN (SELECT id_modelo FROM modelo WHERE marca IN ('Honda','Toyota')) ORDER BY vin;
