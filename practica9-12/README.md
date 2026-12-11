# Practices 9–12 | Semanal Autos

Work in progress. The branch was created from main after merging PR #9. Do not run destructive scripts against Neon. Local verification only.

- [Relational calculus](calculo.md): five TRC expressions, DRC comparison, division in three languages, read-only SQL checks. Execution evidence pending.
- Remaining: SQL query verification, university questionnaire 21–40, performance benchmark, seismic analytics, triggers, procedures, privileges, individual work, CI and final reviewed merge.

Generative AI assisted in drafting code and documentation. Actual results, individual contributions and reviews must be verified and reported honestly.

- [Rebuild and views](creacion.md): isolated local database and three new views; two rebuilds and view tests verified locally.

- [Portability to SQLite](portabilidad.md): schema and five full-set comparisons verified locally on SQLite 3.37.2.

- [Batch archiving](creacion.md#24-edición-de-valores-en-lote): transactional transfer with exact conservation checks verified locally.

- [27 domain SQL queries](consultas.md): all ten categories executed locally; complete output and individual correctness checks pending.

- [Performance benchmark](rendimiento.md): 300,000 synthetic vehicles; EXPLAIN ANALYZE, index size and bulk insertion cost; query plans and timings verified locally; index size confirmed; full log pending.

- [Assigned seismic warehouse analytics](sismos.md): three grouped queries with window functions executed locally; evidence upload pending.

- [Project triggers](disparadores.md): three row triggers and rollback tests completed locally; full evidence pending.

- [Stored procedures and permissions](procedimientos.md): two procedures and restricted payment writes tested locally; full evidence pending.
