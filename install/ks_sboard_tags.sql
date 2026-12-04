create table ks_sboard_tags (
    sb_eventid number(*,0)
  , tagid varchar2(36)
  , name varchar2(80) not null enable
  , constraint ks_sboard_tags_pk primary key (sb_eventid, tagid) using index enable
)
/
