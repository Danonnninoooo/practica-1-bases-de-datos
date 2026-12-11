\echo === Q16: ¿Qué vehículos no tienen contrato vigente? ===
SELECT vin FROM vehiculo EXCEPT SELECT vin FROM contrato WHERE estado='VIGENTE' ORDER BY vin;
