PRO ks_sessions_v
create or replace view ks_sessions_v
as
with totals as (
  select d.session_id
       , sum(d.vote) votes_total
       , avg(d.vote) votes_average
   from ks_session_votes d
  group by d.session_id
)
select  s.id
      , s.event_id
      , s.event_track_id
      , et.name track_name
      , s.session_num
      , s.sub_category
      , s.session_type
      , s.preferred_format
      , s.title
      , s.presenter
      , s.company
      , s.co_presenter
      , s.primary_presenter_id
      , ( select pr.full_name
            from ks_presenters pr
           where pr.id = s.primary_presenter_id ) primary_presenter
        -- Full ordered presenter list from the new presenter tables, with a
        -- fallback to the denormalized presenter/co_presenter columns for
        -- legacy events that have no ks_session_presenters rows.
      , coalesce(
          ( select listagg(pr.full_name, ', ') within group (order by sp.presenter_seq, pr.full_name)
              from ks_session_presenters sp
                 , ks_presenters pr
             where sp.session_id = s.id
               and sp.presenter_id = pr.id )
        , trim(s.presenter || case when s.co_presenter is not null then ', ' || s.co_presenter end)
        ) presenters_list
      , s.status_code
      , s.notes
      , s.tags
      , s.session_length
      , s.minutes
      , t.votes_total
      , t.votes_average
      , s.presenter_email
      , s.session_summary
      , s.session_abstract
      , s.target_audience
      , s.presented_before_ind
      , s.presented_before_where
      , s.technology_product
      , s.ace_level
      , s.video_link
      , trim (
        case
        when instr (s.video_link, 'http') > 0 
        then
          substr (
             s.video_link
            ,instr (s.video_link, 'http')
            ,case 
              when instr (s.video_link, ' ', instr (s.video_link, 'http', 1) + 1) < instr (s.video_link, '<', instr (s.video_link, 'http', 1) + 1)
                then instr (s.video_link, ' ', instr (s.video_link, 'http', 1) + 1)
              when instr (s.video_link, ' ', instr (s.video_link, 'http', 1) + 1) > instr (s.video_link, '<', instr (s.video_link, 'http', 1) + 1)
                then instr (s.video_link, '<', instr (s.video_link, 'http', 1) + 1) - 1
                else length (s.video_link)
            end
          )
        else null
        end
      ) as first_video_link
      , s.contains_demo_ind
      , s.webinar_willing_ind
      , s.external_sys_ref
      , s.presenter_user_id
      , s.co_presenter_user_id
      , s.presenter_biography
      , s.co_presenter_company
      , s.submission_date
      , s.room_size_code
      , s.presented_anything_ind
      , s.presented_anything_where
      , s.ranking
      , s.created_by
      , s.created_on
      , s.updated_by
      , s.updated_on
  from ks_sessions s
     , ks_event_tracks et
     , totals t
 where s.event_track_id = et.id
   and s.id = t.session_id (+)
 /
