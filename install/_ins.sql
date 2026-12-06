
CLEAR SCREEN
PRO 

PRO  =========================== ODTUG Review App =========================
PRO  == Software Version: 1.00
PRO  ============================= Installation ===========================
PRO

-- Terminate the script on Error during the beginning
whenever sqlerror exit

--  define - Sets the character used to prefix substitution variables
SET define '^'
--  verify off prevents the old/new substitution message
SET verify off
--  feedback - Displays the number of records returned by a script ON=1
SET feedback off
--  timing - Displays the time that commands take to complete
SET timing off

PRO _________________________________________________
PRO |   Installing all tables                       |
PRO _________________________________________________
PRO

-- BEGIN TABLES
PRO .constraint_lookup
@@constraint_lookup.sql

PRO .ks_session_load
@@ks_session_load.sql

PRO .ks_full_session_load
@@ks_full_session_load.sql

PRO .ks_load_mapping
@@ks_load_mapping.sql

PRO .ks_users
@@ks_users.sql

PRO .ks_session_status
@@ks_session_status.sql

PRO .ks_roles
@@ks_roles.sql

PRO .ks_event_types
@@ks_event_types.sql

PRO .ks_parameters
@@ks_parameters.sql

PRO .ks_tracks
@@ks_tracks.sql

PRO .ks_events
@@ks_events.sql

PRO .ks_event_tracks
@@ks_event_tracks.sql

PRO .ks_event_admins
@@ks_event_admins.sql

PRO .ks_event_comp_users
@@ks_event_comp_users.sql

PRO .ks_event_communities
@@ks_event_communities.sql

PRO .ks_event_community_tracks
@@ks_event_community_tracks.sql

PRO .ks_presenters
@@ks_presenters.sql

PRO .ks_sessions
@@ks_sessions.sql

PRO .ks_session_presenters
@@ks_session_presenters.sql

PRO .ks_sched_grids
@@ks_sched_grids.sql

PRO .ks_sched_rooms
@@ks_sched_rooms.sql

PRO .ks_sched_timeslots
@@ks_sched_timeslots.sql

PRO .ks_sched_links
@@ks_sched_links.sql

PRO .ks_sched_gridrooms
@@ks_sched_gridrooms.sql

PRO .ks_sched_gridtimeslots
@@ks_sched_gridtimeslots.sql

PRO .ks_sched_gridcells
@@ks_sched_gridcells.sql

PRO .ks_session_votes
@@ks_session_votes.sql

PRO .ks_tags
@@ks_tags.sql

PRO .ks_user_event_track_roles
@@ks_user_event_track_roles.sql

PRO .ks_email_templates
@@ks_email_templates.sql

PRO .ks_sboard_audiences
@@ks_sboard_audiences.sql

PRO .ks_sboard_companies
@@ks_sboard_companies.sql

PRO .ks_sboard_country_codes
@@ks_sboard_country_codes.sql

PRO .ks_sboard_events
@@ks_sboard_events.sql

PRO .ks_sboard_files
@@ks_sboard_files.sql

PRO .ks_sboard_formats
@@ks_sboard_formats.sql

PRO .ks_sboard_gridslots
@@ks_sboard_gridslots.sql

PRO .ks_sboard_levels
@@ks_sboard_levels.sql

PRO .ks_sboard_raw_json
@@ks_sboard_raw_json.sql

PRO .ks_sboard_rooms
@@ks_sboard_rooms.sql

PRO .ks_sboard_sessions
@@ks_sboard_sessions.sql

PRO .ks_sboard_sessiontypes
@@ks_sboard_sessiontypes.sql

PRO .ks_sboard_slots
@@ks_sboard_slots.sql

PRO .ks_sboard_speakers
@@ks_sboard_speakers.sql

PRO .ks_sboard_tags
@@ks_sboard_tags.sql

PRO .ks_sboard_tags_used
@@ks_sboard_tags_used.sql

PRO .ks_sboard_tracks
@@ks_sboard_tracks.sql

-- END TABLES

PRO .ks_tags post install
@@ks_tags_post_install.sql

PRO _________________________________________________
PRO |   Views
PRO _________________________________________________
PRO
@@../views/_ins.sql


PRO _________________________________________________
PRO |   Seed tables                                  |
PRO _________________________________________________
PRO 

@@../conversion/seed_ks_users.sql
@@../conversion/seed_ks_roles.sql
@@../conversion/seed_ks_event_types.sql
@@../conversion/seed_ks_tracks.sql
@@../conversion/seed_ks_sessions_status.sql
@@../conversion/seed_ks_events.sql
@@../conversion/seed_ks_event_tracks.sql

@@../conversion/seed_constraint_lookup.sql

commit;


