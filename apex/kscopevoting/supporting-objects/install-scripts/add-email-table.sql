create table KV_email_templates (
   id                      number          not null,
   template_name           varchar2(255)   not null,
   full_template_html      clob            not null, -- includes #APP_NAME#, #BODY1#, #TABLE#, #BODY2#, #ACTION#
   text_template           varchar2(4000)  not null, -- used for text version
   before_rows_html        varchar2(4000),
   row_template_html       varchar2(4000),
   after_rows_html         varchar2(4000),
   action_html             varchar2(4000),
   --
   created                 timestamp with local time zone,
   created_by              varchar2(255),
   updated                 timestamp with local time zone,
   updated_by              varchar2(255),
   --
   constraint KV_email_templates_pk
      primary key (id),
   constraint KV_email_templates_uk
      unique (template_name)
  )
/

create or replace trigger KV_email_templates_biu
   before insert or update on KV_email_templates
   for each row
begin
   if :new.id is null then
      :new.id := to_number(sys_guid(), 'XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX');
   end if;
   if inserting and :new.created is null then
      :new.created    := localtimestamp;
      :new.created_by := lower(nvl(SYS_CONTEXT('APEX$SESSION','APP_USER'),user));
   end if;
   :new.updated    := localtimestamp;
   :new.updated_by := lower(nvl(SYS_CONTEXT('APEX$SESSION','APP_USER'),user));
end;
/

create table KV_emails (
   id                     number          not null,
   template_id            number,            -- null if referenced template has been deleted
   subject                varchar2(255)   not null,
   body1_text             varchar2(4000),
   rows_content           varchar2(4000),    -- if populated, will create a table of value attribute pairs
   body2_text             varchar2(4000),
   action_label           varchar2(70),     -- will be used in action html
   action_link            varchar2(4000),   -- will be used in action html
   --
   allow_opt_out_yn       varchar2(1)   default 'Y' not null,
   from_who               varchar2(30)  default 'setting' not null,
   from_email             varchar2(255),
   --
   email_body             clob,
   email_status           varchar2(30),   -- SUCCESS or FAILURE
   error_message          varchar2(4000), -- only populated if failure of if none were sent because SEND_EMAIL_YN is N
   nbr_emails_sent        number,
   --
   created                timestamp with local time zone,
   created_by             varchar2(255),
   updated                timestamp with local time zone,
   updated_by             varchar2(255),
   --
   constraint KV_emails_pk
      primary key (id),
   constraint KV_emails_fk1
      foreign key (template_id) references KV_email_templates (id) on delete set null,
   constraint KV_emails_cc1
      check (allow_opt_out_yn in ('Y','N')),
   constraint KV_emails_cc2
      check ((action_label is not null and action_link is not null) or
             (action_label is null and action_link is null)),
   constraint KV_emails_cc3
      check (from_who in ('setting', 'from_email', 'send_to'))
  )
/

create index KV_emails_idx1
   on KV_emails (template_id);

create or replace trigger KV_emails_biu
   before insert or update on KV_emails
   for each row
begin
   if :new.id is null then
      :new.id := to_number(sys_guid(), 'XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX');
   end if;
   if inserting and :new.created is null then
      :new.created    := localtimestamp;
      :new.created_by := lower(nvl(SYS_CONTEXT('APEX$SESSION','APP_USER'),user));
   end if;
   :new.updated    := localtimestamp;
   :new.updated_by := lower(nvl(SYS_CONTEXT('APEX$SESSION','APP_USER'),user));
end;
/


create table KV_email_affects (
  id                     number        not null,
  email_id               number        not null,
  username               varchar2(255) not null,
  --
  user_tz_pref           varchar2(60), -- default to US/Pacific
  user_lang_code         varchar2(10), -- from user's preferred lang
  user_opted_out_yn      varchar2(1),  -- opt out using KV_email_user_prefs
  --
  email_sent_on          timestamp with local time zone,
  email_error            varchar2(4000), -- only populated if email sent and failed
  --
  created                timestamp with local time zone,
  created_by             varchar2(255),
  updated                timestamp with local time zone,
  updated_by             varchar2(255),
  --
  constraint KV_email_affects_pk   primary key (id),
  constraint KV_email_affects_uk1  unique (email_id, username),
  constraint KV_email_affects_fk1  foreign key (email_id) references KV_emails (id),
  constraint KV_email_affects_cc1  check (user_opted_out_yn in ('Y','N'))
  )
/
create index KV_email_affects_idx1 on KV_email_affects (email_id);
create index KV_email_affects_idx2 on KV_email_affects (username);


create or replace trigger KV_email_affects_biu
  before insert or update on KV_email_affects
  for each row
begin
  if :new.id is null then
     :new.id := to_number(sys_guid(), 'XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX');
  end if;
  if inserting and :new.created is null then
     :new.created    := localtimestamp;
     :new.created_by := lower(nvl(SYS_CONTEXT('APEX$SESSION','APP_USER'),user));
  end if;
  :new.updated    := localtimestamp;
  :new.updated_by := lower(nvl(SYS_CONTEXT('APEX$SESSION','APP_USER'),user));
end;
/
