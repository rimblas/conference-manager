create table ks_sboard_gridslots (
    sb_eventid number
  , starts_at timestamp (9) with time zone
  , ends_at timestamp (9) with time zone
  , minutes number
  , slot_name varchar2(48)
  , slot_type varchar2(6)
  , color char(13)
  , seq number
)
/
