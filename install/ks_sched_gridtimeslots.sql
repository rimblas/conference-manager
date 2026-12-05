create table ks_sched_gridtimeslots (
    grid_id number(*,0)
  , timeslot_id number(*,0)
  , event_id number not null enable
  , all_row varchar2(1) default 'N' not null enable
  , header varchar2(200 char)
  , body varchar2(500 char)
  , footer varchar2(200 char)
  , url varchar2(512 char)
  , constraint ks_sched_gridtimeslots_pk primary key (grid_id, timeslot_id) using index enable
  , constraint ks_sched_gridtimeslots_uq unique (event_id, timeslot_id, grid_id) using index enable
)
/

alter table ks_sched_gridtimeslots add foreign key (grid_id)
  references ks_sched_grids (id) enable;

alter table ks_sched_gridtimeslots add foreign key (timeslot_id)
  references ks_sched_timeslots (id) enable;

alter table ks_sched_gridtimeslots add foreign key (event_id)
  references ks_events (id) enable;
