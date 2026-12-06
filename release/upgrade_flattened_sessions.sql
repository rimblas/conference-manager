--------------------------------------------------------------------------------
-- Upgrade: Flattened (Sessionize) session load
--
-- Migrates an existing Conference Manager schema to the flattened session
-- import:
--   * new presenter tables (ks_presenters, ks_session_presenters)
--   * ks_sessions.primary_presenter_id (+ FK)
--   * recreated ks_full_session_load staging (flattened columns)
--   * new ks_load_mapping seed
--   * recompiled load API + ks_sessions_v
--
-- Run from the release/ directory (paths are relative to it). Safe to re-run:
-- DDL is guarded, and the new/transient tables are dropped and recreated.
--------------------------------------------------------------------------------
set define '^'
set verify off
set serveroutput on
set sqlblanklines on

PROMPT ============================================================
PROMPT  Flattened session load upgrade
PROMPT ============================================================

-- -----------------------------------------------------------------------------
-- 0) Prerequisite: APEX >= 19.1 (APEX_DATA_PARSER is used by the loader).
-- -----------------------------------------------------------------------------
PROMPT .checking APEX version (>= 19.1 required)
declare
  l_ver varchar2(30);
begin
  select version_no into l_ver from apex_release;
  if to_number(regexp_substr(l_ver, '\d+\.\d+')) < 19.1 then
    raise_application_error(-20001,
      'APEX 19.1 or higher is required for APEX_DATA_PARSER. Found: ' || l_ver);
  end if;
  dbms_output.put_line('APEX version OK: ' || l_ver);
exception
  when no_data_found then
    raise_application_error(-20001, 'Could not determine the APEX version (apex_release is empty).');
end;
/

-- -----------------------------------------------------------------------------
-- 1) Drop the new/transient objects if they already exist (child -> parent),
--    so the script can be re-run cleanly.
-- -----------------------------------------------------------------------------
PROMPT .dropping existing new objects (if present)
begin execute immediate 'drop table ks_session_presenters cascade constraints purge';
exception when others then if sqlcode != -942 then raise; end if; end;
/
begin execute immediate 'alter table ks_sessions drop constraint ks_sessions_primpres_fk';
exception when others then if sqlcode not in (-942, -2443) then raise; end if; end;
/
begin execute immediate 'drop table ks_presenters cascade constraints purge';
exception when others then if sqlcode != -942 then raise; end if; end;
/
begin execute immediate 'drop table ks_full_session_load cascade constraints purge';
exception when others then if sqlcode != -942 then raise; end if; end;
/

-- -----------------------------------------------------------------------------
-- 2) Recreate the presenter directory and the flattened staging table.
-- -----------------------------------------------------------------------------
PROMPT .ks_presenters
@@../install/ks_presenters.sql

PROMPT .ks_full_session_load
@@../install/ks_full_session_load.sql

-- -----------------------------------------------------------------------------
-- 3) ks_sessions: add primary_presenter_id (+ FK) if not already present.
-- -----------------------------------------------------------------------------
PROMPT .ks_sessions.primary_presenter_id
begin execute immediate 'alter table ks_sessions add primary_presenter_id number';
exception when others then if sqlcode != -1430 then raise; end if; end;
/
begin
  execute immediate 'comment on column ks_sessions.primary_presenter_id is '
    || '''The primary presenter for this session (ks_presenters.id). Null for legacy events loaded before the presenters table existed.''';
end;
/
begin execute immediate 'alter table ks_sessions add constraint ks_sessions_primpres_fk '
  || 'foreign key ( primary_presenter_id ) references ks_presenters ( id ) not deferrable';
exception when others then if sqlcode not in (-2275, -955) then raise; end if; end;
/

-- -----------------------------------------------------------------------------
-- 4) Link table (depends on ks_sessions and ks_presenters).
-- -----------------------------------------------------------------------------
PROMPT .ks_session_presenters
@@../install/ks_session_presenters.sql

-- -----------------------------------------------------------------------------
-- 5) New column mapping for the flattened file.
-- -----------------------------------------------------------------------------
PROMPT .seed ks_load_mapping
@@../conversion/seed_ks_load_mapping.sql

-- -----------------------------------------------------------------------------
-- 6) Recompile the load API and the session view.
-- -----------------------------------------------------------------------------
PROMPT .ks_session_load_api (spec + body)
@@../plsql/ks_session_load_api.pls
@@../plsql/ks_session_load_api.plb

PROMPT .ks_sessions_v
@@../views/ks_sessions_v.sql

-- -----------------------------------------------------------------------------
-- 7) Recompile the schema and report any invalid objects.
-- -----------------------------------------------------------------------------
PROMPT .recompiling schema
exec dbms_utility.compile_schema(schema => user, compile_all => false);

PROMPT .invalid objects after upgrade (expect none):
select object_type, object_name, status
  from user_objects
 where status != 'VALID'
 order by object_type, object_name;

PROMPT ============================================================
PROMPT  Flattened session load upgrade complete
PROMPT ============================================================
