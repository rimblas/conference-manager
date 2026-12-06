# Archive

Point-in-time copies of files that were replaced when the session-load pipeline
was migrated from the legacy ODTUG "all sessions" export to the Sessionize-style
**flattened** export (ODTUG KScope27, exported 2026-12-04).

| Archived file | Replaces | Why |
|---|---|---|
| `seed_ks_load_mapping_2026-12-04.sql` | `conversion/seed_ks_load_mapping.sql` | The old mapping targeted the 56-column ODTUG "all sessions" layout (one row per session, two presenter slots). The flattened file has a different 33-column layout (one row per session+speaker). |
| `ks_full_session_load_2026-12-04.sql` | `install/ks_full_session_load.sql` | The old staging table carried ODTUG-only columns (persona set, tags, sub_category, ace_level, session_length). The flattened loader uses a new column set and preserves `Description`/`Bio` as CLOBs. |

These files are kept for reference and for reloading historical ODTUG-format
exports. They are not part of the install or release path.
