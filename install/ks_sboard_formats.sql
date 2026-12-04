create table ks_sboard_formats (
    sb_eventid number(*,0)
  , formatid varchar2(36)
  , name varchar2(80) not null enable
  , constraint ks_sboard_formats_pk primary key (sb_eventid, formatid) using index enable
)
/
