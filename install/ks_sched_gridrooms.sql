create table ks_sched_gridrooms (
    grid_id number(*,0)
  , room_id number(*,0)
  , event_id number not null enable
  , constraint ks_sched_gridrooms_pk primary key (grid_id, room_id) using index enable
  , constraint ks_sched_gridrooms_uq unique (event_id, room_id, grid_id) using index enable
)
/

alter table ks_sched_gridrooms add foreign key (grid_id)
  references ks_sched_grids (id) enable;

alter table ks_sched_gridrooms add foreign key (room_id)
  references ks_sched_rooms (id) enable;

alter table ks_sched_gridrooms add foreign key (event_id)
  references ks_events (id) enable;
