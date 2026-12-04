create table ks_sboard_rooms (
    sb_eventid number(*,0)
  , roomid varchar2(36)
  , name varchar2(40) not null enable
  , sb_name varchar2(40) not null enable
  , seq number(*,0) not null enable
  , constraint ks_sboard_rooms_pk primary key (sb_eventid, roomid) using index enable
)
/
