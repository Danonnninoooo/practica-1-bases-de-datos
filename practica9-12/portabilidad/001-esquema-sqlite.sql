-- SQLite 3: adaptation of PostgreSQL DDL and migrations 001-003.
PRAGMA foreign_keys=ON;
CREATE TABLE cliente(
 cod_cliente INTEGER PRIMARY KEY, nombre TEXT NOT NULL, ap_paterno TEXT NOT NULL, ap_materno TEXT,
 curp TEXT NOT NULL UNIQUE CHECK(length(curp)=18 AND curp REGEXP '^[A-Z]{4}[0-9]{6}[HM][A-Z]{5}[A-Z0-9][0-9]$'),
 correo TEXT NOT NULL UNIQUE CHECK(correo REGEXP '^[^@\s]+@[^@\s]+\.[^@\s]+
 calle TEXT NOT NULL, colonia TEXT NOT NULL, cp TEXT NOT NULL CHECK(cp REGEXP '^[0-9]{5}$'),
 municipio TEXT NOT NULL, cuenta_banco TEXT CHECK(cuenta_banco IS NULL OR cuenta_banco REGEXP '^[0-9]{18}$')
);
CREATE TABLE cliente_telefono(
 cod_cliente INTEGER NOT NULL, telefono TEXT NOT NULL CHECK(telefono REGEXP '^[0-9]{10}$'),
 PRIMARY KEY(cod_cliente,telefono),
 FOREIGN KEY(cod_cliente) REFERENCES cliente(cod_cliente) ON DELETE CASCADE ON UPDATE CASCADE
);
CREATE TABLE modelo(
 id_modelo INTEGER PRIMARY KEY, marca TEXT NOT NULL, nombre TEXT NOT NULL,
 litros_motor NUMERIC CHECK(litros_motor BETWEEN 0.6 AND 7.0),
 UNIQUE(marca,nombre,litros_motor)
);
CREATE UNIQUE INDEX uq_modelo_sin_litros ON modelo(marca,nombre) WHERE litros_motor IS NULL;
CREATE TABLE vehiculo(
 vin TEXT NOT NULL PRIMARY KEY CHECK(vin REGEXP '^[A-HJ-NPR-Z0-9]{17}$'),
 color TEXT NOT NULL CHECK(length(trim(color))>0),
 anio INTEGER NOT NULL CHECK(anio BETWEEN 2000 AND 2100), id_modelo INTEGER NOT NULL,
 FOREIGN KEY(id_modelo) REFERENCES modelo(id_modelo) ON DELETE RESTRICT ON UPDATE CASCADE
);
CREATE TABLE empleado(
 cod_empleado INTEGER PRIMARY KEY, nombre TEXT NOT NULL, ap_paterno TEXT NOT NULL,
 fecha_ingreso TEXT NOT NULL DEFAULT CURRENT_DATE,
 tipo TEXT NOT NULL CHECK(tipo IN ('MECANICO','ADMINISTRATIVO')), UNIQUE(cod_empleado,tipo)
);
CREATE TABLE mecanico(
 cod_empleado INTEGER PRIMARY KEY, tipo TEXT NOT NULL DEFAULT 'MECANICO' CHECK(tipo='MECANICO'),
 especialidad TEXT NOT NULL, certificacion TEXT,
 FOREIGN KEY(cod_empleado,tipo) REFERENCES empleado(cod_empleado,tipo) ON DELETE CASCADE ON UPDATE CASCADE
);
CREATE TABLE administrativo(
 cod_empleado INTEGER PRIMARY KEY, tipo TEXT NOT NULL DEFAULT 'ADMINISTRATIVO' CHECK(tipo='ADMINISTRATIVO'),
 area TEXT NOT NULL, turno TEXT NOT NULL CHECK(turno IN ('MATUTINO','VESPERTINO')),
 FOREIGN KEY(cod_empleado,tipo) REFERENCES empleado(cod_empleado,tipo) ON DELETE CASCADE ON UPDATE CASCADE
);
CREATE TABLE contrato(
 id_contrato INTEGER PRIMARY KEY, cod_cliente INTEGER NOT NULL, vin TEXT NOT NULL,
 fecha_inicio TEXT NOT NULL DEFAULT CURRENT_DATE, pago_semanal NUMERIC NOT NULL CHECK(pago_semanal>0),
 estado TEXT NOT NULL DEFAULT 'VIGENTE' CHECK(estado IN ('VIGENTE','CERRADO')), fecha_cierre TEXT,
 CHECK(fecha_cierre IS NULL OR fecha_cierre>=fecha_inicio),
 CHECK((estado='CERRADO')=(fecha_cierre IS NOT NULL)),
 FOREIGN KEY(cod_cliente) REFERENCES cliente(cod_cliente) ON DELETE RESTRICT ON UPDATE CASCADE,
 FOREIGN KEY(vin) REFERENCES vehiculo(vin) ON DELETE RESTRICT ON UPDATE CASCADE
);
CREATE UNIQUE INDEX uq_contrato_vigente_cliente ON contrato(cod_cliente) WHERE estado='VIGENTE';
CREATE UNIQUE INDEX uq_contrato_vigente_vehiculo ON contrato(vin) WHERE estado='VIGENTE';
CREATE TABLE pago_semanal(
 id_contrato INTEGER NOT NULL, num_semana INTEGER NOT NULL CHECK(num_semana>0),
 monto NUMERIC NOT NULL CHECK(monto>0), fecha TEXT NOT NULL,
 PRIMARY KEY(id_contrato,num_semana),
 FOREIGN KEY(id_contrato) REFERENCES contrato(id_contrato) ON DELETE CASCADE ON UPDATE CASCADE
);
CREATE TABLE revision(
 folio INTEGER PRIMARY KEY, vin TEXT NOT NULL, cod_empleado INTEGER NOT NULL,
 fecha TEXT NOT NULL DEFAULT CURRENT_DATE, calificacion INTEGER NOT NULL CHECK(calificacion BETWEEN 1 AND 20),
 indicio_reparacion_externa INTEGER NOT NULL DEFAULT 0 CHECK(indicio_reparacion_externa IN (0,1)),
 observaciones TEXT, UNIQUE(vin,fecha), CHECK(NOT indicio_reparacion_externa OR observaciones IS NOT NULL),
 FOREIGN KEY(vin) REFERENCES vehiculo(vin) ON DELETE RESTRICT ON UPDATE CASCADE,
 FOREIGN KEY(cod_empleado) REFERENCES mecanico(cod_empleado) ON DELETE RESTRICT ON UPDATE CASCADE
);
CREATE INDEX ix_revision_vin_fecha ON revision(vin,fecha DESC);
CREATE TABLE inspeccion(
 folio INTEGER NOT NULL, tipo TEXT NOT NULL CHECK(tipo IN ('VISUAL','MECANICA','FUERZA')),
 resultado INTEGER NOT NULL CHECK(resultado BETWEEN 1 AND 20), detalle TEXT,
 PRIMARY KEY(folio,tipo),
 FOREIGN KEY(folio) REFERENCES revision(folio) ON DELETE CASCADE ON UPDATE CASCADE
);
CREATE TABLE refaccion(
 cod_refaccion INTEGER PRIMARY KEY, nombre TEXT NOT NULL UNIQUE, costo NUMERIC NOT NULL CHECK(costo>=0)
);
CREATE TABLE reparacion(
 cod_empleado INTEGER NOT NULL, vin TEXT NOT NULL, cod_refaccion INTEGER NOT NULL,
 fecha TEXT NOT NULL, cantidad INTEGER NOT NULL DEFAULT 1 CHECK(cantidad>0), costo NUMERIC NOT NULL CHECK(costo>=0),
 PRIMARY KEY(cod_empleado,vin,cod_refaccion,fecha),
 FOREIGN KEY(cod_empleado) REFERENCES mecanico(cod_empleado) ON DELETE RESTRICT ON UPDATE CASCADE,
 FOREIGN KEY(vin) REFERENCES vehiculo(vin) ON DELETE RESTRICT ON UPDATE CASCADE,
 FOREIGN KEY(cod_refaccion) REFERENCES refaccion(cod_refaccion) ON DELETE RESTRICT ON UPDATE CASCADE
);
CREATE VIEW v_vehiculo_condicion AS SELECT v.vin,(SELECT r.calificacion FROM revision r WHERE r.vin=v.vin ORDER BY r.fecha DESC LIMIT 1) AS condicion_actual FROM vehiculo v;
CREATE VIEW v_reporte_rentas AS SELECT c.id_contrato,c.estado,c.fecha_inicio,c.pago_semanal,v.vin,m.marca,m.nombre AS modelo,cl.cod_cliente FROM contrato c JOIN vehiculo v ON v.vin=c.vin JOIN modelo m ON m.id_modelo=v.id_modelo JOIN cliente cl ON cl.cod_cliente=c.cod_cliente;
CREATE VIEW v_cliente_publico AS SELECT cod_cliente,nombre,ap_paterno,ap_materno FROM cliente;
CREATE VIEW v_vehiculo_edicion AS SELECT vin,color,anio,id_modelo FROM vehiculo;
),
 calle TEXT NOT NULL, colonia TEXT NOT NULL, cp TEXT NOT NULL CHECK(cp REGEXP '^[0-9]{5}$'),
 municipio TEXT NOT NULL, cuenta_banco TEXT CHECK(cuenta_banco IS NULL OR cuenta_banco REGEXP '^[0-9]{18}$')
);
CREATE TABLE cliente_telefono(
 cod_cliente INTEGER NOT NULL, telefono TEXT NOT NULL CHECK(telefono REGEXP '^[0-9]{10}$'),
 PRIMARY KEY(cod_cliente,telefono),
 FOREIGN KEY(cod_cliente) REFERENCES cliente(cod_cliente) ON DELETE CASCADE ON UPDATE CASCADE
);
CREATE TABLE modelo(
 id_modelo INTEGER PRIMARY KEY, marca TEXT NOT NULL, nombre TEXT NOT NULL,
 litros_motor NUMERIC CHECK(litros_motor BETWEEN 0.6 AND 7.0),
 UNIQUE(marca,nombre,litros_motor)
);
CREATE UNIQUE INDEX uq_modelo_sin_litros ON modelo(marca,nombre) WHERE litros_motor IS NULL;
CREATE TABLE vehiculo(
 vin TEXT NOT NULL PRIMARY KEY CHECK(vin REGEXP '^[A-HJ-NPR-Z0-9]{17}$'),
 color TEXT NOT NULL CHECK(length(trim(color))>0),
 anio INTEGER NOT NULL CHECK(anio BETWEEN 2000 AND 2100), id_modelo INTEGER NOT NULL,
 FOREIGN KEY(id_modelo) REFERENCES modelo(id_modelo) ON DELETE RESTRICT ON UPDATE CASCADE
);
CREATE TABLE empleado(
 cod_empleado INTEGER PRIMARY KEY, nombre TEXT NOT NULL, ap_paterno TEXT NOT NULL,
 fecha_ingreso TEXT NOT NULL DEFAULT CURRENT_DATE,
 tipo TEXT NOT NULL CHECK(tipo IN ('MECANICO','ADMINISTRATIVO')), UNIQUE(cod_empleado,tipo)
);
CREATE TABLE mecanico(
 cod_empleado INTEGER PRIMARY KEY, tipo TEXT NOT NULL DEFAULT 'MECANICO' CHECK(tipo='MECANICO'),
 especialidad TEXT NOT NULL, certificacion TEXT,
 FOREIGN KEY(cod_empleado,tipo) REFERENCES empleado(cod_empleado,tipo) ON DELETE CASCADE ON UPDATE CASCADE
);
CREATE TABLE administrativo(
 cod_empleado INTEGER PRIMARY KEY, tipo TEXT NOT NULL DEFAULT 'ADMINISTRATIVO' CHECK(tipo='ADMINISTRATIVO'),
 area TEXT NOT NULL, turno TEXT NOT NULL CHECK(turno IN ('MATUTINO','VESPERTINO')),
 FOREIGN KEY(cod_empleado,tipo) REFERENCES empleado(cod_empleado,tipo) ON DELETE CASCADE ON UPDATE CASCADE
);
CREATE TABLE contrato(
 id_contrato INTEGER PRIMARY KEY, cod_cliente INTEGER NOT NULL, vin TEXT NOT NULL,
 fecha_inicio TEXT NOT NULL DEFAULT CURRENT_DATE, pago_semanal NUMERIC NOT NULL CHECK(pago_semanal>0),
 estado TEXT NOT NULL DEFAULT 'VIGENTE' CHECK(estado IN ('VIGENTE','CERRADO')), fecha_cierre TEXT,
 CHECK(fecha_cierre IS NULL OR fecha_cierre>=fecha_inicio),
 CHECK((estado='CERRADO')=(fecha_cierre IS NOT NULL)),
 FOREIGN KEY(cod_cliente) REFERENCES cliente(cod_cliente) ON DELETE RESTRICT ON UPDATE CASCADE,
 FOREIGN KEY(vin) REFERENCES vehiculo(vin) ON DELETE RESTRICT ON UPDATE CASCADE
);
CREATE UNIQUE INDEX uq_contrato_vigente_cliente ON contrato(cod_cliente) WHERE estado='VIGENTE';
CREATE UNIQUE INDEX uq_contrato_vigente_vehiculo ON contrato(vin) WHERE estado='VIGENTE';
CREATE TABLE pago_semanal(
 id_contrato INTEGER NOT NULL, num_semana INTEGER NOT NULL CHECK(num_semana>0),
 monto NUMERIC NOT NULL CHECK(monto>0), fecha TEXT NOT NULL,
 PRIMARY KEY(id_contrato,num_semana),
 FOREIGN KEY(id_contrato) REFERENCES contrato(id_contrato) ON DELETE CASCADE ON UPDATE CASCADE
);
CREATE TABLE revision(
 folio INTEGER PRIMARY KEY, vin TEXT NOT NULL, cod_empleado INTEGER NOT NULL,
 fecha TEXT NOT NULL DEFAULT CURRENT_DATE, calificacion INTEGER NOT NULL CHECK(calificacion BETWEEN 1 AND 20),
 indicio_reparacion_externa INTEGER NOT NULL DEFAULT 0 CHECK(indicio_reparacion_externa IN (0,1)),
 observaciones TEXT, UNIQUE(vin,fecha), CHECK(NOT indicio_reparacion_externa OR observaciones IS NOT NULL),
 FOREIGN KEY(vin) REFERENCES vehiculo(vin) ON DELETE RESTRICT ON UPDATE CASCADE,
 FOREIGN KEY(cod_empleado) REFERENCES mecanico(cod_empleado) ON DELETE RESTRICT ON UPDATE CASCADE
);
CREATE INDEX ix_revision_vin_fecha ON revision(vin,fecha DESC);
CREATE TABLE inspeccion(
 folio INTEGER NOT NULL, tipo TEXT NOT NULL CHECK(tipo IN ('VISUAL','MECANICA','FUERZA')),
 resultado INTEGER NOT NULL CHECK(resultado BETWEEN 1 AND 20), detalle TEXT,
 PRIMARY KEY(folio,tipo),
 FOREIGN KEY(folio) REFERENCES revision(folio) ON DELETE CASCADE ON UPDATE CASCADE
);
CREATE TABLE refaccion(
 cod_refaccion INTEGER PRIMARY KEY, nombre TEXT NOT NULL UNIQUE, costo NUMERIC NOT NULL CHECK(costo>=0)
);
CREATE TABLE reparacion(
 cod_empleado INTEGER NOT NULL, vin TEXT NOT NULL, cod_refaccion INTEGER NOT NULL,
 fecha TEXT NOT NULL, cantidad INTEGER NOT NULL DEFAULT 1 CHECK(cantidad>0), costo NUMERIC NOT NULL CHECK(costo>=0),
 PRIMARY KEY(cod_empleado,vin,cod_refaccion,fecha),
 FOREIGN KEY(cod_empleado) REFERENCES mecanico(cod_empleado) ON DELETE RESTRICT ON UPDATE CASCADE,
 FOREIGN KEY(vin) REFERENCES vehiculo(vin) ON DELETE RESTRICT ON UPDATE CASCADE,
 FOREIGN KEY(cod_refaccion) REFERENCES refaccion(cod_refaccion) ON DELETE RESTRICT ON UPDATE CASCADE
);
CREATE VIEW v_vehiculo_condicion AS SELECT v.vin,(SELECT r.calificacion FROM revision r WHERE r.vin=v.vin ORDER BY r.fecha DESC LIMIT 1) AS condicion_actual FROM vehiculo v;
CREATE VIEW v_reporte_rentas AS SELECT c.id_contrato,c.estado,c.fecha_inicio,c.pago_semanal,v.vin,m.marca,m.nombre AS modelo,cl.cod_cliente FROM contrato c JOIN vehiculo v ON v.vin=c.vin JOIN modelo m ON m.id_modelo=v.id_modelo JOIN cliente cl ON cl.cod_cliente=c.cod_cliente;
CREATE VIEW v_cliente_publico AS SELECT cod_cliente,nombre,ap_paterno,ap_materno FROM cliente;
CREATE VIEW v_vehiculo_edicion AS SELECT vin,color,anio,id_modelo FROM vehiculo;
