#!/bin/bash

# Run from any working directory and stop if an input file is missing.
set -euo pipefail
cd -- "$(dirname -- "$0")"

echo "PRO  =============================  KS Review App =========================
" > master_install.sql

# Use the table installer's dependency order as the single table manifest.
while IFS= read -r table_file; do
  cat "$table_file" >> master_install.sql
  printf '\n' >> master_install.sql
done < <(sed -n '/^-- BEGIN TABLES$/,/^-- END TABLES$/s/^@@//p' _ins.sql)

echo '--  Seed Values -----------------------------' >> master_install.sql
cat ../conversion/seed_ks_tracks.sql >> master_install.sql
cat ../conversion/seed_ks_sessions_status.sql >> master_install.sql
cat ../conversion/seed_ks_event_types.sql >> master_install.sql
cat ../conversion/seed_ks_events.sql >> master_install.sql
cat ../conversion/seed_ks_event_tracks.sql >> master_install.sql
cat ../conversion/seed_constraint_lookup.sql >> master_install.sql
cat ../conversion/seed_ks_roles.sql >> master_install.sql
echo '--  Install Code -----------------------------' >> master_install.sql
cat ../plsql/ks_tags_api.pls >> master_install.sql
cat ../plsql/ks_sec.pls >> master_install.sql
cat ../plsql/ks_api.pls >> master_install.sql
cat ../plsql/ks_util.pls >> master_install.sql
cat ../plsql/ks_error_handler.pls >> master_install.sql
cat ../plsql/ks_session_load_api.pls >> master_install.sql
cat ../plsql/ks_session_api.pls >> master_install.sql
cat ../plsql/ks_tags_api.plb >> master_install.sql
cat ../plsql/ks_error_handler.plb >> master_install.sql
cat ../plsql/ks_sec.plb >> master_install.sql
cat ../plsql/ks_api.plb >> master_install.sql
cat ../plsql/ks_util.plb >> master_install.sql
cat ../plsql/ks_session_load_api.plb >> master_install.sql
cat ../plsql/ks_session_api.plb >> master_install.sql
cat ../plsql/ks_users_iu.sql >> master_install.sql
echo '--  Views ----------------------------------' >> master_install.sql
while IFS= read -r line || [[ -n "$line" ]]; do
  if [[ "$line" == @@* ]]; then
    cat "../views/${line#@@}" >> master_install.sql
    printf '\n' >> master_install.sql
  else
    printf '%s\n' "$line" >> master_install.sql
  fi
done < ../views/_ins.sql

echo '--  Post Install ---------------------------' >> master_install.sql
cat ks_tags_post_install.sql >> master_install.sql
echo '--  Seed Users -----------------------------' >> master_install.sql
cat ../conversion/seed_ks_users.sql >> master_install.sql

echo "Install file master_install.sql ready."
