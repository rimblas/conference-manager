
# Unreleased

## Changes and Enhancements
* Flattened (Sessionize) session import: one row per session+speaker, with
  multiple presenters per session.
* New per-event presenter directory `ks_presenters` (keyed by the file's
  Speaker Id GUID) and session link table `ks_session_presenters`.
* `ks_sessions.primary_presenter_id` identifies the primary presenter;
  `co_presenter` is still populated (first non-primary) for backward
  compatibility.
* `ks_sessions_v` now exposes `presenters_list` (full ordered presenter list)
  with a fallback to `presenter`/`co_presenter` for legacy events.

## Small Technical Changes
* `ks_load_mapping` + `ks_full_session_load` reworked for the flattened columns;
  previous mapping/DDL archived under `archive/`.
* `ks_session_load_api.load_xlsx_data` now parses non-CLOB columns with
  `APEX_DATA_PARSER` driven by `ks_load_mapping`, and loads the CLOB columns
  (`Description`, `Bio`) CLOB-safe via `AS_READ_XLSX_CLOB`.
* Upgrade script: `release/upgrade_flattened_sessions.sql`. utPLSQL suite under
  `test/`.


# v3.0.0 | Kscope19

## Changes and Enhancements
* Change "Blind Voting" to "Public Voting" (#17)
* Ability to specify an Event Admins (#3)

## Bug Fixes
* 


# v2.0.6

## Changes and Enhancements
* Added ACE Level badge and "presented before" information to Session IR and Modal details.


# v2.0.5

## Changes and Enhancements
* Added ability for Admin to move sessions to a different track

## Small Technical Changes
* New large visual "Check" mark to indicate you have voted
* Security enhancements on p2


# v2.0.4

## Changes and Enhancements
* Fixed issue on Voting App where long abstracts would fail the report
* Don’t show events that ended more than 6 months ago.

## Small Technical Changes
* epm added to the "token_exceptions" list
* Speed for Tokenizer and Token Replacement.
* Speed for Data Load


# v2.0.3

## Changes and Enhancements
* Full Summary & Abstract are now included in the “Additional” section.
* "Summary?" & "Abstract?" icon columns are searched if included in the report.
* Enhancements for censored words


# v2.0.2

## Changes and Enhancements
* New report: All Sessions Report (with cross track priviledges)
* New report: Presenters with Multiple Sessions
* Submission Date is now loaded
* Submission Video is now more prominent and displayed for Committee voters
* Changes and enhancements to XLS sesison load

## Small Technical Changes
* Session should be unique by event


# v2.0.1

## Voting App: Changes and Enhancements
* Session "Summary" and "Abstract" are now available columns in the session list.
* Committee Members can now opt to hide speaker and company information (Go to Preferences)
* By Popular demand: "Voting Region" has now been relocated to the top of the screen.
* When present, Co-Presenter is now displayed right below the Presenter

## Content Selection App: Changes and Enhancements
* Session "Summary" and "Abstract" are now available columns in the session list.

# v2.0.0
* Brand New Voting App!
* Ability to define track teams with track owners and track viewers.
* Ability to define voting roles: Committee Voters and Blind/Public Voters 

# v1.0.0
Initial release: Includes review app