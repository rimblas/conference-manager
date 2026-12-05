create table ks_sched_timeslots (
    id number(*,0) generated always as identity minvalue 1 maxvalue 9999999999999999999999999999 increment by 1 start with 1 cache 20 noorder nocycle nokeep noscale not null enable
  , event_id number not null enable
  , display_seq number(*,0) not null enable
  , name varchar2(100) not null enable
  , start_at timestamp (6) with time zone not null enable
  , minutes number(*,0) not null enable
  , constraint ks_sched_timeslots_pk primary key (id) using index enable
  , constraint ks_sched_timeslots_uq unique (event_id, display_seq) using index enable
)
/

alter table ks_sched_timeslots add foreign key (event_id)
  references ks_events (id) enable;
