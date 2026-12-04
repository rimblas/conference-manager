insert into KS_SBOARD_TRACKS (sb_eventid, sb_track_name, ks_event_id, KS_EVENT_TRACK_ID)
with all_sessions as (
select *
         from ks_sboard_raw_json rj 
         cross apply json_table( 
            rj.results, '$[*]' 
            columns ( 
               id 
             , friendly_id 
             , title 
             , track_name path '$.custom_fields[*]?(@.internal_name == "session_track").value' 
             , statuscode path '$.status'
            ) 
         ) j 
         where rj.sb_eventid = 5866
         and rj.endpoint = 'sessions' 
)
, w_sb_tracks as (
    select distinct s.sb_eventid, s.track_name sb_track_name
    from all_sessions s
)
, w_ks_tracks as (
    select event_id, id track_id, name
        , case 
          when name = 'Cloud Engineering' then 'OCI'
          when name = 'EPM - Reporting' then 'EPM Reporting'
          when name = 'EPM - Essbase and Freeform' then 'Essbase'
        else
         name 
        end track_name
      from ks_event_tracks
    where event_id = 201
)
, m_match as (
select sbt.sb_eventid, sbt.sb_track_name, et.track_id, et.track_name
from  w_ks_tracks et 
full outer join w_sb_tracks sbt on et.track_name = sbt.sb_track_name
)
select sb_eventid, sb_track_name, 201 ks_event_id, track_id KS_EVENT_TRACK_ID 
-- , track_name
from m_match
