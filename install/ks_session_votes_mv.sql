create materialized view ks_session_votes_mv
  using index 
  refresh force on demand
as
select d.vote_type
     , d.session_id
     , sum(d.vote) votes_total
     , avg(d.vote) votes_average
     , count(*) votes_count
 from ks_session_votes d
group by d.vote_type
       , d.session_id
/

CREATE UNIQUE INDEX "KS_SESSION_VOTES_MV_U01" ON "KS_SESSION_VOTES_MV" ("SESSION_ID", "VOTE_TYPE") 
;

COMMENT ON MATERIALIZED VIEW "KS_SESSION_VOTES_MV"  IS 'snapshot table for snapshot ODTUG.KS_SESSION_VOTES_MV';