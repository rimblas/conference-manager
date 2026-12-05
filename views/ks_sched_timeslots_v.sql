create or replace force view ks_sched_timeslots_v
as 
select
    id
  , event_id
  , display_seq
  , name
  , to_char(start_at, 'TZR') as start_at_tzr
  , cast(start_at as date) as start_at_date
  , minutes
  , cast(start_at + numtodsinterval(minutes,'minute') as date) as end_at_date
from ks_sched_timeslots
/