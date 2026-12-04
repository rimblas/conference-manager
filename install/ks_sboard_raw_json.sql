create table ks_sboard_raw_json (
    sb_eventid number(*,0)
  , endpoint varchar2(30)
  , currentpage number(*,0)
  , pagesize number(*,0)
  , totalpages number(*,0)
  , totalresults number(*,0)
  , results blob
  , check (results is json) enable
)
/

create unique index ks_sboard_raw_json_ix on ks_sboard_raw_json (sb_eventid, endpoint, currentpage)
/
