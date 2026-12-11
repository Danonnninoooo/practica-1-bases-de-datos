\echo === Q14: ¿Qué contrato, cliente y modelo corresponden a cada renta? ===
SELECT c.id_contrato,cl.cod_cliente,v.vin,m.marca,m.nombre FROM contrato c JOIN cliente cl USING(cod_cliente) JOIN vehiculo v USING(vin) JOIN modelo m USING(id_modelo) ORDER BY c.id_contrato;
