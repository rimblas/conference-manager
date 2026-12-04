create table ks_sboard_sessions (
    sb_eventid number(*,0)
  , sessionid varchar2(36)
  , friendly_id varchar2(10)
  , title varchar2(256)
  , description clob
  , abstract clob
  , demo_included varchar2(3)
  , elevator_talk varchar2(1000)
  , length varchar2(100)
  , material varchar2(100)
  , presented_where varchar2(4000)
  , levelid varchar2(36)
  , formatid varchar2(36)
  , presenterid varchar2(36)
  , copresenterid varchar2(36)
  , moderators varchar2(4000)
  , speakers varchar2(4000)
  , tags varchar2(4000)
  , starts_at timestamp (6) with time zone
  , ends_at timestamp (6) with time zone
  , minutes number(*,0)
  , roomid varchar2(36)
  , created_at timestamp (6) with time zone
  , updated_at timestamp (6) with time zone
  , track_name varchar2(100)
  , session_approval varchar2(3)
  , sunday_symposium varchar2(3)
  , statuscode varchar2(20)
  , preferred_format varchar2(100)
  , check (moderators is json) enable
  , check (speakers is json) enable
  , check (tags is json) enable
  , constraint ks_sboard_sessions_pk primary key (sb_eventid, sessionid) using index enable
)
/
