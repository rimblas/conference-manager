create table ks_sboard_companies (
    sb_eventid number(*,0)
  , company_name varchar2(100)
  , session_count number
)
/

create unique index ks_sboard_companies_ix on ks_sboard_companies (sb_eventid, company_name)
/
