set define '^'
set verify off
set feedback off

PROMPT == Test packages (utPLSQL)
PROMPT ==========================

PROMPT ks_test_session_load (spec)
@@ks_test_session_load.pks

PROMPT ks_test_session_load (body)
@@ks_test_session_load.pkb
