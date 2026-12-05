create or replace force view ks_events_comps_v
as 
  select  s.event_id
      , s.event_track_id
      , s.presenter_user_id
      , case
            when (
                select 1
                from ks_users u
                join ks_event_comp_users cu
                    on cu.user_id = u.id
                    and cu.event_id = s.event_id
                where u.external_sys_ref = s.presenter_user_id
            ) = 1
            then 0
            else round(1 / count(distinct s.event_track_id) over (partition by s.event_id, s.presenter_user_id),2)
        end as presenter_comp
   from ks_sessions s
  where s.status_code = 'ACCEPTED'
group by s.event_id, s.event_track_id, s.presenter_user_id
/