create or replace package ks_test_session_load is

  /*
   * utPLSQL suite for the flattened (Sessionize) session load.
   *
   * Scope: the parts that can be exercised in the database without a real
   * xlsx blob - the mapping seed, the staging table shape, the staging
   * validations, load_sessions (de-dup + presenter fan-out), the backward
   * compatible co_presenter, and ks_sessions_v.
   *
   * The xlsx parsing in load_xlsx_data (APEX_DATA_PARSER + AS_READ_XLSX_CLOB)
   * is verified end-to-end with the real file by test/run_flattened_load.sql.
   *
   * Requires: an APEX-enabled schema (a session is created so v('APP_USER')
   * resolves) with the admin app registered in ks_parameters.ADMIN_APP_ID.
   */

  --%suite(Flattened session load)
  --%suitepath(ks)

  --%beforeall
  procedure setup;

  --%aftereach
  procedure cleanup_each;

  --%test(ks_load_mapping seed has the 33 flattened columns)
  procedure mapping_has_33_rows;

  --%test(ks_full_session_load exposes the flattened staging columns)
  procedure staging_has_flat_columns;

  --%test(validate_data rejects the same speaker twice on one session)
  procedure dup_speaker_rejected;

  --%test(validate_data rejects a session with no owner/primary row)
  procedure missing_primary_rejected;

  --%test(load_sessions creates one session per Session Id and fans out presenters)
  procedure load_fans_out_presenters;

  --%test(co_presenter is populated with the first non-primary presenter)
  procedure co_presenter_backward_compat;

  --%test(ks_sessions_v lists presenters and falls back for legacy sessions)
  procedure sessions_v_presenters;

end ks_test_session_load;
/
