BEGIN;
-- Regla de negocio: al registrar o cambiar un pago, su fecha no puede preceder al contrato.
CREATE FUNCTION public.fn_validar_fecha_pago() RETURNS trigger
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE inicio date;
BEGIN
 SELECT fecha_inicio INTO inicio FROM public.contrato WHERE id_contrato=NEW.id_contrato FOR SHARE;
 IF FOUND AND NEW.fecha<inicio THEN
   RAISE EXCEPTION USING ERRCODE='23514', MESSAGE='La fecha del pago es anterior al inicio del contrato';
 END IF;
 RETURN NEW;
END $$;
CREATE TRIGGER trg_validar_fecha_pago
BEFORE INSERT OR UPDATE OF fecha,id_contrato ON public.pago_semanal
FOR EACH ROW EXECUTE FUNCTION public.fn_validar_fecha_pago();

-- Auditoria de cambios reales de color.
CREATE TABLE public.auditoria_color (
 id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 vin char(17) NOT NULL, color_anterior varchar(20) NOT NULL,
 color_nuevo varchar(20) NOT NULL, usuario_sesion name NOT NULL,
 rol_efectivo text NOT NULL, cambiado_en timestamptz NOT NULL DEFAULT clock_timestamp()
);
CREATE FUNCTION public.fn_auditar_color() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
 INSERT INTO public.auditoria_color(vin,color_anterior,color_nuevo,usuario_sesion,rol_efectivo)
 VALUES(NEW.vin,OLD.color,NEW.color,session_user,
        COALESCE(NULLIF(current_setting('role',true),'none'),session_user::text));
 RETURN NEW;
END $$;
REVOKE ALL ON FUNCTION public.fn_auditar_color() FROM PUBLIC;
CREATE TRIGGER trg_auditar_color
AFTER UPDATE OF color ON public.vehiculo FOR EACH ROW
WHEN (OLD.color IS DISTINCT FROM NEW.color)
EXECUTE FUNCTION public.fn_auditar_color();
GRANT SELECT ON public.auditoria_color TO rol_admin_renta;

-- Dato derivado: numero de pagos en la tabla operativa, no en el historico.
ALTER TABLE public.contrato ADD COLUMN pagos_registrados integer NOT NULL DEFAULT 0 CHECK(pagos_registrados>=0);
UPDATE public.contrato c SET pagos_registrados=(SELECT count(*) FROM public.pago_semanal p WHERE p.id_contrato=c.id_contrato);
CREATE FUNCTION public.fn_contar_pagos() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
 IF TG_OP='INSERT' THEN
   UPDATE public.contrato SET pagos_registrados=pagos_registrados+1 WHERE id_contrato=NEW.id_contrato;
 ELSIF TG_OP='DELETE' THEN
   UPDATE public.contrato SET pagos_registrados=pagos_registrados-1 WHERE id_contrato=OLD.id_contrato;
 ELSIF OLD.id_contrato IS DISTINCT FROM NEW.id_contrato THEN
   -- En ON UPDATE CASCADE del identificador padre, su contador ya se traslado con el padre.
   UPDATE public.contrato SET pagos_registrados=pagos_registrados-1 WHERE id_contrato=OLD.id_contrato;
   IF FOUND THEN
     UPDATE public.contrato SET pagos_registrados=pagos_registrados+1 WHERE id_contrato=NEW.id_contrato;
   END IF;
 END IF;
 RETURN NULL;
END $$;
REVOKE ALL ON FUNCTION public.fn_contar_pagos() FROM PUBLIC;
CREATE TRIGGER trg_contar_pagos AFTER INSERT OR DELETE OR UPDATE OF id_contrato ON public.pago_semanal
FOR EACH ROW EXECUTE FUNCTION public.fn_contar_pagos();
-- Evitar escritura directa del contador por la aplicacion; preservar las columnas originales.
REVOKE INSERT,UPDATE ON public.contrato FROM rol_app_renta;
GRANT INSERT(id_contrato,cod_cliente,vin,fecha_inicio,pago_semanal,estado,fecha_cierre),
 UPDATE(id_contrato,cod_cliente,vin,fecha_inicio,pago_semanal,estado,fecha_cierre)
 ON public.contrato TO rol_app_renta;
COMMIT;
