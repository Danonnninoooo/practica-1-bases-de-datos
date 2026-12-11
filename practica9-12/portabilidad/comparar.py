"""Compare the 13-table lab schema and five queries in PostgreSQL and SQLite."""
import csv
import io
import re
import sqlite3
import subprocess
from pathlib import Path

TABLES = ("cliente", "cliente_telefono", "modelo", "vehiculo", "empleado",
          "mecanico", "administrativo", "contrato", "pago_semanal",
          "revision", "inspeccion", "refaccion", "reparacion")
QUERIES = [
    ("01 Vehiculos blancos", "SELECT DISTINCT vin FROM vehiculo WHERE color='Blanco' ORDER BY vin"),
    ("02 Marcas distintas", "SELECT DISTINCT marca FROM modelo ORDER BY marca"),
    ("03 Vehiculos Honda", "SELECT DISTINCT v.vin FROM vehiculo v WHERE EXISTS (SELECT 1 FROM modelo m WHERE m.id_modelo=v.id_modelo AND m.marca='Honda') ORDER BY v.vin"),
    ("04 Contratos cerrados con pago semana 4", "SELECT DISTINCT c.id_contrato FROM contrato c WHERE c.estado='CERRADO' AND EXISTS (SELECT 1 FROM pago_semanal p WHERE p.id_contrato=c.id_contrato AND p.num_semana=4) ORDER BY c.id_contrato"),
    ("05 Marcas sin Aveo", "SELECT DISTINCT a.marca FROM modelo a WHERE NOT EXISTS (SELECT 1 FROM modelo m WHERE m.marca=a.marca AND m.nombre='Aveo') ORDER BY a.marca"),
]

def pg_rows(query):
    sql = "COPY (" + query + ") TO STDOUT WITH (FORMAT CSV, HEADER TRUE, NULL '\\N')"
    result = subprocess.run(
        ["docker", "exec", "-e", "PGCLIENTENCODING=UTF8", "pg-curso", "psql",
         "-X", "-q", "-v", "ON_ERROR_STOP=1", "-U", "postgres", "-d",
         "practica912_lab", "-c", sql],
        check=True, capture_output=True, encoding="utf-8")
    rows = list(csv.reader(io.StringIO(result.stdout)))
    if not rows:
        raise RuntimeError("No CSV header")
    return rows[0], rows[1:]

def convert(value, column):
    if value == r"\N":
        return None
    if column == "indicio_reparacion_externa":
        return {"t": 1, "f": 0}[value]
    return value

def main():
    db = sqlite3.connect(":memory:")
    db.create_function("regexp", 2, lambda pattern, value:
                       None if value is None else int(re.search(pattern, str(value)) is not None),
                       deterministic=True)
    db.executescript(Path(__file__).with_name("001-esquema-sqlite.sql").read_text(encoding="utf-8"))
    print("=== PORTABILIDAD POSTGRESQL -> SQLITE ===", flush=True)
    print("SQLite", sqlite3.sqlite_version)
    print("Origen: pg-curso / practica912_lab; destino: SQLite en memoria")
    print("tabla | PostgreSQL | SQLite")
    with db:
        for table in TABLES:
            cols, rows = pg_rows("SELECT * FROM " + table)
            values = [tuple(convert(v, c) for c, v in zip(cols, row)) for row in rows]
            db.executemany("INSERT INTO " + table + " (" + ",".join(cols) + ") VALUES (" +
                           ",".join("?" for _ in cols) + ")", values)
            n = db.execute("SELECT COUNT(*) FROM " + table).fetchone()[0]
            print(f"{table} | {len(rows)} | {n}")
            if n != len(rows):
                raise RuntimeError("Conteos diferentes: " + table)
    fk_errors = db.execute("PRAGMA foreign_key_check").fetchall()
    integrity = db.execute("PRAGMA integrity_check").fetchone()[0]
    fk_count = sum(len({r[0] for r in db.execute("PRAGMA foreign_key_list(" + t + ")")}) for t in TABLES)
    print(f"Tablas: {len(TABLES)} | FK: {fk_count} | Violaciones FK: {len(fk_errors)} | Integridad: {integrity}")
    if fk_errors or integrity != "ok" or fk_count != 13:
        raise RuntimeError("Integridad incorrecta")
    print("=== COMPARACION DE CINCO CONSULTAS (conjuntos completos) ===")
    for name, sql in QUERIES:
        _, rows = pg_rows(sql)
        a = {tuple(r) for r in rows}
        b = {tuple(str(v) for v in r) for r in db.execute(sql)}
        diff = len(a ^ b)
        print(f"{name}: PostgreSQL={len(a)} SQLite={len(b)} diferencias={diff}")
        if diff or len(a) != len(rows):
            raise RuntimeError("Resultados diferentes: " + name)
    print("=== PORTABILIDAD COMPLETA ===")
    db.close()

if __name__ == "__main__":
    main()
