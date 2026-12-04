create table ks_sboard_tags_used (
    sb_eventid number(*,0)
  , tagid varchar2(36)
  , name varchar2(80) not null enable
  , sessioncount number
  , constraint ks_sboard_tags_used_pk primary key (sb_eventid, tagid) using index enable
)
/
