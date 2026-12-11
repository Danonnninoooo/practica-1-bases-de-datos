\echo === Q04: ¿Qué vehículos de 2020 a 2022 son blancos o azules? ===
SELECT vin,anio,color FROM vehiculo WHERE anio BETWEEN 2020 AND 2022 AND color IN ('Blanco','Azul') ORDER BY anio,vin;
