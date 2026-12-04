create table ks_sboard_tracks (
    sb_eventid number(*,0)
  , sb_track_name varchar2(100) not null enable
  , ks_event_id number not null enable
  , ks_event_track_id number not null enable
  , constraint ks_sboard_tracks_pk primary key (sb_eventid, sb_track_name) using index enable
  , constraint ks_sboard_tracks_uq unique (ks_event_id, ks_event_track_id) using index enable
)
/
