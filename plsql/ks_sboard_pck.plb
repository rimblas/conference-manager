create or replace package body ks_sboard_pck 
is 
 
   c_access_token    constant varchar2(255) := ks_util.get_param('SBOARD_API_TOKEN'); 
 
   -- 
    
   procedure get_endpoint_raw_json ( 
      p_sb_eventid   in ks_sboard_raw_json.sb_eventid%type 
    , p_endpoint  in ks_sboard_raw_json.endpoint%type 
   ) 
   is 
      l_nextpage     integer := 1; 
      l_record       ks_sboard_raw_json%rowtype; 
      l_filter       varchar2(4000); 
   begin 
      delete ks_sboard_raw_json rj 
       where rj.endpoint = p_endpoint; 
       
      --if p_endpoint in ('sessions','speakers') then 
      if false then
 
         select 
            json_object(key 'filters' value json_object(key 'status' value 'accepted')) 
         into l_filter 
         from dual; 
 
         apex_web_service.set_request_headers( 
            p_name_01   => 'Content-Type' 
          , p_value_01  => 'application/json' 
          , p_name_02   => 'x-access-token' 
          , p_value_02  => c_access_token 
         ); 
 
      else 
       
         apex_web_service.set_request_headers( 
            p_name_01   => 'x-access-token' 
          , p_value_01  => c_access_token 
         ); 
 
      end if; 
 
      loop 
          
         select 
            p_sb_eventid as sb_eventid 
          , p_endpoint as endpoint 
          , j.currentpage 
          , j.pagesize 
          , j.totalpages 
          , j.totalresults 
          , j.results 
         into l_record 
         from json_table ( 
            apex_web_service.make_rest_request_b( 
               p_url          => 'https://public-api.sessionboard.com/v1/event/'||p_sb_eventid||'/'||p_endpoint||'?page='||l_nextpage||'&'||'pageSize=100' 
             , p_http_method  => 'POST' 
             , p_body         => l_filter 
            ) 
          , '$' 
            columns ( 
               currentpage    integer path '$.pagination.currentPage' 
             , pagesize       integer path '$.pagination.pageSize' 
             , totalpages     integer path '$.pagination.totalPages' 
             , totalresults   integer path '$.pagination.totalResults' 
             , results        blob format json path '$.results' 
            ) 
         ) j; 
       
         insert into ks_sboard_raw_json values l_record; 
          
         if l_record.currentpage = l_nextpage and l_record.currentpage < l_record.totalpages and l_nextpage < 1000 then 
            l_nextpage := l_nextpage + 1; 
         else 
            exit; 
         end if; 
       
      end loop; 
 
   end; 
    
   procedure get_all_raw_json( 
      p_sb_eventid   in ks_sboard_raw_json.sb_eventid%type 
   ) 
   is 
   begin 
      ks_sboard_pck.get_endpoint_raw_json(p_sb_eventid, 'sessions'); 
      ks_sboard_pck.get_endpoint_raw_json(p_sb_eventid, 'speakers'); 
      --ks_sboard_pck.get_endpoint_raw_json(p_sb_eventid, 'sponsors'); 
      --ks_sboard_pck.get_endpoint_raw_json(p_sb_eventid, 'exhibitors'); 
      --ks_sboard_pck.get_endpoint_raw_json(p_sb_eventid, 'languages'); 
      ks_sboard_pck.get_endpoint_raw_json(p_sb_eventid, 'tags'); 
      ks_sboard_pck.get_endpoint_raw_json(p_sb_eventid, 'levels'); 
      ks_sboard_pck.get_endpoint_raw_json(p_sb_eventid, 'rooms'); 
   end get_all_raw_json; 
    
   -- 
    
   procedure merge_rooms( 
      p_sb_eventid   in ks_sboard_raw_json.sb_eventid%type 
   ) 
   is 
   begin 
      delete ks_sboard_rooms tab 
      where tab.sb_eventid = p_sb_eventid 
      and tab.roomid not in ( 
         select 
            j.id 
         from ks_sboard_raw_json rj 
         cross apply json_table( 
            rj.results, '$[*]' 
            columns ( 
               id 
            ) 
         ) j 
         where rj.sb_eventid = p_sb_eventid 
         and rj.endpoint = 'rooms' 
      ); 
       
      merge into ks_sboard_rooms tab 
      using ( 
         select 
            rj.sb_eventid 
          , j.roomid 
          , regexp_replace(j.name, '(( Cr )|( Th )).*$') as name 
          , j.name as sb_name 
          , j.seq 
         from ks_sboard_raw_json rj 
         cross apply json_table( 
            rj.results, '$[*]' 
            columns ( 
               roomid      path '$.id' 
             , name        path '$.name' 
             , seq integer path '$.order' 
            ) 
         ) j 
         where rj.sb_eventid = p_sb_eventid 
         and rj.endpoint = 'rooms' 
      ) sb 
      on ( 
             tab.sb_eventid = sb.sb_eventid 
         and tab.roomid  = sb.roomid 
      ) 
      when matched then update 
         set tab.name = sb.name 
           , tab.sb_name = sb.sb_name 
           , tab.seq = sb.seq 
      when not matched then insert ( 
         tab.sb_eventid, tab.roomid, tab.name, tab.sb_name, tab.seq 
      ) values ( 
         sb.sb_eventid, sb.roomid, sb.name, sb.sb_name, sb.seq 
      ); 
   end merge_rooms; 
    
   procedure merge_levels( 
      p_sb_eventid   in ks_sboard_raw_json.sb_eventid%type 
   ) 
   is 
   begin 
      delete ks_sboard_levels tab 
      where tab.sb_eventid = p_sb_eventid 
      and tab.levelid not in ( 
         select 
            j.id 
         from ks_sboard_raw_json rj 
         cross apply json_table( 
            rj.results, '$[*]' 
            columns ( 
               id 
            ) 
         ) j 
         where rj.sb_eventid = p_sb_eventid 
         and rj.endpoint = 'levels' 
      ); 
 
      merge into ks_sboard_levels tab 
      using ( 
         select 
            rj.sb_eventid 
          , j.levelid 
          , j.name 
          , j.seq 
         from ks_sboard_raw_json rj 
         cross apply json_table( 
            rj.results, '$[*]' 
            columns ( 
               levelid     path '$.id' 
             , name        path '$.name' 
             , seq integer path '$.order' 
            ) 
         ) j 
         where rj.sb_eventid = p_sb_eventid 
         and rj.endpoint = 'levels' 
      ) sb 
      on ( 
             tab.sb_eventid = sb.sb_eventid 
         and tab.levelid  = sb.levelid 
      ) 
      when matched then update 
         set tab.name = sb.name 
           , tab.seq = sb.seq 
      when not matched then insert ( 
         tab.sb_eventid, tab.levelid, tab.name, tab.seq 
      ) values ( 
         sb.sb_eventid, sb.levelid, sb.name, sb.seq 
      ); 
   end merge_levels; 
    
   procedure merge_tags( 
      p_sb_eventid   in ks_sboard_raw_json.sb_eventid%type 
   ) 
   is 
   begin 
      delete ks_sboard_tags tab 
      where tab.sb_eventid = p_sb_eventid 
      and tab.tagid not in ( 
         select 
            j.id 
         from ks_sboard_raw_json rj 
         cross apply json_table( 
            rj.results, '$[*]' 
            columns ( 
               id 
            ) 
         ) j 
         where rj.sb_eventid = p_sb_eventid 
         and rj.endpoint = 'tags' 
      ); 
       
      merge into ks_sboard_tags tab 
      using ( 
         select 
            rj.sb_eventid 
          , j.tagid 
          , j.name 
         from ks_sboard_raw_json rj 
         cross apply json_table( 
            rj.results, '$[*]' 
            columns ( 
               tagid     path '$.id' 
             , name        path '$.name' 
            ) 
         ) j 
         where rj.sb_eventid = p_sb_eventid 
         and rj.endpoint = 'tags' 
      ) sb 
      on ( 
             tab.sb_eventid = sb.sb_eventid 
         and tab.tagid  = sb.tagid 
      ) 
      when matched then update 
         set tab.name = sb.name 
      when not matched then insert ( 
         tab.sb_eventid, tab.tagid, tab.name 
      ) values ( 
         sb.sb_eventid, sb.tagid, sb.name 
      ); 
   end merge_tags; 
    
   procedure merge_formats( 
      p_sb_eventid   in ks_sboard_raw_json.sb_eventid%type 
   ) 
   is 
   begin 
      delete ks_sboard_formats tab 
      where tab.sb_eventid = p_sb_eventid 
      and tab.formatid not in ( 
         select DISTINCT 
            j.formatid 
         from ks_sboard_raw_json rj 
         cross apply json_table( 
            rj.results, '$[*]' 
            columns ( 
               formatid path '$.format.id' 
             , name path '$.format.name' 
            ) 
         ) j 
         where rj.sb_eventid = p_sb_eventid 
         and rj.endpoint = 'sessions' 
         and j.formatid is not null --<<<<<
      ); 
       
      merge into ks_sboard_formats tab 
      using ( 
         select DISTINCT 
            rj.sb_eventid 
          , j.formatid 
          , j.name 
         from ks_sboard_raw_json rj 
         cross apply json_table( 
            rj.results, '$[*]' 
            columns ( 
               formatid path '$.format.id' 
             , name path '$.format.name' 
            ) 
         ) j 
         where rj.sb_eventid = p_sb_eventid 
         and rj.endpoint = 'sessions' 
         and j.formatid is not null --<<<<<
      ) sb 
      on ( 
             tab.sb_eventid = sb.sb_eventid 
         and tab.formatid  = sb.formatid 
      ) 
      when matched then update 
         set tab.name = sb.name 
      when not matched then insert ( 
         tab.sb_eventid, tab.formatid, tab.name 
      ) values ( 
         sb.sb_eventid, sb.formatid, sb.name 
      ); 
   end merge_formats; 
    
   procedure merge_speakers( 
      p_sb_eventid   in ks_sboard_raw_json.sb_eventid%type 
   ) 
   is 
   begin 
      delete ks_sboard_speakers tab 
      where tab.sb_eventid = p_sb_eventid 
      and tab.speakerid not in ( 
         select 
            j.id 
         from ks_sboard_raw_json rj 
         cross apply json_table( 
            rj.results, '$[*]' 
            columns ( 
               id 
            ) 
         ) j 
         where rj.sb_eventid = p_sb_eventid 
         and rj.endpoint = 'speakers' 
      ); 
       
      merge into ks_sboard_speakers tab 
      using ( 
 
         select 
            rj.sb_eventid 
          , j.id 
          , j.full_name 
          , j.first_name 
          , j.last_name 
          , j.title 
          , j.company_name 
          , j.address_country as country_code 
          , c.name as country 
          , j.about 
          , j.email 
          , j.linkedin_url 
          , j.photo_url 
          , j.speaker_experience 
          , j.oracle_employee 
          , j.oracle_ace_program 
          , j.symposium42_member 
 
         , case j.oracle_employee when 'Yes' then '<img style="max-height: 15px;" src="#APP_FILES#img/iconoracle.png" title="Oracle Corporation"/>' end || 
           case j.oracle_ace_program 
              when 'ACE Director'  then '<img style="max-height: 17px;" src="#APP_FILES#img/iconaced.png" title="Oracle ACE Director"/>' 
              when 'ACE Pro'       then '<img style="max-height: 17px;" src="#APP_FILES#img/iconacep.png" title="Oracle ACE Pro"/>' 
              when 'ACE Associate' then '<img style="max-height: 17px;" src="#APP_FILES#img/iconacea.png" title="Oracle ACE Associate"/>' 
           end || 
           case j.symposium42_member when 'Yes' then '<img style="max-height: 15px;" src="#APP_FILES#img/iconsym42.png" title="Symposium 42 Member"/>' end 
               as icon_html 
 
          , j.new_speaker 
          , j.mash_help_desired 
          , j.able_to_present 
          , j.agree_to_coc 
          , j.created_at at time zone 'America/Chicago' as created_at 
          , j.updated_at at time zone 'America/Chicago' as updated_at 
         from ks_sboard_raw_json rj 
         cross apply json_table( 
            rj.results, '$[*]' 
            columns ( 
               id 
             , full_name 
             , first_name 
             , last_name 
             , title 
             , company_name 
             , address_country integer 
             , about clob 
             , email 
             , linkedin_url 
             , photo_url 
             , speaker_experience path '$.custom_fields[*]?(@.internal_name == "speaker_experience").value' 
             , oracle_employee path '$.custom_fields[*]?(@.internal_name == "oracle_employee").value' 
             , oracle_ace_program path '$.custom_fields[*]?(@.internal_name == "oracle_ace_program").value' 
             , symposium42_member path '$.custom_fields[*]?(@.internal_name == "symposium42_member").value' 
             , new_speaker path '$.custom_fields[*]?(@.internal_name == "new_speaker").value' 
             , mash_help_desired path '$.custom_fields[*]?(@.internal_name == "mash_help_desired").value' 
             , able_to_present path '$.custom_fields[*]?(@.internal_name == "i_am_able_to_present_in_nashville_at_kscope24").value' 
             , agree_to_coc path '$.custom_fields[*]?(@.internal_name == "i_have_reviewed_and_agree_to_abide_by_the_kscope24_code_of_conduct").value' 
             , created_at timestamp with time zone 
             , updated_at timestamp with time zone 
            ) 
         ) j 
         left outer join ks_sboard_country_codes c 
            on c.country_code = j.address_country 
         where rj.sb_eventid = p_sb_eventid 
         and rj.endpoint = 'speakers' 
 
      ) sb 
      on ( 
             tab.sb_eventid = sb.sb_eventid 
         and tab.speakerid  = sb.id 
      ) 
      when matched then update 
         set tab.full_name = sb.full_name 
          , tab.first_name = sb.first_name 
          , tab.last_name = sb.last_name 
          , tab.title = sb.title 
          , tab.company_name = sb.company_name 
          , tab.country_code = sb.country_code 
          , tab.country = sb.country 
          , tab.about = sb.about 
          , tab.email = sb.email 
          , tab.linkedin_url = sb.linkedin_url 
          , tab.photo_url = sb.photo_url 
          , tab.speaker_experience = sb.speaker_experience 
          , tab.oracle_employee = sb.oracle_employee 
          , tab.oracle_ace_program = sb.oracle_ace_program 
          , tab.symposium42_member = sb.symposium42_member 
          , tab.icon_html = sb.icon_html 
          , tab.new_speaker = sb.new_speaker 
          , tab.mash_help_desired = sb.mash_help_desired 
          , tab.able_to_present = sb.able_to_present 
          , tab.agree_to_coc = sb.agree_to_coc 
          , tab.created_at = sb.created_at 
          , tab.updated_at = sb.updated_at 
      when not matched then insert ( 
         tab.sb_eventid, tab.speakerid 
       , tab.full_name 
       , tab.first_name 
       , tab.last_name 
       , tab.title 
       , tab.company_name 
       , tab.country_code 
       , tab.country 
       , tab.about 
       , tab.email 
       , tab.linkedin_url 
       , tab.photo_url 
       , tab.speaker_experience 
       , tab.oracle_employee 
       , tab.oracle_ace_program 
       , tab.symposium42_member 
       , tab.icon_html 
       , tab.new_speaker 
       , tab.mash_help_desired 
       , tab.able_to_present 
       , tab.agree_to_coc 
       , tab.created_at 
       , tab.updated_at 
      ) values ( 
         sb.sb_eventid, sb.id 
       , sb.full_name 
       , sb.first_name 
       , sb.last_name 
       , sb.title 
       , sb.company_name 
       , sb.country_code 
       , sb.country 
       , sb.about 
       , sb.email 
       , sb.linkedin_url 
       , sb.photo_url 
       , sb.speaker_experience 
       , sb.oracle_employee 
       , sb.oracle_ace_program 
       , sb.symposium42_member 
       , sb.icon_html 
       , sb.new_speaker 
       , sb.mash_help_desired 
       , sb.able_to_present 
       , sb.agree_to_coc 
       , sb.created_at 
       , sb.updated_at 
      ); 
   end merge_speakers; 
    
   procedure setup_session_error_table
   is
   begin
      dbms_errlog.create_error_log(
         dml_table_name   => 'KS_SBOARD_SESSIONS'
         , skip_unsupported => true
      );
   exception
      when others then
         -- ORA-00955: name is already used by an existing object
         if sqlcode != -955 then
            raise;
         end if;
   end setup_session_error_table;

   procedure merge_sessions( 
      p_sb_eventid   in ks_sboard_raw_json.sb_eventid%type 
   ) 
   is 
   begin 
      delete ks_sboard_sessions tab 
      where tab.sb_eventid = p_sb_eventid 
      and tab.sessionid not in ( 
         select 
            j.id 
         from ks_sboard_raw_json rj 
         cross apply json_table( 
            rj.results, '$[*]' 
            columns ( 
               id 
            ) 
         ) j 
         where rj.sb_eventid = p_sb_eventid 
         and rj.endpoint = 'sessions' 
         -->>>>> Temporary blocklist
         and j.id != '484c251a-3ade-47f1-8a36-e37b595a9433'
         --<<<<<
      ); 

commit;  --<<<< troubleshooting commit
       
      merge into ks_sboard_sessions tab 
      using ( 
 
         select 
            rj.sb_eventid 
          , j.id 
          , j.friendly_id 
          , j.title 
          , j.description 

          , j.abstract
          , j.demo_included
          , j.elevator_talk
          , j.length
          , j.material
          , j.presented_where

          , j.session_approval
          , j.sunday_symposium

          , j.levelid 
--          , nvl(j.formatid, '9fe80ce1-6736-43ef-a60f-c33f9e019ab3') formatid -->>>>> Temporary due to empty formats
-- formatid in SB cannot be edited, so we opted for a custom field "preferred_format"
          , j.preferred_format
          , case when j.moderator1 is not null 
               then j.moderator1 
--               else j.speaker1 
               else
                   (
                      select id from (
                          select
                             sj.id, row_number() over (order by sp_order) as rn
                          from json_table(
                             j.speakersjson, '$[*]'
                             columns (id, sp_order path '$.order')
                          ) sj
                      ) where rn = 1
                   )
            end as presenterid 
          , case when j.moderator1 is not null 
               then null 
--               else j.speaker2 
               else
                   (
                      select id from (
                          select
                             sj.id, row_number() over (order by sp_order) as rn
                          from json_table(
                             j.speakersjson, '$[*]'
                             columns (id, sp_order path '$.order')
                          ) sj
                      ) where rn = 2
                   )
            end as copresenterid 
          , j.moderators 
--          , j.speakers 
          , (
              select json_arrayagg(id order by rn)
              from (
                  select
                     sj.id, row_number() over (order by sp_order) as rn
                  from json_table(
                     j.speakersjson, '$[*]'
                     columns (id, sp_order path '$.order')
                  ) sj
              )
            ) as speakers
          , j.tags 
          , j.starts_at at time zone 'America/Chicago' as starts_at 
          , j.ends_at at time zone 'America/Chicago' as ends_at 
          , round((cast(j.ends_at at time zone 'America/Chicago' as date) 
             - cast(j.starts_at at time zone 'America/Chicago' as date))*24*60) as minutes 
          , j.roomid 
          , j.created_at at time zone 'America/Chicago' as created_at 
          , j.updated_at at time zone 'America/Chicago' as updated_at 
          , j.track_name
          , j.statuscode
         from ks_sboard_raw_json rj 
         cross apply json_table( 
            rj.results, '$[*]' 
            columns ( 
               id 
             , friendly_id 
             , title 
             , description clob 

             , abstract path '$.custom_fields[*]?(@.internal_name == "abstract").value' 
             , demo_included path '$.custom_fields[*]?(@.internal_name == "demo_included").value' 
             , elevator_talk path '$.custom_fields[*]?(@.internal_name == "elevator_talk_video_link").value' 
             , length path '$.custom_fields[*]?(@.internal_name == "length").value' 
             , material path '$.custom_fields[*]?(@.internal_name == "material").value' 
             , presented_where path '$.custom_fields[*]?(@.internal_name == "presented_where").value' 

             , session_approval path '$.custom_fields[*]?(@.internal_name == "session_approval").value' 
             , sunday_symposium path '$.custom_fields[*]?(@.internal_name == "sunday_symposium").value' 

             , levelid path '$.level.id' 
--             , formatid path '$.format.id' 
             , preferred_format path '$.custom_fields[*]?(@.internal_name == "preferred_format").value' 
             , moderator1 path '$.moderators[0].id' 
--             , speaker1 path '$.speakers[0].id' 
--             , speaker2 path '$.speakers[1].id' 
             , moderators format json with array wrapper path '$.moderators[*].id' 
--             , speakers format json with array wrapper path '$.speakers[*].id' 
             , speakersjson clob format json path '$.speakers'
             , tags format json with array wrapper path '$.tags[*].id' 
             , starts_at timestamp with time zone 
             , ends_at timestamp with time zone 
             , roomid path '$.room.id' 
             , created_at timestamp with time zone 
             , updated_at timestamp with time zone 
--             , track_name path '$.track.name'
             , track_name path '$.custom_fields[*]?(@.internal_name == "session_track").value' 
             , statuscode path '$.status'
            ) 
         ) j 
         where rj.sb_eventid = p_sb_eventid
         and rj.endpoint = 'sessions' 
         -->>>>> Temporary blocklist
         and j.id != '484c251a-3ade-47f1-8a36-e37b595a9433'
         --<<<<<
 
      ) sb 
      on ( 
             tab.sb_eventid = sb.sb_eventid 
         and tab.sessionid  = sb.id 
      ) 
      when matched then update 
         set tab.friendly_id = sb.friendly_id 
          , tab.title = sb.title 
          , tab.description = sb.description 
          , tab.abstract = sb.abstract
          , tab.demo_included = sb.demo_included
          , tab.elevator_talk = sb.elevator_talk
          , tab.length = sb.length
          , tab.material = sb.material
          , tab.presented_where = sb.presented_where
          , tab.session_approval = sb.session_approval
          , tab.sunday_symposium = sb.sunday_symposium
          , tab.levelid = sb.levelid 
          , tab.preferred_format = sb.preferred_format
          , tab.presenterid = sb.presenterid 
          , tab.copresenterid = sb.copresenterid 
          , tab.moderators = sb.moderators 
          , tab.speakers = sb.speakers 
          , tab.tags = sb.tags 
          , tab.starts_at = sb.starts_at 
          , tab.ends_at = sb.ends_at 
          , tab.minutes = sb.minutes 
          , tab.roomid = sb.roomid 
          , tab.created_at = sb.created_at 
          , tab.updated_at = sb.updated_at 
          , tab.track_name = sb.track_name
          , tab.statuscode = sb.statuscode
      when not matched then insert ( 
         tab.sb_eventid, tab.sessionid 
       , tab.friendly_id 
       , tab.title 
       , tab.description 
       , tab.abstract
       , tab.demo_included
       , tab.elevator_talk
       , tab.length
       , tab.material
       , tab.presented_where
       , tab.session_approval
       , tab.sunday_symposium
       , tab.levelid 
       , tab.preferred_format 
       , tab.presenterid 
       , tab.copresenterid 
       , tab.moderators 
       , tab.speakers 
       , tab.tags 
       , tab.starts_at 
       , tab.ends_at 
       , tab.minutes 
       , tab.roomid 
       , tab.created_at 
       , tab.updated_at 
       , tab.track_name
       , tab.statuscode
      ) values ( 
         sb.sb_eventid, sb.id 
       , sb.friendly_id 
       , sb.title 
       , sb.description 
       , sb.abstract
       , sb.demo_included
       , sb.elevator_talk
       , sb.length
       , sb.material
       , sb.presented_where
       , sb.session_approval
       , sb.sunday_symposium
       , sb.levelid 
       , sb.preferred_format 
       , sb.presenterid 
       , sb.copresenterid 
       , sb.moderators 
       , sb.speakers 
       , sb.tags 
       , sb.starts_at 
       , sb.ends_at 
       , sb.minutes 
       , sb.roomid 
       , sb.created_at 
       , sb.updated_at 
       , sb.track_name
       , sb.statuscode
      )
      log errors into err$_ks_sboard_sessions ('merge_sessions:'||p_sb_eventid || '_' || to_char(sysdate, 'YYYYMMDDHHMI'))
      reject limit unlimited; 
   end merge_sessions; 
    
   procedure merge_files( 
      p_sb_eventid   in ks_sboard_raw_json.sb_eventid%type 
   ) 
   is 
   begin 
      delete ks_sboard_files tab 
      where tab.sb_eventid = p_sb_eventid 
      and tab.fileid not in ( 
         select 
            j.fileid 
         from ks_sboard_raw_json rj 
         cross apply json_table( 
            rj.results, '$[*]' 
            columns ( 
               nested path '$.content[*]' 
               columns ( 
                  fileid path '$.id' 
               ) 
            ) 
         ) j 
         where rj.sb_eventid = p_sb_eventid 
         and rj.endpoint = 'sessions' 
         and j.fileid is not null 
      ); 
       
      merge into ks_sboard_files tab 
      using ( 
 
         select 
            rj.sb_eventid 
          , j.id as sessionid 
          , j.fileid 
          , j.url 
          , j.title 
          , j.filename 
          , j.size_ 
          , j.mimetype 
          , j.created_at at time zone 'America/Chicago' as created_at 
          , j.updated_at at time zone 'America/Chicago' as updated_at 
         from ks_sboard_raw_json rj 
         cross apply json_table( 
            rj.results, '$[*]' 
            columns ( 
               id 
             , nested path '$.content[*]' 
               columns ( 
                  fileid path '$.id' 
                , url 
                , title 
                , filename 
                , size_ path '$.size' 
                , mimetype 
                , created_at timestamp with time zone 
                , updated_at timestamp with time zone 
               ) 
            ) 
         ) j 
         where rj.sb_eventid = p_sb_eventid 
         and rj.endpoint = 'sessions' 
         and j.fileid is not null 
 
      ) sb 
      on ( 
             tab.sb_eventid = sb.sb_eventid 
         and tab.sessionid  = sb.sessionid 
         and tab.fileid  = sb.fileid 
      ) 
      when matched then update 
         set tab.url = sb.url 
          , tab.title = sb.title 
          , tab.filename = sb.filename 
          , tab.size_ = sb.size_ 
          , tab.mimetype = sb.mimetype 
          , tab.created_at = sb.created_at 
          , tab.updated_at = sb.updated_at 
      when not matched then insert ( 
         tab.sb_eventid, tab.sessionid, tab.fileid 
       , tab.url 
       , tab.title 
       , tab.filename 
       , tab.size_ 
       , tab.mimetype 
       , tab.created_at 
       , tab.updated_at 
      ) values ( 
         sb.sb_eventid, sb.sessionid, sb.fileid 
       , sb.url 
       , sb.title 
       , sb.filename 
       , sb.size_ 
       , sb.mimetype 
       , sb.created_at 
       , sb.updated_at 
      ); 
   end merge_files; 
    
   procedure merge_all( 
      p_sb_eventid   in ks_sboard_raw_json.sb_eventid%type 
   ) 
   is 
   begin 
      merge_rooms(p_sb_eventid); 
      merge_levels(p_sb_eventid); 
      merge_tags(p_sb_eventid); 
      -- merge_formats(p_sb_eventid); <<<<<--  Kscope26 used a custom field instead of the SB formatid
      merge_speakers(p_sb_eventid); 
      merge_sessions(p_sb_eventid); 
      merge_files(p_sb_eventid); 
   end merge_all; 
    
   -- 
    
   procedure get_and_merge_all( 
      p_sb_eventid   in ks_sboard_raw_json.sb_eventid%type 
   ) 
   is 
   begin 
      get_all_raw_json(p_sb_eventid); 
      merge_all(p_sb_eventid); 
   end get_and_merge_all; 
    
   --
   /*
   procedure postmerge_slots( 
      p_sb_eventid   in ks_sboard_raw_json.sb_eventid%type 
   )
   is
   begin
    merge into ks_sboard_slots tab
    using (
       with partner_session (sb_eventid, starts_at, ends_at, minutes, slot_name) as (
           select
               sb_eventid
             , starts_at
             , starts_at + numtodsinterval(minutes, 'minute')
             , minutes
             , 'Partner Session'
           from (
               select
                   c_sb_eventid_kscope24 as sb_eventid --Kscope24
                 , timestamp '2024-07-16 13:00:00.000 America/Chicago' as starts_at
                 , 60 as minutes
               from dual
           )
           where sb_eventid = p_sb_eventid
       )
       select
           sb_eventid, starts_at, ends_at, minutes
         , 'Session '||row_number() over (order by s.starts_at) as slot_name
       from ks_sboard_sessions s
       where sb_eventid = p_sb_eventid
       and starts_at is not null
       and ends_at is not null
       and roomid is not null
       and starts_at not in (
           select starts_at from partner_session
       )
       group by
           sb_eventid, starts_at, ends_at, minutes
       UNION ALL
       select
           sb_eventid, starts_at, ends_at, minutes, slot_name
       from partner_session
    ) sb
    on (
          tab.sb_eventid = sb.sb_eventid
       and tab.starts_at = sb.starts_at
    )
    when matched then update
       set tab.ends_at = sb.ends_at
         , tab.minutes = sb.minutes
         , tab.slot_name = sb.slot_name
    when not matched then insert (
       tab.sb_eventid, tab.starts_at
     , tab.ends_at, tab.minutes, tab.slot_name
    ) values (
       sb.sb_eventid, sb.starts_at
     , sb.ends_at, sb.minutes, sb.slot_name
    );
   end postmerge_slots; 
    
   procedure postmerge_gridslots( 
      p_sb_eventid   in ks_sboard_raw_json.sb_eventid%type 
   )
   is
   begin
    merge into ks_sboard_gridslots tab
    using (
       select
          gs.*
        , row_number() over (partition by sb_eventid order by starts_at) as seq
       from (
          select
             s.sb_eventid, s.starts_at, s.ends_at, minutes, slot_name
           , 'slot' as slot_type, 'u-color-15-bg' as color
          from ks_sboard_slots s
          where sb_eventid = p_sb_eventid
          UNION ALL
          select
             s.sb_eventid, to_timestamp_tz(to_char(s.starts_at,'YYYY-MM-DD TZR'),'YYYY-MM-DD TZR'), null, null, null
           , 'header' as slot_type, 'u-color-45-bg' as color
          from ks_sboard_slots s
          where sb_eventid = p_sb_eventid
          group by s.sb_eventid, to_timestamp_tz(to_char(s.starts_at,'YYYY-MM-DD TZR'),'YYYY-MM-DD TZR')
       ) gs
    ) sb
    on (
          tab.sb_eventid = sb.sb_eventid
       and tab.starts_at = sb.starts_at
    )
    when matched then update
       set tab.ends_at = sb.ends_at
         , tab.minutes = sb.minutes
         , tab.slot_name = sb.slot_name
         , tab.slot_type = sb.slot_type
         , tab.color = sb.color
    when not matched then insert (
       tab.sb_eventid, tab.starts_at
     , tab.ends_at, tab.minutes, tab.slot_name, tab.slot_type, tab.color
    ) values (
       sb.sb_eventid, sb.starts_at
     , sb.ends_at, sb.minutes, sb.slot_name, sb.slot_type, sb.color
    );
   end postmerge_gridslots; 
   */

   procedure postmerge_sessiontypes( 
      p_sb_eventid   in ks_sboard_raw_json.sb_eventid%type 
   )
   is
   begin
    merge into ks_sboard_sessiontypes tab
    using (
       with types (seq, session_type, color, icon) as (
           select 1, 'Deep Dive', 12, 'fa-user-graduate' from dual union all
           select 2, 'Hands On Lab (HOL)', 15, 'fa-user-wrench' from dual union all
           select 3, 'Panel', 11, 'fa-users-chat' from dual union all
           select 4, 'Session', 5, 'fa-user' from dual union all
           select 5, 'Zero to Sixty', 1, 'fa-user-play' from dual union all
           select 6, 'Partner', 3, 'fa-user-chart' from dual union all
           select 7, 'Keynote', 9, 'fa-user-circle-o' from dual
       )
       select
           f.sb_eventid
         , f.formatid
         , t.seq
         , t.session_type
         , t.color
         , t.icon
       from ks_sboard_formats f
       join types t
           on t.session_type = f.name
       where f.sb_eventid = p_sb_eventid
    ) sb
    on (
          tab.sb_eventid = sb.sb_eventid
       and tab.formatid = sb.formatid
    )
    when matched then update
       set tab.seq = sb.seq
         , tab.session_type = sb.session_type
         , tab.color = sb.color
         , tab.icon = sb.icon
    when not matched then insert (
       tab.sb_eventid, tab.formatid
     , tab.seq, tab.session_type, tab.color, tab.icon
    ) values (
       sb.sb_eventid, sb.formatid
     , sb.seq, sb.session_type, sb.color, sb.icon
    );
   end postmerge_sessiontypes; 
    
   procedure postmerge_audiences( 
      p_sb_eventid   in ks_sboard_raw_json.sb_eventid%type 
   )
   is
   begin
    merge into ks_sboard_audiences tab
    using (
       with audiences (seq, target_audience, color, modifier) as (
           select 1, 'Introductory', 15, 'fam-75-percent' from dual union all
           select 2, 'Suitable for all', 0, 'fam-50-percent' from dual union all
           select 3, 'Advanced', 30, 'fam-25-percent' from dual
       )
       select
           l.sb_eventid
         , l.levelid
         , a.seq
         , a.target_audience
         , a.color
         , a.modifier
       from ks_sboard_levels l
       join audiences a
           on a.target_audience = l.name
       where l.sb_eventid = p_sb_eventid
    ) sb
    on (
          tab.sb_eventid = sb.sb_eventid
       and tab.levelid = sb.levelid
    )
    when matched then update
       set tab.seq = sb.seq
         , tab.target_audience = sb.target_audience
         , tab.color = sb.color
         , tab.modifier = sb.modifier
    when not matched then insert (
       tab.sb_eventid, tab.levelid
     , tab.seq, tab.target_audience, tab.color, tab.modifier
    ) values (
       sb.sb_eventid, sb.levelid
     , sb.seq, sb.target_audience, sb.color, sb.modifier
    );
   end postmerge_audiences; 
    
   procedure postmerge_companies( 
      p_sb_eventid   in ks_sboard_raw_json.sb_eventid%type 
   )
   is
   begin
    delete ks_sboard_companies tab
    where tab.sb_eventid = p_sb_eventid
    and tab.company_name not in (
           select
               nvl(sp.company_name, '{No company}')
           from (
               select
                   sb.sb_eventid, j.speakerid, count(gc.session_id) as sessioncount
               from ks_sboard_sessions sb
               cross apply json_table(
                   sb.speakers, '$[*]'
                   columns (speakerid path '$')
               ) j
               left outer join ks_sessions s
                  on s.external_sys_ref = sb.sessionid
               left outer join ks_sched_gridcells gc
                  on gc.session_id = s.id
               where sb.sb_eventid = p_sb_eventid
               --and sb.starts_at is not null
               --and sb.roomid is not null
               group by sb.sb_eventid, j.speakerid
               having count(gc.session_id) > 0
           ) s
           join ks_sboard_speakers sp
               on sp.sb_eventid = s.sb_eventid
               and sp.speakerid = s.speakerid
           group by s.sb_eventid, nvl(sp.company_name, '{No company}')
    );

    merge into ks_sboard_companies tab
    using (
       select
           s.sb_eventid
         , nvl(sp.company_name, '{No company}') as company_name
         , sum(s.sessioncount) as session_count
       from (
           select
               sb.sb_eventid, j.speakerid, count(gc.session_id) as sessioncount
           from ks_sboard_sessions sb
           cross apply json_table(
               sb.speakers, '$[*]'
               columns (speakerid path '$')
           ) j
           left outer join ks_sessions s
              on s.external_sys_ref = sb.sessionid
           left outer join ks_sched_gridcells gc
              on gc.session_id = s.id
           where sb.sb_eventid = p_sb_eventid
           --and sb.starts_at is not null
           --and sb.roomid is not null
           group by sb.sb_eventid, j.speakerid
           having count(gc.session_id) > 0
       ) s
       join ks_sboard_speakers sp
           on sp.sb_eventid = s.sb_eventid
           and sp.speakerid = s.speakerid
       group by s.sb_eventid, nvl(sp.company_name, '{No company}')
    ) sb
    on (
          tab.sb_eventid = sb.sb_eventid
       and tab.company_name = sb.company_name
    )
    when matched then update
       set tab.session_count = sb.session_count
    when not matched then insert (
       tab.sb_eventid, tab.company_name
     , tab.session_count
    ) values (
       sb.sb_eventid, sb.company_name
     , sb.session_count
    );
   end postmerge_companies; 
    
   procedure postmerge_tags_used( 
      p_sb_eventid   in ks_sboard_raw_json.sb_eventid%type 
   )
   is
   begin
    delete ks_sboard_tags_used tab
    where tab.sb_eventid = p_sb_eventid
    and tab.tagid not in (
       select
           t.tagid
       from ks_sboard_tags t
       join (
           select
               sb.sb_eventid, j.tagid, count(gc.session_id) as sessioncount
           from ks_sboard_sessions sb
           cross apply json_table(
               sb.tags, '$[*]'
               columns (tagid path '$')
           ) j
           left outer join ks_sessions s
              on s.external_sys_ref = sb.sessionid
           left outer join ks_sched_gridcells gc
              on gc.session_id = s.id
           --where sb.starts_at is not null
           --and sb.roomid is not null
           group by sb.sb_eventid, j.tagid
           having count(gc.session_id) > 0
       ) st
           on st.sb_eventid = t.sb_eventid
           and st.tagid = t.tagid
       where t.sb_eventid = p_sb_eventid
    );

    merge into ks_sboard_tags_used tab
    using (
       select
           t.sb_eventid
         , t.tagid
         , t.name
         , st.sessioncount
       from ks_sboard_tags t
       join (
           select
               sb.sb_eventid, j.tagid, count(gc.session_id) as sessioncount
           from ks_sboard_sessions sb
           cross apply json_table(
               sb.tags, '$[*]'
               columns (tagid path '$')
           ) j
           left outer join ks_sessions s
              on s.external_sys_ref = sb.sessionid
           left outer join ks_sched_gridcells gc
              on gc.session_id = s.id
           --where sb.starts_at is not null
           --and sb.roomid is not null
           group by sb.sb_eventid, j.tagid
           having count(gc.session_id) > 0
       ) st
           on st.sb_eventid = t.sb_eventid
           and st.tagid = t.tagid
       where t.sb_eventid = p_sb_eventid
    ) sb
    on (
          tab.sb_eventid = sb.sb_eventid
       and tab.tagid = sb.tagid
    )
    when matched then update
       set tab.name = sb.name
         , tab.sessioncount = sb.sessioncount
    when not matched then insert (
       tab.sb_eventid, tab.tagid
     , tab.name, tab.sessioncount
    ) values (
       sb.sb_eventid, sb.tagid
     , sb.name, sb.sessioncount
    );
   end postmerge_tags_used; 

   -- 
    
   procedure postmerge_all( 
      p_sb_eventid   in ks_sboard_raw_json.sb_eventid%type 
   )
   is
   begin
      --postmerge_slots(p_sb_eventid); 
      --postmerge_gridslots(p_sb_eventid); 
      postmerge_sessiontypes(p_sb_eventid); 
      postmerge_audiences(p_sb_eventid); 
      postmerge_companies(p_sb_eventid); 
      postmerge_tags_used(p_sb_eventid); 
   end postmerge_all; 

   -- 
    
   procedure refresh_ks_sessions( 
      p_sb_eventid   in ks_sboard_raw_json.sb_eventid%type 
   )
   is
   begin
    merge into ks_sessions s
    using (

        select
           e.ks_event_id as event_id
         , t.ks_event_track_id as event_track_id
         , to_number(substr(s.friendly_id,6)) as session_num
         , s.title
         , substr(s.description,1,3800) as session_summary
         , replace(s.abstract,chr(10),'<br/>') as session_abstract
         , s.elevator_talk as video_link
         , s.preferred_format
         , substr(s.demo_included,1,1) as contains_demo_ind
         , a.target_audience
         , s.length as session_length
         , case when s.material like 'New%' then 'N' else 'Y' end as presented_before_ind
         , s.presented_where as presented_before_where
         , s.sessionid as external_sys_ref
         , trunc(cast(s.created_at as date)) as submission_date
         , ( select listagg(t.name, ':')
             from json_table(
                 s.tags, '$[*]'
                 columns (tagid path '$')
             ) st
             join ks_sboard_tags t
                on t.sb_eventid = s.sb_eventid
                and t.tagid = st.tagid
           ) as tags
         , sp1.full_name as presenter
         , sp1.email as presenter_email
         , sp1.oracle_ace_program as ace_level
         , sp1.company_name as company
         , sp1.about as presenter_biography
         , case sp1.new_speaker when 'Yes' then 'N' else 'Y' end as presented_anything_ind
         , sp1.speaker_experience as presented_anything_where
         , nvl(sp1.speakerid, '##NOBODY##') as presenter_user_id
         , sp2.full_name as co_presenter
         , sp2.company_name as co_presenter_company
         , sp2.speakerid as co_presenter_user_id
         
         , s.session_approval as sub_category         -- ABUSING column
         , s.sunday_symposium as technology_product   -- ABUSING column

         ,  case s.statuscode
                when 'accepted' then 'ACCEPTED'
                when 'accept_queue' then 'ALT'
                when 'pending' then null
                when 'decline_queue' then null
                when 'declined' then 'REJECTED'
                else null
            end as status_code

       -- So far unused columns in ks_sessions that might be abused later, who knows...:
       -- room_size_code
       -- persona

        from ks_sboard_sessions s
        left outer join ks_sboard_speakers sp1
            on sp1.sb_eventid = s.sb_eventid
            and sp1.speakerid = s.presenterid
        left outer join ks_sboard_speakers sp2
            on sp2.sb_eventid = s.sb_eventid
            and sp2.speakerid = s.copresenterid
        join ks_sboard_events e
            on e.sb_eventid = s.sb_eventid
        join ks_sboard_tracks t
            on t.sb_eventid = s.sb_eventid
            and t.sb_track_name = s.track_name
--        join ks_sboard_formats f on f.sb_eventid = s.sb_eventid  and f.formatid = s.formatid
        join ks_sboard_audiences a
            on a.sb_eventid = s.sb_eventid
            and a.levelid = s.levelid
        where s.sb_eventid = p_sb_eventid

    ) sb
    on (
       s.event_id = sb.event_id
       and s.session_num = sb.session_num
    )
    when matched then update set
        s.event_track_id          = sb.event_track_id
      , s.title                   = sb.title
      , s.session_summary         = sb.session_summary
      , s.session_abstract        = sb.session_abstract
      , s.video_link              = sb.video_link
      , s.preferred_format        = sb.preferred_format
      , s.contains_demo_ind       = sb.contains_demo_ind
      , s.target_audience         = sb.target_audience
      , s.session_length          = sb.session_length
      , s.presented_before_ind    = sb.presented_before_ind
      , s.presented_before_where  = sb.presented_before_where
      , s.external_sys_ref        = sb.external_sys_ref
      , s.submission_date         = sb.submission_date
      , s.tags                    = sb.tags
      , s.presenter               = sb.presenter
      , s.presenter_email         = sb.presenter_email
      , s.ace_level               = sb.ace_level
      , s.company                 = sb.company
      , s.presenter_biography     = sb.presenter_biography
      , s.presented_anything_ind  = sb.presented_anything_ind
      , s.presented_anything_where= sb.presented_anything_where
      , s.presenter_user_id       = sb.presenter_user_id
      , s.co_presenter            = sb.co_presenter
      , s.co_presenter_company    = sb.co_presenter_company
      , s.co_presenter_user_id    = sb.co_presenter_user_id
      , s.sub_category            = sb.sub_category
      , s.technology_product      = sb.technology_product
     --  >>> don't change the status of existing session
     --  , s.status_code             = sb.status_code
    when not matched then insert (
        s.event_id
      , s.event_track_id
      , s.session_num
      , s.title
      , s.session_summary
      , s.session_abstract
      , s.video_link
      , s.preferred_format
      , s.contains_demo_ind
      , s.target_audience
      , s.session_length
      , s.presented_before_ind
      , s.presented_before_where
      , s.external_sys_ref
      , s.submission_date
      , s.tags
      , s.presenter
      , s.presenter_email
      , s.ace_level
      , s.company
      , s.presenter_biography
      , s.presented_anything_ind
      , s.presented_anything_where
      , s.presenter_user_id
      , s.co_presenter
      , s.co_presenter_company
      , s.co_presenter_user_id
      , s.sub_category
      , s.technology_product
      , s.status_code
    ) values (
        sb.event_id
      , sb.event_track_id
      , sb.session_num
      , sb.title
      , sb.session_summary
      , sb.session_abstract
      , sb.video_link
      , sb.preferred_format
      , sb.contains_demo_ind
      , sb.target_audience
      , sb.session_length
      , sb.presented_before_ind
      , sb.presented_before_where
      , sb.external_sys_ref
      , sb.submission_date
      , sb.tags
      , sb.presenter
      , sb.presenter_email
      , sb.ace_level
      , sb.company
      , sb.presenter_biography
      , sb.presented_anything_ind
      , sb.presented_anything_where
      , sb.presenter_user_id
      , sb.co_presenter
      , sb.co_presenter_company
      , sb.co_presenter_user_id
      , sb.sub_category
      , sb.technology_product
      , sb.status_code
    )
      log errors into err$_ks_sessions ('merge_sessions:'||p_sb_eventid || '_' || to_char(sysdate, 'YYYYMMDDHHMI'))
      reject limit unlimited; 

    -- Now update the new session_types, select the first one
    update ks_sessions
       set session_type =  trim(substr(preferred_format, 1, instr(preferred_format || ',', ',') - 1))
    where event_id in (
        select e.ks_event_id
        from ks_sboard_events e 
        where e.sb_eventid = p_sb_eventid
    )
      and session_type is null;  -- very important, only update when there's no session_type selected

   end refresh_ks_sessions;
 
   procedure refresh_ks_users( 
      p_sb_eventid   in ks_sboard_raw_json.sb_eventid%type 
   )
   is
   begin
    merge into ks_users u1
    using (
        select
        u.id, u.username, u.external_sys_ref, s.speakerid as new_external_sys_ref
        from ks_sboard_speakers s
        join ks_users u
            on trim(upper(u.email)) = trim(upper(s.email))
            and (u.external_sys_ref is null or u.external_sys_ref != s.speakerid)
        where s.sb_eventid = p_sb_eventid
    ) u2
    on (u1.id = u2.id)
    when matched then update set u1.external_sys_ref = u2.new_external_sys_ref;
   end refresh_ks_users;

   procedure refresh_ks_all( 
      p_sb_eventid   in ks_sboard_raw_json.sb_eventid%type 
   )
   is
   begin
      refresh_ks_sessions(p_sb_eventid);
      refresh_ks_users(p_sb_eventid);
   end refresh_ks_all;

   --

 -- COMMITS !!
   procedure refresh_all_action( 
      p_sb_eventid   in ks_sboard_raw_json.sb_eventid%type default null
   )
   is
   begin
      if p_sb_eventid is not null then
         -- explicitly refresh event, no matter if set as replication active or not
         get_and_merge_all(p_sb_eventid);
         postmerge_all(p_sb_eventid);
         refresh_ks_all(p_sb_eventid);
      else
         -- refresh those events that are set to replication active
         for ev in (
            select e.sb_eventid
            from ks_sboard_events e
            where e.replication_active = 'Y'
            order by e.sb_eventid
         ) loop
            get_and_merge_all(ev.sb_eventid);
            postmerge_all(ev.sb_eventid);
            refresh_ks_all(ev.sb_eventid);
         end loop;
      end if;
      
      commit;
   exception
       when others then
           declare
             l_to      varchar2(200) := ks_util.get_param('SB_ERROR_EMAIL');
             l_from    varchar2(200) := ks_util.get_param('EMAIL_FROM_ADDRESS');
             l_subject varchar2(200);
             l_body    clob;
           begin
               rollback;

               if l_to is not null then  -- only send if email is configure

                  l_subject   := 'Error '||sqlcode||' raised in procedure ks_sboard_pck.refresh_all_action';
                  l_body      := 'Error '||sqlcode||utl_tcp.crlf
                              || 'Errm. '||sqlerrm||utl_tcp.crlf
                              || 'Backtrace:'||utl_tcp.crlf
                              || dbms_utility.format_error_backtrace;

                  apex_mail.send(
                     p_to   => l_to
                  , p_from => l_from
                  , p_subj => l_subject
                  , p_body => l_body
                  );
                  
                  commit;
               end if;

               raise;
           end;
end refresh_all_action; 

end ks_sboard_pck;
/