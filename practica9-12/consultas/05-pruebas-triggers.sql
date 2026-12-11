\pset pager off
DO $$ BEGIN IF current_database()<>'practica912_lab' THEN RAISE EXCEPTION 'Solo base de laboratorio'; END IF; END $$;
BEGIN;
\echo === T01 BEFORE: RECHAZO DE PAGO ANTERIOR AL CONTRATO ===
DO $$ BEGIN
 BEGIN
  INSERT INTO pago_semanal(id_contrato,num_semana,monto,fecha)
  SELECT id_contrato,5,pago_semanal,fecha_inicio-1 FROM contrato WHERE id_contrato=920001;
  RAISE EXCEPTION 'FALLO: se admitio pago invalido';
 EXCEPTION WHEN check_violation THEN
  IF SQLERRM <> 'La fecha del pago es anterior al inicio del contrato' THEN RAISE; END IF;
  RAISE NOTICE 'RECHAZO ESPERADO: % | %',SQLSTATE,SQLERRM;
 END;
 IF EXISTS(SELECT 1 FROM pago_semanal WHERE id_contrato=920001 AND num_semana=5) THEN RAISE EXCEPTION 'Pago invalido persistio'; END IF;
END $$;
\echo === T02 AFTER: AUDITORIA DE CAMBIO REAL Y NO-OP ===
CREATE TEMP TABLE auditoria_antes ON COMMIT DROP AS SELECT count(*) AS n FROM auditoria_color;
SET LOCAL ROLE usuario_app_renta;
UPDATE vehiculo SET color='Verde' WHERE vin='TEST0000000000001' AND color='Gris';
UPDATE vehiculo SET color=color WHERE vin='TEST0000000000001';
RESET ROLE;
SELECT vin,color_anterior,color_nuevo,usuario_sesion,rol_efectivo,cambiado_en FROM auditoria_color ORDER BY id DESC LIMIT 1;
SELECT count(*)-(SELECT n FROM auditoria_antes) AS nuevas_auditorias FROM auditoria_color;
DO $$ BEGIN
 IF (SELECT count(*) FROM auditoria_color)-(SELECT n FROM auditoria_antes)<>1 OR NOT EXISTS
 (SELECT 1 FROM auditoria_color WHERE vin='TEST0000000000001' AND color_anterior='Gris' AND color_nuevo='Verde' AND rol_efectivo='usuario_app_renta')
 THEN RAISE EXCEPTION 'FALLO auditoria'; END IF;
END $$;
\echo === T03 DERIVADO: ANTES / ALTA VALIDA / CAMBIO DE CONTRATO / BAJA ===
CREATE TEMP VIEW control_pagos AS SELECT c.id_contrato,c.pagos_registrados, count(p.id_contrato) AS real
FROM contrato c LEFT JOIN pago_semanal p USING(id_contrato) GROUP BY c.id_contrato,c.pagos_registrados;
CREATE FUNCTION pg_temp.verificar_pagos() RETURNS void LANGUAGE plpgsql AS $$
BEGIN
 IF EXISTS(SELECT 1 FROM control_pagos WHERE pagos_registrados<>real) THEN RAISE EXCEPTION 'Contador descuadrado'; END IF;
END $$;
SELECT 'ANTES' AS etapa,* FROM control_pagos WHERE id_contrato IN (920001,920002) ORDER BY id_contrato;
SELECT pg_temp.verificar_pagos();
INSERT INTO pago_semanal(id_contrato,num_semana,monto,fecha)
SELECT id_contrato,5,pago_semanal,fecha_inicio+28 FROM contrato WHERE id_contrato=920001;
SELECT 'ALTA VALIDA' AS etapa,* FROM control_pagos WHERE id_contrato IN (920001,920002) ORDER BY id_contrato;
SELECT pg_temp.verificar_pagos();
UPDATE pago_semanal SET monto=monto+1 WHERE id_contrato=920001 AND num_semana=5;
SELECT 'CAMBIO MONTO (NO CAMBIA CONTEO)' AS etapa,* FROM control_pagos WHERE id_contrato IN (920001,920002) ORDER BY id_contrato;
SELECT pg_temp.verificar_pagos();
UPDATE pago_semanal SET id_contrato=920002 WHERE id_contrato=920001 AND num_semana=5;
SELECT 'TRASLADO' AS etapa,* FROM control_pagos WHERE id_contrato IN (920001,920002) ORDER BY id_contrato;
SELECT pg_temp.verificar_pagos();
DELETE FROM pago_semanal WHERE id_contrato=920002 AND num_semana=5;
SELECT 'BAJA' AS etapa,* FROM control_pagos WHERE id_contrato IN (920001,920002) ORDER BY id_contrato;
SELECT pg_temp.verificar_pagos();
SELECT count(*) AS contratos_descuadrados FROM control_pagos WHERE pagos_registrados<>real;
ROLLBACK;
SELECT vin,color FROM vehiculo WHERE vin='TEST0000000000001';
SELECT count(*) AS auditorias_persistentes FROM auditoria_color;
\echo === TRES TRIGGERS COMPROBADOS ===
