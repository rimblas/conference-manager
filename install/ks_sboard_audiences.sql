create table ks_sboard_audiences (
    sb_eventid number(*,0)
  , levelid varchar2(36)
  , seq number
  , target_audience varchar2(16)
  , color number
  , modifier char(14)
  , constraint ks_sboard_audiences_pk primary key (sb_eventid, levelid) using index enable
)
/
