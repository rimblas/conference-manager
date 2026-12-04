create table ks_sboard_speakers (
    sb_eventid number(*,0)
  , speakerid varchar2(36)
  , full_name varchar2(100)
  , first_name varchar2(100)
  , last_name varchar2(100)
  , title varchar2(100)
  , company_name varchar2(100)
  , country_code number(*,0)
  , country varchar2(100)
  , about clob
  , email varchar2(255)
  , linkedin_url varchar2(255)
  , photo_url varchar2(255)
  , speaker_experience varchar2(1000)
  , oracle_employee varchar2(3)
  , oracle_ace_program varchar2(30)
  , symposium42_member varchar2(3)
  , icon_html varchar2(1000)
  , new_speaker varchar2(3)
  , mash_help_desired varchar2(3)
  , able_to_present varchar2(3)
  , agree_to_coc varchar2(3)
  , created_at timestamp (6) with time zone
  , updated_at timestamp (6) with time zone
  , scheduled_session_count number default 0
  , constraint ks_sboard_speakers_pk primary key (sb_eventid, speakerid) using index enable
)
/
