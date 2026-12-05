set define '^'
set verify off
set feedback off

PROMPT == Views
PROMPT =========

PROMPT ks_users_v
@@ks_users_v.sql

PROMPT ks_sessions_v
@@ks_sessions_v.sql

PROMPT ks_session_load_coll_v
@@ks_session_load_coll_v.sql

PROMPT ks_events_tracks_v
@@ks_events_tracks_v.sql
/

PROMPT ks_events_sec_v
@@ks_events_sec_v.sql

PROMPT ks_events_allowed_v
@@ks_events_allowed_v.sql

PROMPT ks_events_comps_v
@@ks_events_comps_v.sql

PROMPT ks_events_communities_v
@@ks_events_communities_v.sql

PROMPT ks_events_communities_tracks_v
@@ks_events_communities_tracks_v.sql

PROMPT ks_sched_timeslots_v
@@ks_sched_timeslots_v.sql

