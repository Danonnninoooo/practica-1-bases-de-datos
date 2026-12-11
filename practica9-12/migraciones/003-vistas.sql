-- 003-vistas.sql: tres vistas para el proyecto propio.
BEGIN;
CREATE VIEW v_reporte_rentas AS
SELECT c.id_contrato, c.estado, c.fecha_inicio, c.pago_semanal,
       v.vin, m.marca, m.nombre AS modelo, cl.cod_cliente
FROM contrato c JOIN vehiculo v ON v.vin=c.vin
JOIN modelo m ON m.id_modelo=v.id_modelo
JOIN cliente cl ON cl.cod_cliente=c.cod_cliente;

-- No expone CURP, correo, domicilio ni cuenta bancaria.
CREATE VIEW v_cliente_publico AS
SELECT cod_cliente, nombre, ap_paterno, ap_materno FROM cliente;
REVOKE SELECT ON cliente FROM rol_consulta_renta, usuario_consulta_renta, PUBLIC;
GRANT SELECT ON v_cliente_publico TO rol_consulta_renta;

-- Proyeccion y filtro de una sola tabla: actualizable automaticamente.
CREATE VIEW v_vehiculo_edicion AS
SELECT vin, color, anio, id_modelo FROM vehiculo;
GRANT SELECT ON v_reporte_rentas, v_vehiculo_edicion TO rol_consulta_renta;
GRANT SELECT, UPDATE ON v_vehiculo_edicion TO rol_app_renta;
COMMIT;
