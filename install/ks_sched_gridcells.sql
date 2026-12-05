create table ks_sched_gridcells (
    id number(*,0) generated always as identity minvalue 1 maxvalue 9999999999999999999999999999 increment by 1 start with 1 cache 20 noorder nocycle nokeep noscale not null enable
  , grid_id number(*,0) not null enable
  , room_id number(*,0) not null enable
  , timeslot_id number(*,0) not null enable
  , event_id number not null enable
  , event_track_id number
  , session_id number
  , constraint ks_sched_gridcells_pk primary key (id) using index enable
  , constraint ks_sched_gridcells_uq unique (event_id, grid_id, timeslot_id, room_id) using index enable
)
/

alter table ks_sched_gridcells add foreign key (grid_id)
  references ks_sched_grids (id) enable;

alter table ks_sched_gridcells add foreign key (room_id)
  references ks_sched_rooms (id) enable;

alter table ks_sched_gridcells add foreign key (timeslot_id)
  references ks_sched_timeslots (id) enable;

alter table ks_sched_gridcells add foreign key (event_id)
  references ks_events (id) enable;

alter table ks_sched_gridcells add foreign key (event_track_id)
  references ks_event_tracks (id) enable;

alter table ks_sched_gridcells add foreign key (session_id)
  references ks_sessions (id) enable;

create or replace editionable trigger ks_sched_gridcells_biu_trg
before insert or update of session_id
on ks_sched_gridcells
for each row
begin
   if :new.session_id is not null then
      begin
         select s.event_track_id
         into :new.event_track_id
         from ks_sessions s
         where s.id = :new.session_id;
      exception
         when no_data_found then
            null;
      end;
   end if;
end;
/
alter trigger ks_sched_gridcells_biu_trg enable;
