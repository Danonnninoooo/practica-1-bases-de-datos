-- 004: historial de pagos de contratos cerrados.
BEGIN;
CREATE TABLE pago_semanal_historico (
    id_contrato INT NOT NULL REFERENCES contrato(id_contrato) ON UPDATE CASCADE ON DELETE RESTRICT,
    num_semana SMALLINT NOT NULL CHECK (num_semana > 0),
    monto d_monto NOT NULL,
    fecha DATE NOT NULL,
    archivado_en TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    verificado BOOLEAN NOT NULL DEFAULT FALSE,
    PRIMARY KEY (id_contrato,num_semana)
);
COMMIT;
