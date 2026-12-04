create table ks_sboard_levels (
    sb_eventid number(*,0)
  , levelid varchar2(36)
  , name varchar2(40) not null enable
  , seq number(*,0) not null enable
  , constraint ks_sboard_levels_pk primary key (sb_eventid, levelid) using index enable
)
/
