\pset pager off
DO $$ BEGIN
  IF current_database() <> 'practica912_lab' THEN
    RAISE EXCEPTION 'Solo se permite ejecutar en practica912_lab';
  END IF;
END $$;
BEGIN;
LOCK TABLE contrato, pago_semanal, pago_semanal_historico IN SHARE ROW EXCLUSIVE MODE;
CREATE TEMP TABLE antes_pagos ON COMMIT DROP AS
SELECT id_contrato,num_semana,monto,fecha FROM pago_semanal
UNION ALL
SELECT id_contrato,num_semana,monto,fecha FROM pago_semanal_historico;
CREATE TEMP TABLE candidatos_archivo ON COMMIT DROP AS
SELECT p.* FROM pago_semanal p JOIN contrato c USING(id_contrato)
WHERE c.estado='CERRADO' AND c.fecha_cierre < DATE '2026-01-01';

\echo === ANTES ===
SELECT (SELECT count(*) FROM pago_semanal) AS activos,
       (SELECT count(*) FROM pago_semanal_historico) AS historicos,
       (SELECT count(*) FROM antes_pagos) AS total,
       (SELECT count(*) FROM candidatos_archivo) AS candidatos;

\echo === INSERT DESDE SELECT ===
INSERT INTO pago_semanal_historico(id_contrato,num_semana,monto,fecha)
SELECT id_contrato,num_semana,monto,fecha FROM candidatos_archivo;

\echo === UPDATE: MARCAR COPIAS VERIFICADAS ===
UPDATE pago_semanal_historico h SET verificado=TRUE
WHERE EXISTS (SELECT 1 FROM candidatos_archivo p
  WHERE p.id_contrato=h.id_contrato AND p.num_semana=h.num_semana
    AND p.monto=h.monto AND p.fecha=h.fecha);

\echo === DELETE CON SUBCONSULTA: SOLO COPIAS VERIFICADAS ===
DELETE FROM pago_semanal p
WHERE EXISTS (SELECT 1 FROM pago_semanal_historico h JOIN candidatos_archivo a
  ON a.id_contrato=h.id_contrato AND a.num_semana=h.num_semana
  WHERE h.id_contrato=p.id_contrato AND h.num_semana=p.num_semana
    AND h.monto=p.monto AND h.fecha=p.fecha AND h.verificado);

CREATE TEMP TABLE despues_pagos ON COMMIT DROP AS
SELECT id_contrato,num_semana,monto,fecha FROM pago_semanal
UNION ALL
SELECT id_contrato,num_semana,monto,fecha FROM pago_semanal_historico;

\echo === DESPUES ===
SELECT (SELECT count(*) FROM pago_semanal) AS activos,
       (SELECT count(*) FROM pago_semanal_historico) AS historicos,
       (SELECT count(*) FROM despues_pagos) AS total;
\echo === VALIDACION: TODOS LOS VALORES Y CLAVES ===
CREATE TEMP TABLE control_archivo ON COMMIT DROP AS
SELECT
 (SELECT count(*) FROM ((SELECT * FROM antes_pagos EXCEPT ALL SELECT * FROM despues_pagos)
 UNION ALL (SELECT * FROM despues_pagos EXCEPT ALL SELECT * FROM antes_pagos)) d) AS diferencias,
 (SELECT count(*) FROM (SELECT id_contrato,num_semana FROM despues_pagos GROUP BY 1,2 HAVING count(*)>1) d) AS claves_duplicadas,
 (SELECT count(*) FROM pago_semanal p JOIN candidatos_archivo a USING(id_contrato,num_semana)) AS candidatos_pendientes,
 (SELECT count(*) FROM pago_semanal_historico WHERE NOT verificado) AS historicos_no_verificados;
TABLE control_archivo;
DO $$ BEGIN
 IF EXISTS (SELECT 1 FROM control_archivo WHERE diferencias<>0 OR claves_duplicadas<>0
 OR candidatos_pendientes<>0 OR historicos_no_verificados<>0) THEN
   RAISE EXCEPTION 'Archivo inconsistente: se revierte la transaccion';
 END IF;
END $$;
COMMIT;
\echo === ARCHIVO COMPLETO ===
