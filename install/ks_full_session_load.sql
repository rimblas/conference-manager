
-- drop table ks_full_session_load purge;
create table ks_full_session_load (
   app_user                      varchar2(60) default coalesce(
                                         sys_context('APEX$SESSION','app_user')
                                       , sys_context ('userenv', 'os_user'), user)
 , external_sys_ref              varchar2(4000)
 , session_num                   varchar2(4000)
 , event_track_id                varchar2(4000)
 , sub_category                  varchar2(4000)
 , session_type                  varchar2(4000)
 , title                         varchar2(4000)
 , ace_level                     varchar2(4000)
 , presented_before_ind          varchar2(4000)
 , presented_before_where        varchar2(4000)
 , video_link                    varchar2(4000)
 , co_presenter                  varchar2(4000)
 , presenter_biography           clob
 , company                       varchar2(4000)
 , presenter                     varchar2(4000)
 , session_abstract              clob
 , session_summary               varchar2(4000)
 , tags                          varchar2(4000)
 , target_audience               varchar2(4000)
 , technology_product            varchar2(4000)
 , contains_demo_ind             varchar2(4000)
 , webinar_willing_ind           varchar2(4000)
 , presenter_email               varchar2(4000)
 , presenter_user_id             varchar2(4000)
 , co_presenter_user_id          varchar2(4000)
 , co_presenter_company          varchar2(4000)
 , submission_date               date
 , presented_anything_ind        varchar2(4000)
 , presented_anything_where      varchar2(4000)
 , session_length                varchar2(500)
 , apex_persona                  varchar2(500)
 , analytics_persona             varchar2(500)
 , coredb_persona                varchar2(500)
 , epm_persona                   varchar2(500)
 , emergingtech_persona          varchar2(500)
 , mad_persona                   varchar2(500)
 , persona                       varchar2(2500)
)
/





comment on column ks_full_session_load.presented_anything_ind is 'Whether the presenter has ever done a live presentation, anywhere for anything.';
comment on column ks_full_session_load.presented_anything_where is 'Where the presenter has done live presentations (of any kind).';
comment on column ks_full_session_load.apex_persona is 'Delimited list of apex personas that apply for this presentation.';
comment on column ks_full_session_load.analytics_persona is 'Delimited list of analytics personas that apply for this presentation.';
comment on column ks_full_session_load.coredb_persona is 'Delimited list of code & database personas that apply for this presentation.';
comment on column ks_full_session_load.epm_persona is 'Delimited list of epm personas that apply for this presentation.';
comment on column ks_full_session_load.emergingtech_persona is 'Delimited list of emerging technology personas that apply for this presentation.';
comment on column ks_full_session_load.mad_persona is 'Delimited list of modern app development (PaaS) personas that apply for this presentation.';
comment on column ks_full_session_load.persona is 'Delimited list of all personas that apply for this presentation.';
comment on table ks_full_session_load is 'Staging table for loading sessions.';
