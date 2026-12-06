-- Run the flattened session-load utPLSQL suite.
-- Requires utPLSQL installed and the test package compiled (test/_ins.sql).
set serveroutput on size unlimited
set feedback off

exec ut.run('ks_test_session_load');
