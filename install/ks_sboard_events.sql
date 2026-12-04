create table ks_sboard_events (
    sb_eventid number(*,0)
  , ks_event_id number not null enable
  , ks_alias varchar2(32) not null enable
  , replication_active varchar2(1) default 'N' not null enable
  , constraint ks_sboard_events_pk primary key (sb_eventid) using index enable
  , constraint ks_sboard_events_uq unique (ks_event_id) using index enable
  , constraint ks_sboard_events_repact_yn check (replication_active in ('Y','N')) enable
)
/
