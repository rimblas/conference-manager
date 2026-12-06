create or replace package body ks_test_session_load is

  g_event_id ks_events.id%type;
  g_track    constant varchar2(100) := 'TEST FLAT TRACK';
  g_user     constant varchar2(60)  := user;

  -- Insert one flattened staging row. A header row (p_owner not null) carries
  -- the session-level columns; speaker rows (p_owner null) carry only the
  -- speaker block, matching how the real export is shaped.
  procedure stage_row(
      p_seq            in number
    , p_session_id     in varchar2
    , p_speaker_guid   in varchar2
    , p_first_name     in varchar2
    , p_last_name      in varchar2
    , p_speaker_email  in varchar2 default null
    , p_owner          in varchar2 default null
    , p_owner_email    in varchar2 default null
    , p_title          in varchar2 default null
    , p_track          in varchar2 default null
  ) is
    l_hdr boolean := p_owner is not null;
  begin
    insert into ks_full_session_load (
        app_user, load_seq, external_sys_ref
      , owner, owner_email, title, event_track_id, session_type
      , session_material, session_summary, session_abstract
      , speaker_guid, first_name, last_name, speaker_email, bio )
    values (
        g_user, p_seq, p_session_id
      , p_owner, p_owner_email
      , case when l_hdr then p_title end
      , case when l_hdr then nvl(p_track, g_track) end
      , case when l_hdr then '50- or 60-Minute Session' end
      , case when l_hdr then 'New Material, Never Presented' end
      , case when l_hdr then 'short' end
      , case when l_hdr then 'long abstract' end
      , p_speaker_guid, p_first_name, p_last_name, p_speaker_email, 'the bio' );
  end stage_row;

  --===========================================================================
  procedure setup is
    l_app_id number;
  begin
    begin
      select to_number(value) into l_app_id
        from ks_parameters where name_key = 'ADMIN_APP_ID';
      apex_session.create_session(p_app_id => l_app_id, p_page_id => 1, p_username => g_user);
    exception
      when others then null; -- load_sessions uses p_username so it still runs
    end;

    insert into ks_events (name, event_type, begin_date, active_ind)
    values ('UT Flat Event', (select min(code) from ks_event_types), sysdate, 'Y')
    returning id into g_event_id;

    insert into ks_event_tracks (event_id, display_seq, name, active_ind)
    values (g_event_id, 1, g_track, 'Y');
  end setup;

  --===========================================================================
  procedure cleanup_each is
  begin
    delete from ks_session_presenters
     where session_id in (select id from ks_sessions where event_id = g_event_id);
    update ks_sessions set primary_presenter_id = null where event_id = g_event_id;
    delete from ks_presenters where event_id = g_event_id;
    delete from ks_sessions   where event_id = g_event_id;
    delete from ks_full_session_load where app_user = g_user;
  end cleanup_each;

  --===========================================================================
  procedure mapping_has_33_rows is
    l_total  number;
    l_mapped number;
    l_clobs  number;
  begin
    select count(*)
         , count(to_column_name)
         , count(case when to_column_name in ('SESSION_ABSTRACT','BIO') then 1 end)
      into l_total, l_mapped, l_clobs
      from ks_load_mapping
     where table_name = 'KS_FULL_SESSION_LOAD';

    ut.expect(l_total).to_equal(33);
    ut.expect(l_mapped).to_equal(29);
    ut.expect(l_clobs).to_equal(2);
  end mapping_has_33_rows;

  --===========================================================================
  procedure staging_has_flat_columns is
    l_cnt number;
  begin
    select count(*)
      into l_cnt
      from user_tab_columns
     where table_name = 'KS_FULL_SESSION_LOAD'
       and column_name in ('LOAD_SEQ','OWNER','OWNER_EMAIL','SPEAKER_GUID'
                          ,'TAGLINE','LINKEDIN','FACEBOOK','PROFILE_PICTURE'
                          ,'ORACLE_IND','FIRST_TIME_IND','SESSION_MATERIAL');
    ut.expect(l_cnt).to_equal(11);

    select count(*)
      into l_cnt
      from user_tab_columns
     where table_name = 'KS_FULL_SESSION_LOAD'
       and column_name in ('SESSION_ABSTRACT','BIO')
       and data_type = 'CLOB';
    ut.expect(l_cnt).to_equal(2);
  end staging_has_flat_columns;

  --===========================================================================
  procedure dup_speaker_rejected is
    l_ok boolean;
  begin
    -- Same speaker guid twice on one session (header + duplicate speaker row).
    stage_row(1,'9000001','G-ANN','Ann','Owner','ann@x.com', p_owner=>'Ann Owner', p_owner_email=>'ann@x.com', p_title=>'S1');
    stage_row(2,'9000001','G-ANN','Ann','Owner','ann@x.com');

    l_ok := ks_session_load_api.validate_data(p_into_event_id => g_event_id);
    ut.expect(l_ok).to_be_false;
  end dup_speaker_rejected;

  --===========================================================================
  procedure missing_primary_rejected is
    l_ok boolean;
  begin
    -- A session with no header row (Owner never populated) must be rejected.
    stage_row(1,'9000002','G-BOB','Bob','Co','bob@x.com');

    l_ok := ks_session_load_api.validate_data(p_into_event_id => g_event_id);
    ut.expect(l_ok).to_be_false;
  end missing_primary_rejected;

  --===========================================================================
  procedure load_fans_out_presenters is
    l_count      number;
    l_sessions   number;
    l_presenters number;
    l_links      number;
  begin
    -- Solo: header row only. Duo: header row (Ann) + one speaker row (Bob).
    stage_row(1,'9000010','G-ANN','Ann','Owner','ann@x.com', p_owner=>'Ann Owner', p_owner_email=>'ann@x.com', p_title=>'Solo');
    stage_row(2,'9000011','G-ANN','Ann','Owner','ann@x.com', p_owner=>'Ann Owner', p_owner_email=>'ann@x.com', p_title=>'Duo');
    stage_row(3,'9000011','G-BOB','Bob','Helper','bob@x.com');

    ks_session_load_api.load_sessions(
        p_event_id => g_event_id, p_username => g_user, x_load_count => l_count);

    ut.expect(l_count).to_equal(2);

    select count(*) into l_sessions   from ks_sessions   where event_id = g_event_id;
    select count(*) into l_presenters from ks_presenters where event_id = g_event_id;
    ut.expect(l_sessions).to_equal(2);
    ut.expect(l_presenters).to_equal(2);

    select count(*) into l_links
      from ks_session_presenters sp, ks_sessions se
     where se.event_id = g_event_id and se.external_sys_ref = '9000011' and sp.session_id = se.id;
    ut.expect(l_links).to_equal(2);

    for r in (
      select pr.full_name
        from ks_sessions se, ks_presenters pr
       where se.event_id = g_event_id and se.external_sys_ref = '9000011'
         and pr.id = se.primary_presenter_id
    ) loop
      ut.expect(r.full_name).to_equal('Ann Owner');
    end loop;
  end load_fans_out_presenters;

  --===========================================================================
  procedure co_presenter_backward_compat is
    l_count number;
    l_co    ks_sessions.co_presenter%type;
  begin
    stage_row(1,'9000020','G-ANN','Ann','Owner','ann@x.com', p_owner=>'Ann Owner', p_owner_email=>'ann@x.com', p_title=>'Duo');
    stage_row(2,'9000020','G-BOB','Bob','Helper','bob@x.com');

    ks_session_load_api.load_sessions(g_event_id, g_user, l_count);

    select co_presenter into l_co
      from ks_sessions
     where event_id = g_event_id and external_sys_ref = '9000020';
    ut.expect(l_co).to_equal('Bob Helper');
  end co_presenter_backward_compat;

  --===========================================================================
  procedure sessions_v_presenters is
    l_list  varchar2(4000);
    l_count number;
  begin
    -- New-style session with two presenters (primary listed first).
    stage_row(1,'9000030','G-ANN','Ann','Owner','ann@x.com', p_owner=>'Ann Owner', p_owner_email=>'ann@x.com', p_title=>'Duo');
    stage_row(2,'9000030','G-BOB','Bob','Helper','bob@x.com');
    ks_session_load_api.load_sessions(g_event_id, g_user, l_count);

    select presenters_list into l_list
      from ks_sessions_v
     where event_id = g_event_id and external_sys_ref = '9000030';
    ut.expect(l_list).to_equal('Ann Owner, Bob Helper');

    -- Legacy session: no presenter links -> fall back to presenter/co_presenter.
    -- (ks_sessions_v inner-joins ks_event_tracks, so give it a real track.)
    insert into ks_sessions (event_id, event_track_id, session_num, presenter, co_presenter)
    select g_event_id, et.id, 9000099, 'Legacy P', 'Legacy C'
      from ks_event_tracks et
     where et.event_id = g_event_id and et.name = g_track;

    select presenters_list into l_list
      from ks_sessions_v
     where event_id = g_event_id and session_num = 9000099;
    ut.expect(l_list).to_equal('Legacy P, Legacy C');
  end sessions_v_presenters;

end ks_test_session_load;
/
