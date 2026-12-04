create table ks_sboard_sessiontypes (
    sb_eventid number(*,0)
  , formatid varchar2(36)
  , seq number
  , session_type varchar2(18)
  , color number
  , icon varchar2(16)
  , constraint ks_sboard_sessiontypes_pk primary key (sb_eventid, formatid) using index enable
)
/
