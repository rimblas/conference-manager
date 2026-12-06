--------------------------------------------------------------------------------
-- End-to-end load of the real flattened xlsx (Task 9 demo / integration check).
--
-- This exercises the full pipeline against the actual export:
--   load_xlsx_data (APEX_DATA_PARSER + AS_READ_XLSX_CLOB)  ->  load_sessions
-- and then self-checks the result against the file itself.
--
-- The script needs the xlsx as a BLOB. Pick whichever method fits your
-- environment and set l_xlsx:
--   * BFILE from a DIRECTORY object (on-prem / local 26ai)
--   * DBMS_CLOUD.GET_OBJECT from Object Storage (Autonomous)
--   * an APEX file upload
-- The block below uses a DIRECTORY named KS_TMP_DIR; adjust as needed.
--
--   create or replace directory KS_TMP_DIR as '/path/to/conference-manager/tmp';
--------------------------------------------------------------------------------
set serveroutput on size unlimited
set define off

declare
  c_file  constant varchar2(200) := 'odtugkscope27 flattened sessions - exported 2026-12-04.xlsx';
  c_user  constant varchar2(60)  := user;
  l_xlsx  blob;
  l_bfile bfile := bfilename('KS_TMP_DIR', c_file);

  l_event_id      ks_events.id%type;
  l_count         number;
  l_file_sessions number;
  l_file_speakers number;
  l_db_sessions   number;
  l_db_presenters number;
  l_max_abstract  number;
  l_max_bio       number;

  procedure assert(p_label varchar2, p_actual number, p_expected number) is
  begin
    dbms_output.put_line(
      rpad(p_label, 42) || ' actual=' || p_actual || ' expected=' || p_expected ||
      case when p_actual = p_expected then '  PASS' else '  *** FAIL ***' end);
  end;
begin
  -- 1) Read the file into a BLOB.
  dbms_lob.createtemporary(l_xlsx, true);
  dbms_lob.fileopen(l_bfile, dbms_lob.file_readonly);
  dbms_lob.loadfromfile(l_xlsx, l_bfile, dbms_lob.getlength(l_bfile));
  dbms_lob.fileclose(l_bfile);

  -- 2) Expected counts straight from the file (distinct Session Id / Speaker Id).
  select count(distinct col001), count(distinct col025)
    into l_file_sessions, l_file_speakers
    from table(apex_data_parser.parse(
                 p_content => l_xlsx, p_file_name => 'sessions.xlsx',
                 p_detect_data_types => 'N'))
   where line_number > 1;

  -- 3) Fresh test event + a track for every track name in the file.
  insert into ks_events (name, event_type, begin_date, active_ind)
  values ('UT KScope27 Flat', (select min(code) from ks_event_types), sysdate, 'Y')
  returning id into l_event_id;

  insert into ks_event_tracks (event_id, display_seq, name, active_ind)
  select l_event_id, rownum, trk, 'Y'
    from ( select distinct col007 trk
             from table(apex_data_parser.parse(
                          p_content => l_xlsx, p_file_name => 'sessions.xlsx',
                          p_detect_data_types => 'N'))
            where line_number > 1 and col007 is not null );

  -- 4) Run the pipeline.
  ks_session_load_api.load_xlsx_data(p_xlsx => l_xlsx, p_username => c_user);
  ks_session_load_api.load_sessions(p_event_id => l_event_id, p_username => c_user, x_load_count => l_count);

  -- 5) Compare the loaded result to the file.
  select count(*) into l_db_sessions   from ks_sessions   where event_id = l_event_id;
  select count(*) into l_db_presenters from ks_presenters where event_id = l_event_id;

  select max(dbms_lob.getlength(session_abstract)) into l_max_abstract
    from ks_sessions where event_id = l_event_id;
  select max(dbms_lob.getlength(bio)) into l_max_bio
    from ks_presenters where event_id = l_event_id;

  dbms_output.put_line('--- Flattened load check (event ' || l_event_id || ') ---');
  assert('sessions loaded = distinct Session Id', l_db_sessions, l_file_sessions);
  assert('presenters loaded = distinct Speaker Id', l_db_presenters, l_file_speakers);
  dbms_output.put_line('load_sessions x_load_count = ' || l_count);
  dbms_output.put_line('longest session_abstract (CLOB) = ' || l_max_abstract ||
                       '  (must exceed 4000 to prove no truncation if the source does)');
  dbms_output.put_line('longest bio (CLOB)             = ' || l_max_bio);

  -- Leave the data in place for inspection, then roll back so the check is
  -- repeatable. Comment out the rollback to keep the loaded event.
  rollback;
  dbms_lob.freetemporary(l_xlsx);
end;
/
