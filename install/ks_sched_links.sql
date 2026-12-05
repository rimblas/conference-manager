create table ks_sched_links (
    id number(*,0) generated always as identity minvalue 1 maxvalue 9999999999999999999999999999 increment by 1 start with 1 cache 20 noorder nocycle nokeep noscale not null enable
  , event_id number not null enable
  , display_seq number(*,0) not null enable
  , label varchar2(100 char) not null enable
  , url varchar2(512 char) not null enable
  , grid_id number(*,0)
  , constraint ks_sched_links_pk primary key (id) using index enable
  , constraint ks_sched_links_uq unique (event_id, display_seq) using index enable
)
/

alter table ks_sched_links add foreign key (event_id)
  references ks_events (id) enable;

alter table ks_sched_links add foreign key (grid_id)
  references ks_sched_grids (id) enable;
