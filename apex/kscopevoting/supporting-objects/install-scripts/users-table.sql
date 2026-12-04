create table KV_users (
    id                    number,
    row_version_number    number,
    email_address         varchar2(255),
    username              varchar2(255) not null enable,
    first_name            varchar2(100),
    last_name             varchar2(100),
    work_phone            varchar2(30),
    mobile_phone          varchar2(30),
    title                 varchar2(255),
    address               varchar2(4000),
    photo_blob            blob,
    photo_name            varchar2(512),
    photo_mimetype        varchar2(512),
    photo_charset         varchar2(512),
    photo_lastupd         date,
    note                  varchar2(4000),
    created               timestamp with local time zone,
    created_by            varchar2(255),
    updated               timestamp with local time zone,
    updated_by            varchar2(255),
    constraint KV_users_pk primary key (id) using index enable,
    constraint KV_users_username_uk unique (username) using index enable
);

create or replace trigger biu_KV_users
    before insert or update on KV_users
    for each row
begin
    if :new.id is null then
        :new.id := to_number(sys_guid(), 'XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX');
    end if;
    if inserting then
        :new.created := localtimestamp;
        :new.created_by := lower(nvl(sys_context('APEX$SESSION','APP_USER'),user));
        :new.row_version_number := 1;
    elsif updating then
        :new.row_version_number := nvl(:old.row_version_number,1) + 1;
    end if;
    :new.updated := localtimestamp;
    :new.updated_by := lower(nvl(sys_context('APEX$SESSION','APP_USER'),user));

    :new.username := upper(:new.username);
    :new.email_address := lower(:new.email_address);
end;
/

alter trigger biu_KV_users enable;
