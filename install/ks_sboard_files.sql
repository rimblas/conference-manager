create table ks_sboard_files (
    sb_eventid number(*,0)
  , sessionid varchar2(36)
  , fileid varchar2(36)
  , url varchar2(512)
  , title varchar2(256)
  , filename varchar2(256)
  , size_ number(*,0)
  , mimetype varchar2(256)
  , created_at timestamp (6) with time zone
  , updated_at timestamp (6) with time zone
  , constraint ks_sboard_files_pk primary key (sb_eventid, sessionid, fileid) using index enable
)
/
