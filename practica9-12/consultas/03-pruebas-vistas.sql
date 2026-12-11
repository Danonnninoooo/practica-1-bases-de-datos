\pset pager off
DO $$ BEGIN IF current_database() <> 'practica912_lab' THEN RAISE EXCEPTION 'Solo ejecutar en practica912_lab'; END IF; END $$;
BEGIN;
\echo === VISTA DE REPORTE ===
SELECT * FROM v_reporte_rentas ORDER BY id_contrato LIMIT 5;
\echo === VISTA DE SEGURIDAD ===
SET LOCAL ROLE usuario_consulta_renta;
SELECT current_user, has_table_privilege(current_user,'public.cliente','SELECT') AS puede_leer_tabla,
       has_table_privilege(current_user,'public.v_cliente_publico','SELECT') AS puede_leer_vista;
SELECT * FROM v_cliente_publico ORDER BY cod_cliente LIMIT 3;
DO $$ BEGIN
  BEGIN
    PERFORM curp FROM cliente LIMIT 1;
    RAISE EXCEPTION 'FALLO: el rol pudo leer la tabla';
  EXCEPTION WHEN insufficient_privilege THEN
    RAISE NOTICE 'RECHAZO ESPERADO: % | %',SQLSTATE,SQLERRM;
  END;
END $$;
RESET ROLE;
\echo === VISTA ACTUALIZABLE ===
SELECT table_name,is_updatable FROM information_schema.views
WHERE table_schema='public' AND table_name IN ('v_reporte_rentas','v_cliente_publico','v_vehiculo_edicion') ORDER BY table_name;
SELECT vin,color FROM vehiculo WHERE vin='TEST0000000000001';
UPDATE v_vehiculo_edicion SET color='Verde' WHERE vin='TEST0000000000001' RETURNING vin,color;
SELECT vin,color FROM vehiculo WHERE vin='TEST0000000000001';
ROLLBACK;
SELECT vin,color FROM vehiculo WHERE vin='TEST0000000000001';
\echo === FIN: CAMBIOS DE PRUEBA REVERTIDOS ===
