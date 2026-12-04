create table KV_errors (
    id                       number not null enable,
    err_time                 timestamp with local time zone default localtimestamp not null enable,
    app_id                   number,
    app_page_id              number,
    app_user                 varchar2(512),
    user_agent               varchar2(4000),
    ip_address               varchar2(512),
    ip_address2              varchar2(512),
    message                  varchar2(4000),
    page_item_name           varchar2(255),
    region_id                number,
    column_alias             varchar2(255),
    row_num                  number,
    apex_error_code          varchar2(255),
    ora_sqlcode              number,
    ora_sqlerrm              varchar2(4000),
    error_backtrace          varchar2(4000),
    arg1_name                varchar2(255),
    arg1_val                 varchar2(4000),
    arg2_name                varchar2(255),
    arg2_val                 varchar2(4000),
    arg3_name                varchar2(255),
    arg3_val                 varchar2(4000),
    arg4_name                varchar2(255),
    arg4_val                 varchar2(4000),
    arg5_name                varchar2(255),
    arg5_val                 varchar2(4000),
    arg6_name                varchar2(255),
    arg6_val                 varchar2(4000),
    arg7_name                varchar2(255),
    arg7_val                 varchar2(4000),
    arg8_name                varchar2(255),
    arg8_val                 varchar2(4000),
    arg9_name                varchar2(255),
    arg9_val                 varchar2(4000),
    arg10_name               varchar2(255),
    arg10_val                varchar2(4000),
    procedure_name           varchar2(255),
    constraint KV_errors_pk primary key (id) using index  enable
);

create table KV_error_lookup (
    constraint_name varchar2(30) not null enable,
    message varchar2(4000) not null enable,
    language_code varchar2(30) not null enable,
    constraint KV_error_lookup_pk primary key (constraint_name) using index enable
);

create or replace trigger biu_KV_errors
    before insert or update on KV_errors
    for each row
begin
    if :new.id is null then
        :new.id := to_number(sys_guid(), 'XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX');
    end if;
end;
/
alter trigger biu_KV_errors enable;

create index KV_errors_i1 on KV_errors (err_time);
