
-- drop table ks_full_session_load purge;
--
-- Staging table for loading sessions from the flattened (Sessionize) export.
-- One row per (session, speaker): the session-level columns repeat on every
-- row and each row carries one speaker block. load_seq preserves the file row
-- order so the first non-primary speaker can be identified for backward
-- compatibility (ks_sessions.co_presenter).
--
-- Column assignment is data-driven from ks_load_mapping. Non-CLOB columns are
-- populated by APEX_DATA_PARSER; the two CLOB columns (session_abstract, bio)
-- are populated CLOB-safe from AS_READ_XLSX_CLOB because APEX_DATA_PARSER caps
-- every output column at VARCHAR2(4000).
create table ks_full_session_load (
   app_user                 varchar2(60) default coalesce(
                                    sys_context('APEX$SESSION','app_user')
                                  , sys_context ('userenv', 'os_user'), user)
 , load_seq                 number
   -- session-level
 , external_sys_ref         varchar2(4000)   -- Session Id (also -> session_num)
 , title                    varchar2(4000)
 , session_abstract         clob             -- Description (CLOB-safe load)
 , owner                    varchar2(4000)   -- primary presenter full name
 , owner_email              varchar2(4000)
 , session_summary          varchar2(4000)   -- Session Abstract ("Takeaway...")
 , event_track_id           varchar2(4000)   -- track NAME, resolved on submit
 , session_type             varchar2(4000)
 , target_audience          varchar2(4000)   -- Session Level
 , session_material         varchar2(4000)
 , contains_demo_ind        varchar2(4000)
 , video_link               varchar2(4000)
 , webinar_willing_ind      varchar2(4000)
 , company                  varchar2(4000)
 , mentorship               varchar2(4000)
 , experience               varchar2(4000)
 , submission_date          varchar2(100)    -- raw text, converted on submit
 , notes                    varchar2(4000)   -- Owner Notes
   -- speaker-level
 , speaker_guid             varchar2(100)    -- Speaker Id GUID
 , first_name               varchar2(4000)
 , last_name                varchar2(4000)
 , speaker_email            varchar2(4000)
 , tagline                  varchar2(4000)
 , bio                      clob             -- Bio (CLOB-safe load)
 , linkedin                 varchar2(4000)
 , facebook                 varchar2(4000)
 , profile_picture          varchar2(4000)
 , oracle_ind               varchar2(4000)
 , first_time_ind           varchar2(4000)
)
/

comment on table ks_full_session_load is 'Staging table for loading sessions from the flattened (Sessionize) export. One row per session+speaker.';
comment on column ks_full_session_load.load_seq is 'File row order (APEX_DATA_PARSER LINE_NUMBER). Used to order presenters and pick the first non-primary co-presenter.';
comment on column ks_full_session_load.external_sys_ref is 'Session Id from the file. Drives both ks_sessions.external_sys_ref and session_num.';
comment on column ks_full_session_load.owner is 'Session owner = primary presenter full name.';
comment on column ks_full_session_load.owner_email is 'Session owner email. Identifies the primary speaker row (matches speaker_email).';
comment on column ks_full_session_load.session_abstract is 'Long description (CLOB). Loaded via AS_READ_XLSX_CLOB to avoid 4000-byte truncation.';
comment on column ks_full_session_load.bio is 'Speaker biography (CLOB). Loaded via AS_READ_XLSX_CLOB to avoid 4000-byte truncation.';
comment on column ks_full_session_load.speaker_guid is 'The "Speaker Id" GUID from the file. Key of ks_presenters within an event.';
comment on column ks_full_session_load.target_audience is 'Session Level from the file.';
comment on column ks_full_session_load.session_material is 'Session Material. Drives presented_before_ind and part of presented_before_where.';
