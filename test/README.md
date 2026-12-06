# Tests — flattened session load

## utPLSQL suite (`ks_test_session_load`)

Covers the database-testable parts of the flattened (Sessionize) load:

- the `ks_load_mapping` seed (33 columns, 2 CLOBs, 4 ignored),
- the `ks_full_session_load` staging shape,
- the staging validations (`validate_data`: duplicate speaker, missing primary),
- `load_sessions` (one session per `Session Id`, presenter fan-out, links),
- the backward-compatible `co_presenter`,
- `ks_sessions_v.presenters_list` including the legacy fallback.

Install and run:

```sql
@test/_ins.sql
@test/run_tests.sql
```

Requirements:

- utPLSQL is installed in the schema.
- The schema is APEX-enabled and `ks_parameters.ADMIN_APP_ID` points at a parsed
  app. The suite opens an APEX session in `setup` so `v('APP_USER')` resolves for
  the validations; `load_sessions` is called with an explicit `p_username` and
  does not depend on it.
- utPLSQL's default auto-rollback cleans up the test event/sessions; the suite
  also clears its own data in `cleanup_each`.

## End-to-end load (`run_flattened_load.sql`)

Loads the real `tmp/odtugkscope27 flattened sessions - exported 2026-12-04.xlsx`
through `load_xlsx_data` + `load_sessions` into a throwaway event, then checks the
result against the file (distinct `Session Id` = sessions, distinct `Speaker Id`
= presenters) and reports the longest `session_abstract`/`bio` to confirm the
CLOB columns are not truncated.

It needs the xlsx as a BLOB. The script uses a `DIRECTORY` named `KS_TMP_DIR`:

```sql
create or replace directory KS_TMP_DIR as '/absolute/path/to/conference-manager/tmp';
@test/run_flattened_load.sql
```

On Autonomous Database, load the BLOB with `DBMS_CLOUD.GET_OBJECT` instead and set
`l_xlsx` accordingly (see the comment block at the top of the script).
