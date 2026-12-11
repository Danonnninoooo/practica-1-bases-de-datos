BEGIN;
-- Operacion atomica: alta de contrato y primer pago.
CREATE PROCEDURE public.registrar_renta(
 p_id integer, p_cliente integer, p_vin text, p_inicio date,
 p_tarifa numeric, p_fecha_pago date)
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
 IF p_id IS NULL OR p_id<=0 OR p_cliente IS NULL OR p_vin IS NULL OR length(p_vin)<>17
 OR p_inicio IS NULL OR p_fecha_pago IS NULL OR p_tarifa IS NULL OR p_tarifa<=0
 OR p_tarifa>999999.99 OR p_tarifa<>round(p_tarifa,2) THEN
  RAISE EXCEPTION USING ERRCODE='22023', MESSAGE='Datos de renta invalidos: revise identificadores, fechas y tarifa positiva de dos decimales';
 END IF;
 IF NOT EXISTS (SELECT 1 FROM public.cliente WHERE cod_cliente=p_cliente) THEN
  RAISE EXCEPTION USING ERRCODE='23503', MESSAGE='Cliente inexistente';
 END IF;
 IF NOT EXISTS (SELECT 1 FROM public.vehiculo WHERE vin=p_vin::char(17)) THEN
  RAISE EXCEPTION USING ERRCODE='23503', MESSAGE='Vehiculo inexistente';
 END IF;
 IF EXISTS(SELECT 1 FROM public.contrato WHERE estado='VIGENTE' AND (cod_cliente=p_cliente OR vin=p_vin::char(17))) THEN
  RAISE EXCEPTION USING ERRCODE='23505', MESSAGE='Cliente o vehiculo con contrato vigente';
 END IF;
 INSERT INTO public.contrato(id_contrato,cod_cliente,vin,fecha_inicio,pago_semanal,estado)
 VALUES(p_id,p_cliente,p_vin::char(17),p_inicio,p_tarifa,'VIGENTE');
 -- El trigger BEFORE valida la fecha; si falla, se deshace tambien el INSERT anterior.
 INSERT INTO public.pago_semanal(id_contrato,num_semana,monto,fecha)
 VALUES(p_id,1,p_tarifa,p_fecha_pago);
END $$;

CREATE PROCEDURE public.cerrar_renta(p_id integer,p_cierre date)
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE c public.contrato%ROWTYPE;
BEGIN
 SELECT * INTO c FROM public.contrato WHERE id_contrato=p_id FOR UPDATE;
 IF NOT FOUND THEN RAISE EXCEPTION USING ERRCODE='22023', MESSAGE='Contrato inexistente'; END IF;
 IF c.estado<>'VIGENTE' THEN RAISE EXCEPTION USING ERRCODE='22023', MESSAGE='El contrato no esta vigente'; END IF;
 IF p_cierre IS NULL OR p_cierre<c.fecha_inicio OR EXISTS(
 SELECT 1 FROM public.pago_semanal WHERE id_contrato=p_id AND fecha>p_cierre
 UNION ALL SELECT 1 FROM public.pago_semanal_historico WHERE id_contrato=p_id AND fecha>p_cierre)
 THEN RAISE EXCEPTION USING ERRCODE='22023', MESSAGE='Fecha de cierre invalida o anterior a un pago'; END IF;
 UPDATE public.contrato SET estado='CERRADO',fecha_cierre=p_cierre WHERE id_contrato=p_id;
END $$;

REVOKE ALL ON PROCEDURE public.registrar_renta(integer,integer,text,date,numeric,date) FROM PUBLIC;
REVOKE ALL ON PROCEDURE public.cerrar_renta(integer,date) FROM PUBLIC;
GRANT EXECUTE ON PROCEDURE public.registrar_renta(integer,integer,text,date,numeric,date),
 public.cerrar_renta(integer,date) TO rol_app_renta,rol_admin_renta;
-- El usuario app conserva lectura pero no escribe directamente pagos.
REVOKE INSERT,UPDATE,DELETE,TRUNCATE ON public.pago_semanal FROM PUBLIC,rol_app_renta,usuario_app_renta;
-- Evitar cambios indirectos a pagos por CASCADE desde contrato.
REVOKE DELETE ON public.contrato FROM rol_app_renta,usuario_app_renta;
REVOKE UPDATE(id_contrato) ON public.contrato FROM rol_app_renta,usuario_app_renta;
COMMIT;
