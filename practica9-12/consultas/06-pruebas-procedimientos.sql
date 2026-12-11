\pset pager off
DO $$ BEGIN IF current_database()<>'practica912_lab' THEN RAISE EXCEPTION 'Solo base de laboratorio'; END IF; END $$;
BEGIN;
\echo === P01 ANTES ===
SELECT (SELECT count(*) FROM contrato) AS contratos,(SELECT count(*) FROM pago_semanal) AS pagos;
CREATE TEMP TABLE p_antes ON COMMIT DROP AS SELECT (SELECT count(*) FROM contrato) AS contratos,(SELECT count(*) FROM pago_semanal) AS pagos;
\echo === P02 PERMISOS DE APLICACION ===
SET LOCAL ROLE usuario_app_renta;
SELECT current_user,has_table_privilege(current_user,'public.pago_semanal','INSERT') AS insert_directo,
 has_table_privilege(current_user,'public.pago_semanal','UPDATE') AS update_directo,
 has_table_privilege(current_user,'public.pago_semanal','DELETE') AS delete_directo,
 has_function_privilege(current_user,'public.registrar_renta(integer,integer,text,date,numeric,date)','EXECUTE') AS execute_registrar;
DO $$ BEGIN
 IF has_table_privilege(current_user,'public.pago_semanal','INSERT') OR has_table_privilege(current_user,'public.pago_semanal','UPDATE') OR has_table_privilege(current_user,'public.pago_semanal','DELETE') THEN RAISE EXCEPTION 'FALLO permisos'; END IF;
 BEGIN
 INSERT INTO pago_semanal(id_contrato,num_semana,monto,fecha) VALUES(920001,5,2300,DATE '2025-06-01');
 RAISE EXCEPTION 'FALLO: escritura directa permitida';
 EXCEPTION WHEN insufficient_privilege THEN RAISE NOTICE 'RECHAZO DIRECTO ESPERADO: % | %',SQLSTATE,SQLERRM; END;
END $$;
\echo === P03 LLAMADA EXITOSA: CONTRATO Y PRIMER PAGO ===
CALL registrar_renta(990001,900005,'TEST0000000000005',DATE '2026-01-01',2300,DATE '2026-01-01');
SELECT id_contrato,estado,pagos_registrados FROM contrato WHERE id_contrato=990001;
SELECT id_contrato,num_semana,monto,fecha FROM pago_semanal WHERE id_contrato=990001;
RESET ROLE;
SELECT (SELECT count(*) FROM contrato) AS contratos,(SELECT count(*) FROM pago_semanal) AS pagos;
DO $$ BEGIN
 IF (SELECT count(*) FROM contrato)<>(SELECT contratos+1 FROM p_antes) OR (SELECT count(*) FROM pago_semanal)<>(SELECT pagos+1 FROM p_antes)
 OR NOT EXISTS(SELECT 1 FROM contrato WHERE id_contrato=990001 AND pagos_registrados=1 AND estado='VIGENTE')
 OR NOT EXISTS(SELECT 1 FROM pago_semanal WHERE id_contrato=990001 AND num_semana=1 AND monto=2300) THEN RAISE EXCEPTION 'FALLO alta'; END IF;
END $$;
\echo === P04 LLAMADA RECHAZADA: FECHA INVALIDA, SIN CONTRATO HUERFANO ===
SET LOCAL ROLE usuario_app_renta;
DO $$ BEGIN
 BEGIN
 CALL registrar_renta(990002,900010,'TEST0000000000010',DATE '2026-01-01',2300,DATE '2025-12-31');
 RAISE EXCEPTION 'FALLO: llamada invalida aceptada';
 EXCEPTION WHEN check_violation THEN
 IF SQLERRM<>'La fecha del pago es anterior al inicio del contrato' THEN RAISE; END IF;
 RAISE NOTICE 'RECHAZO ESPERADO: % | %',SQLSTATE,SQLERRM;
 END;
END $$;
RESET ROLE;
SELECT (SELECT count(*) FROM contrato) AS contratos,(SELECT count(*) FROM pago_semanal) AS pagos,
 (SELECT count(*) FROM contrato WHERE id_contrato=990002) AS contrato_invalido;
DO $$ BEGIN
 IF EXISTS(SELECT 1 FROM contrato WHERE id_contrato=990002) OR (SELECT count(*) FROM contrato)<>(SELECT contratos+1 FROM p_antes) OR (SELECT count(*) FROM pago_semanal)<>(SELECT pagos+1 FROM p_antes) THEN RAISE EXCEPTION 'FALLO atomicidad'; END IF;
END $$;
\echo === P05 CERRAR CONTRATO: RECHAZO Y EXITO ===
SET LOCAL ROLE usuario_app_renta;
DO $$ BEGIN
 BEGIN
 CALL cerrar_renta(990001,DATE '2025-12-31');
 RAISE EXCEPTION 'FALLO: cierre invalido aceptado';
 EXCEPTION WHEN invalid_parameter_value THEN
 IF SQLERRM<>'Fecha de cierre invalida o anterior a un pago' THEN RAISE; END IF;
 RAISE NOTICE 'RECHAZO CIERRE ESPERADO: % | %',SQLSTATE,SQLERRM;
 END;
END $$;
SELECT id_contrato,estado,fecha_cierre FROM contrato WHERE id_contrato=990001;
CALL cerrar_renta(990001,DATE '2026-01-08');
SELECT id_contrato,estado,fecha_cierre,pagos_registrados FROM contrato WHERE id_contrato=990001;
RESET ROLE;
DO $$ BEGIN IF NOT EXISTS(SELECT 1 FROM contrato WHERE id_contrato=990001 AND estado='CERRADO' AND fecha_cierre=DATE '2026-01-08' AND pagos_registrados=1) THEN RAISE EXCEPTION 'FALLO cierre'; END IF; END $$;
SELECT (SELECT count(*) FROM contrato) AS contratos,(SELECT count(*) FROM pago_semanal) AS pagos;
ROLLBACK;
SELECT (SELECT count(*) FROM contrato) AS contratos_finales,(SELECT count(*) FROM pago_semanal) AS pagos_finales;
\echo === PROCEDIMIENTOS Y PERMISOS COMPROBADOS ===
