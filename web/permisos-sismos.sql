-- Ejecutar como postgres en datawarehouse. No contiene contrasenas.
BEGIN;
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname='usuario_consulta_sismos') THEN
        CREATE ROLE usuario_consulta_sismos LOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION;
    END IF;
END $$;
GRANT CONNECT ON DATABASE datawarehouse TO usuario_consulta_sismos;
GRANT USAGE ON SCHEMA public TO usuario_consulta_sismos;
GRANT SELECT ON public.dim_sismos, public.dim_tiempo,
    public.dim_zonas, public.fact_impacto_sismos_imputed TO usuario_consulta_sismos;
ALTER ROLE usuario_consulta_sismos IN DATABASE datawarehouse SET default_transaction_read_only = on;
COMMIT;
