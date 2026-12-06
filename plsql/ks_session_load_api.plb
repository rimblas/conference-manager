-- alter session set PLSQL_CCFLAGS='VERBOSE_OUTPUT:TRUE';
create or replace package body ks_session_load_api
is

--------------------------------------------------------------------------------
-- TYPES
/**
 * @type
 */

-- CONSTANTS
/**
 * @constant gc_scope_prefix: Standard logger package name
 * @constant gc_all_clob_columns: comma separeted list of columns that are clobs
 * @constant c_loaded_session_coll: Name of the collection created during the load session wizard
 * @column_names_t: is the table type for columns taken from the export file.
 * @c_max_errors_to_display: the maximum number of errors to display to the user.
 * @index_map_t: maps column numbers from the export file to column names in ks_full_session_load
*/
gc_scope_prefix      constant varchar2(31) := lower($$PLSQL_UNIT) || '.';
-- Staging columns that hold CLOB data. These are loaded CLOB-safe via
-- AS_READ_XLSX_CLOB instead of APEX_DATA_PARSER (whose COLnnn cap at 4000).
gc_all_clob_columns  constant varchar2(4000) := 'SESSION_ABSTRACT,BIO';
c_session_load_table constant varchar2(30) := 'KS_FULL_SESSION_LOAD';
c_loaded_session_coll constant varchar2 (30) := 'LOADED_SESSIONS';

c_max_errors_to_display constant number := 6;

type column_names_t is varray(4000) of varchar2(4000);

type index_map_t is table of varchar2(30) index by varchar2(10);



--==============================================================================
-- Function: add_error_check_continue
-- Purpose: Wrapper function for apex_error. It logs the error and if we've reached the threshold c_max_errors_to_display we return false.
--
-- Inputs:  p_message - message to be displayed
--          p_display_location - apex_error constant for display location
-- Output: whether we have crossed the c_max_errors_to_display threshold
-- Scope: Not publicly accessible
-- Errors: Logged and Raised.
-- Notes:
-- Author: Ben Shumway (Insum Solutions) - Oct/12/2017
--==============================================================================
function add_error_check_continue (p_message in varchar2,
                                   p_display_location in varchar2)
  return boolean
is
  l_scope ks_log.scope := 'add_error_check_continue';
  --l_params logger.tab_param;
begin
  --logger.append_param(l_params, 'p_message', p_message);
  --ks_log.append_param(l_params, 'p_display_location', p_display_location);
  ks_log.log('START', l_scope);

  apex_error.add_error(
            p_message => p_message
          , p_display_location => p_display_location
        );

  if apex_error.get_error_count >= c_max_errors_to_display
  then
    return false;
  else
    return true;
  end if;

exception
  when others then
    ks_log.log_error('Unhandled Exception', l_scope);
    raise;
end add_error_check_continue;




--==============================================================================
-- Function: check_continue
-- Purpose: Checks if we've reached the threshold c_max_errors_to_display. If so, then it returns false.
--
-- Inputs:  p_message - message to be displayed
--          p_display_location - apex_error constant for display location
-- Output: whether we have crossed the c_max_errors_to_display threshold
-- Scope: Not publicly accessible
-- Errors: Logged and Raised.
-- Notes:
-- Author: Ben Shumway (Insum Solutions) - Oct/12/2017
--==============================================================================
function check_continue
  return boolean
is
  l_scope ks_log.scope := 'check_continue';
  --l_params logger.tab_param;
begin
  --logger.append_param(l_params, 'p_message', p_message);
  --ks_log.append_param(l_params, 'p_display_location', p_display_location);
  ks_log.log('START', l_scope);


  if apex_error.get_error_count >= c_max_errors_to_display
  then
    return false;
  else
    return true;
  end if;

exception
  when others then
    ks_log.log_error('Unhandled Exception', l_scope);
    raise;
end check_continue;




--==============================================================================
-- Function: validate_uniqueness
-- Purpose:
--
-- Inputs:
-- Output:
-- Scope: Not publicly accessible
-- Errors: Logged and Raised.
-- Notes:
-- Author: Ben Shumway (Insum Solutions) - Oct/13/2017
--==============================================================================
function validate_uniqueness
  return boolean
is
  l_scope ks_log.scope := gc_scope_prefix || 'validate_uniqueness';

  l_count number;
  l_username varchar2(60);
begin
  ks_log.log('START', l_scope);

  l_username := v('APP_USER');

  -- In the flattened format a session repeats once per speaker, so duplicate
  -- session ids are expected. What must be unique is the (session, speaker)
  -- pair: the same Speaker Id must not appear twice on the same session.
  for row in (
    select external_sys_ref, speaker_guid
      from ks_full_session_load
     where app_user = l_username
     group by external_sys_ref, speaker_guid
    having count(*) > 1
  )
  loop
    if not add_error_check_continue(
        p_message => 'Speaker "' || row.speaker_guid || '" is listed more than once on session "' || row.external_sys_ref || '". Correct to continue.'
      , p_display_location => apex_error.c_inline_in_notification
    )
    then
      return false;
    end if;
  end loop;
  -- The session-level columns (incl. Owner) live only on the first/header row
  -- of each session's block, so every session must have exactly one such row.
  for row in (
    select external_sys_ref
      from ks_full_session_load
     where app_user = l_username
     group by external_sys_ref
    having count(case when owner is not null then 1 end) <> 1
  )
  loop
    if not add_error_check_continue(
        p_message => 'Session "' || row.external_sys_ref || '" must have exactly one header row with an Owner.'
      , p_display_location => apex_error.c_inline_in_notification
    )
    then
      return false;
    end if;
  end loop;

  if apex_error.get_error_count > 0
  then
    return false;
  end if;

  return true;
exception
  when others then
    ks_log.log_error('Unhandled Exception', l_scope);
    raise;
end validate_uniqueness;



--==============================================================================
-- Function: validate_not_null
-- Purpose:
--
-- Inputs:
-- Output:
-- Scope: Not publicly accessible
-- Errors: Logged and Raised.
-- Notes:
-- Author: Ben Shumway (Insum Solutions) - Oct/13/2017
--==============================================================================
function validate_not_null
  return boolean
is
  l_scope ks_log.scope := gc_scope_prefix || 'validate_not_null';
  l_username varchar2(60);
begin
  ks_log.log('START', l_scope);
  l_username := v('APP_USER');
  for row in (
    select title
      from ks_full_session_load
     where app_user = l_username
       and ( external_sys_ref is null
          or speaker_guid is null
        )
  )
  loop
    if not add_error_check_continue(
        p_message => 'Session "' || substr(row.title,1,20) || '" is missing a Session Id or a Speaker Id.'
      , p_display_location => apex_error.c_inline_in_notification
    )
    then
      return false;
    end if;
  end loop;
  -- Track lives on the header row only (null on the extra speaker rows), so
  -- check it there.
  for row in (
    select external_sys_ref || ':' || title name
      from ks_full_session_load
     where app_user = l_username
       and owner is not null
       and event_track_id is null
  )
  loop
    if not add_error_check_continue(
        p_message => 'Session "' || substr(row.name,1,20) || '" is missing a track.'
      , p_display_location => apex_error.c_inline_in_notification
    )
    then
      return false;
    end if;
  end loop;


  if apex_error.get_error_count > 0
  then
    return false;
  end if;

  ks_log.log('END', l_scope);

  return true;
exception
  when others then
    ks_log.log_error('Unhandled Exception', l_scope);
    raise;
end validate_not_null;



--==============================================================================
-- Function: validate_new_session
-- Purpose:
--
-- Inputs:
-- Output:
-- Scope: Not publicly accessible
-- Errors: Logged and Raised.
-- Notes:
-- Author: Ben Shumway (Insum Solutions) - Oct/13/2017
--==============================================================================
function validate_new_session(p_into_event_id varchar2)
  return boolean
is
  l_scope ks_log.scope := gc_scope_prefix || 'validate_new_session';
  l_username varchar2(60);
begin
  ks_log.log('START', l_scope);
  l_username := v('APP_USER');
  -- The flattened staging repeats each session once per speaker, so check the
  -- distinct Session Id (external_sys_ref) against existing sessions.
  for row in (
    select distinct sl.external_sys_ref
      from ks_full_session_load sl
         , ks_sessions s
     where sl.app_user = l_username
       and s.external_sys_ref = sl.external_sys_ref
       and s.event_id = p_into_event_id
  )
  loop
    if not add_error_check_continue(
        p_message => 'A session with Session Id "' || row.external_sys_ref || '" already exists for this event.'
      , p_display_location => apex_error.c_inline_in_notification
    )
    then
      return false;
    end if;
  end loop;


  if apex_error.get_error_count > 0
  then
    return false;
  end if;

  ks_log.log('END', l_scope);

  return true;
exception
  when others then
    ks_log.log_error('Unhandled Exception', l_scope);
    raise;
end validate_new_session;




--==============================================================================
-- Function: validate_correct_tracks
-- Purpose:
--
-- Inputs: p_into_event_id - the id of the event
-- Output:
-- Scope: Not publicly accessible
-- Errors: Logged and Raised.
-- Notes:
-- Author: Ben Shumway (Insum Solutions) - Oct/13/2017
--==============================================================================
function validate_correct_tracks(p_into_event_id varchar2)
  return boolean
is
  l_scope ks_log.scope := gc_scope_prefix || 'validate_correct_tracks';

  l_username varchar2(60);

begin
  ks_log.log('START', l_scope);

  l_username := v('APP_USER');

  --First check the track
  -- Sorry, ks_full_session_load.event_track_id is not an ID at all but a name!
  for row in (
    select distinct sl.event_track_id
      from ks_full_session_load sl
     where sl.app_user = l_username
       and sl.event_track_id not in (
        select name
          from ks_event_tracks
         where event_id = p_into_event_id
     )
  )
  loop
    if not add_error_check_continue(
        p_message => 'The track "'|| row.event_track_id ||'" does not exist for this event.'
      , p_display_location => apex_error.c_inline_in_notification
    )
    then
      ks_log.log('Missing track, Abort!', l_scope);
      return false;
    end if;
  end loop;
  ks_log.log('END', l_scope);

  return true;
exception
  when others then
    ks_log.log_error('Unhandled Exception', l_scope);
    raise;
end validate_correct_tracks;
--==============================================================================
-- Function: validate_data
-- Purpose: Runs validations checks on the data. This occurs after ks_full_session_load is loaded and it's columns are validated,
--             but before we have submitted it's data to the corresponding tables.
--
-- Inputs: p_into_event_id, the id the of the event
-- Output: whether the data is avalid or not
-- Scope: Publicly accessible
-- Errors: Logged and Raised.
-- Notes:
-- Author: Ben Shumway (Insum Solutions) - Oct/12/2017
--==============================================================================
function validate_data(p_into_event_id ks_event_tracks.event_id%TYPE)
  return boolean
is
  l_scope ks_log.scope := gc_scope_prefix || 'validate_data';

begin
  ks_log.log('START', l_scope);

  if not validate_uniqueness
  then
    if not check_continue then
      return false;
    end if;
  end if;
  if not validate_not_null
  then
    if not check_continue then
      return false;
    end if;
  end if;

  if not validate_new_session(p_into_event_id => p_into_event_id)
  then
    if not check_continue then
      return false;
    end if;
  end if;

  if not validate_correct_tracks(p_into_event_id => p_into_event_id)
  then
    if not check_continue then
      return false;
    end if;
  end if;


  if apex_error.get_error_count > 0
  then
    return false;
  end if;
  ks_log.log('END', l_scope);
  return true;
exception
  when others then
    ks_log.log_error('Unhandled Exception', l_scope);
    raise;
end validate_data;





--==============================================================================
-- Function: validate_column_names
-- Purpose: This makes sure that the first row of the .xlsx file contains row names FOR EACH column in ks_session_load (minus event_id, track_id, and app_user)
--
-- Inputs: p_column_names - varray of column names
-- Output: returns true if valid, false if invalid
-- Scope: Not  Publicly accessible
-- Errors: Logged and Raised.
-- Notes:
-- Author: Ben Shumway (Insum Solutions) - Oct/09/2017
--==============================================================================
function validate_column_names (p_column_names in column_names_t)
return boolean
is
  l_scope ks_log.scope := 'validate_column_names';
  --l_params logger.tab_param;
  type column_names_dict_t is table of varchar2(20) index by varchar2(4000);
  l_column_names_dict column_names_dict_t;

  i number := 0;
  idx varchar2(4000);
begin
  --logger.append_param(l_params, 'p_column_names', p_column_names);
  ks_log.log('START', l_scope);


  for row in (
    select trim(upper(lm.header_name)) header
      from ks_load_mapping lm
     where table_name = c_session_load_table
  )
  loop
    l_column_names_dict(row.header) := 'not_matched';
  end loop;
  for i in 1..p_column_names.count
  loop
      if not l_column_names_dict.exists(trim(upper(p_column_names(i))))
      then
        if not add_error_check_continue(p_message => 'The column "' || p_column_names(i) || '" does not match any column names specified in the instructions.'
                                     ,  p_display_location => apex_error.c_inline_in_notification
                            )
        then
          return false;
        end if;
      else
        l_column_names_dict(trim(upper(p_column_names(i)))) := 'matched';
      end if;
  end loop;
  ks_log.log('before l_column_names_dict loop', l_scope);
  idx := l_column_names_dict.first;
  while idx is not null
  loop
    if l_column_names_dict(idx) = 'not_matched'
    then
      ks_log.log('Not matched l_column_names_dict(' || idx || '):', l_scope);
      if not add_error_check_continue(p_message => 'The column "' || initcap(idx) || '", was not found in the file. Please ensure this column exists in the file.'
                       ,  p_display_location => apex_error.c_inline_in_notification
                            )
       then
        return false;
       end if;
    end if;
    idx := l_column_names_dict.next(idx);
  end loop;
  ks_log.log('after l_column_names_dict loop. Errors:' || apex_error.get_error_count, l_scope);
  if apex_error.get_error_count > 0 then
    return false;
  else
    return true;
  end if;
exception
  when others then
    ks_log.log('Unhandled Exception', l_scope);
    raise;
end validate_column_names;
--==============================================================================
-- Function: validate_column_order
-- Purpose: validates that the columns provided in the export file are in the correct order
--
-- Inputs:  p_column_names - an array of colum names
-- Output: returns true if valid, false if invalid
-- Scope: Not Publicly accessible
-- Errors: Logged and Raised.
-- Notes: THIS FUNCTION IS NOT USED - the function works, but turned out to not be useful.
-- Author: Ben Shumway (Insum Solutions) - Oct/11/2017
--==============================================================================
function validate_column_order (p_column_names in column_names_t)
  return boolean
is
  l_scope ks_log.scope := 'validate_column_order';
  --l_params logger.tab_param;
  l_idx number := 1;
  l_columns_in_their_order varchar2(4000);
begin
  --logger.append_param(l_params, 'p_column_names', p_column_names);
  ks_log.log('START', l_scope);
  for row in (select trim(upper(lm.header_name)) header_name,
                     display_seq
              from ks_load_mapping lm
             where 1=1
            and table_name = c_session_load_table
            and lm.to_column_name is not null
            order by lm.display_seq
            )
  loop
    if p_column_names(row.display_seq) != row.header_name
    then
      select listagg(lm.header_name, ', ') within group (order by lm.display_seq) value
        into l_columns_in_their_order
        from ks_load_mapping lm
        where 1=1
          and table_name = c_session_load_table;
        apex_error.add_error(
                  p_message => 'The columns in the export file are in an incorrect order. The proper order is: ' ||
                                  l_columns_in_their_order || '. At least this column is out of order: ' || p_column_names(l_idx)
                , p_display_location => apex_error.c_inline_in_notification
              );
      --This is a big error (lots of text), so exit here regardless of number of errors.
      return false;
    end if;
  end loop;
  return true;
exception
  when others then
    ks_log.log('Unhandled Exception', l_scope);
    raise;
end validate_column_order;
--==============================================================================
-- Procedure: init_index_map
-- Purpose: After the column names have been validated from the file,
--            we need to map which columns headers in the export go to which columns in ks_full_session_load
-- ASSUMPTION(S): Column names are valid, and there aren't any missing
-- Inputs:  l_column_names - column names from the import file
--          l_cells - the final table we will create our view from.
-- Output:
-- Scope: Not Publicly accessible
-- Errors: Logged and Raised.
-- Notes:
-- Author: Ben Shumway (Insum Solutions) - Oct/11/2017
--==============================================================================
procedure init_index_map ( p_index_map in out nocopy index_map_t)
is
  l_scope ks_log.scope := gc_scope_prefix || 'init_index_map';
  --l_params logger.tab_param;
  l_index pls_integer;
begin
  --logger.append_param(l_params, 'l_column_names', l_column_names);
  ks_log.log('START', l_scope);
  for row in (
    select m.to_column_name
         , m.display_seq
      from ks_load_mapping m
     where m.table_name = c_session_load_table
     order by m.display_seq
  )
  loop
    p_index_map(p_index_map.count + 1) := nvl(row.to_column_name, '- not mapped -');
    ks_log.log('mapped: ' || p_index_map.count || ' to '  || row.to_column_name, l_scope);
  end loop;
  ks_log.log('map size: ' || p_index_map.count, l_scope);
  $IF $$VERBOSE_OUTPUT $THEN
  l_index := p_index_map.first;
  while l_index is not null
  loop
    ks_log.log('p_index_map(' || l_index ||'): ' || p_index_map(l_index), l_scope);
    l_index := p_index_map.next(l_index);
  end loop;
  $END
  ks_log.log('END', l_scope);
exception
  when others then
    ks_log.log('Unhandled Exception', l_scope);
    raise;
end init_index_map;
--==============================================================================
-- Function: dedupe_stringlist
-- Purpose: Dedupes strings in a list of string
--
-- Inputs:  p_string - delimited string to be deduped
--          p_delimiter - delimiter
-- Output: deduped string, delimited by  delimiter
-- Scope: Not publicly accessible
-- Errors: Logged and Raised.
-- Notes:
-- Author: K Cannell (THTech for ODTUF) - Nov/02/2021
--==============================================================================
function dedupe_stringlist (p_string IN VARCHAR2, p_in_delimiter IN VARCHAR2) RETURN VARCHAR2
AS
 lt_stringtable apex_t_varchar2;
 l_outstring VARCHAR2(4000);
begin
select distinct column_value
   BULK COLLECT INTO lt_stringtable
   FROM  TABLE( APEX_STRING.SPLIT( p_string, p_in_delimiter) );

 l_outstring := APEX_STRING.JOIN( lt_stringtable, ':');
 return l_outstring;
end;



/**
 * Load data from xlsx into appropriate collection for parsing. All data is
 * loaded to into the session APP_USER
 *
 * @example
 *
 * @issue
 *
 * @author Ben Shumway (Insum Solutions)
 * @created Oct/09/2017
 * @param p_xlsx blob with all data
 *
 * @updated Oct 2020 jrimblas  Session Length added
 * @updated Oct/30/2021 kcannell (ODTUG/THTechnology) Personas added
 */
procedure load_xlsx_data (
    p_xlsx      in blob
  , p_username  in varchar2 default v('APP_USER')
)
is
  l_scope ks_log.scope := gc_scope_prefix || 'load_xlsx_data';

  -- Raw header row (row 1) from the file, read via AS_READ_XLSX_CLOB and
  -- indexed by column position. Fed to validate_column_names.
  l_column_names column_names_t := column_names_t();

  -- All cells from AS_READ_XLSX_CLOB. Used for the header row and for the CLOB
  -- columns only; the non-CLOB columns are loaded via APEX_DATA_PARSER.
  l_cells as_read_xlsx_clob.tp_all_cells;

  -- Maps a CLOB column's file position (col_nr = display_seq) to its staging
  -- column name, derived from ks_load_mapping + gc_all_clob_columns.
  type clob_col_t is table of varchar2(30) index by pls_integer;
  l_clob_cols clob_col_t;

  l_insert_cols clob;
  l_select_list clob;
  l_sql         clob;
begin
  ks_log.log('BEGIN', l_scope);

  -- Read the whole file once. We need row 1 (the headers) and, later, the two
  -- CLOB columns in full. AS_READ_XLSX_CLOB returns string_val as a CLOB, so it
  -- avoids the 4000-byte limit of the APEX_DATA_PARSER output columns.
  select *
    bulk collect into l_cells
    from table(AS_READ_XLSX_CLOB.read(p_xlsx => p_xlsx))
   order by row_nr, col_nr;

  -- Build the header list from row 1, indexed by column position (col_nr).
  for i in 1 .. l_cells.count loop
    exit when l_cells(i).row_nr > 1;
    while l_column_names.count < l_cells(i).col_nr loop
      l_column_names.extend;
    end loop;
    l_column_names(l_cells(i).col_nr) := trim(upper(cast(l_cells(i).string_val as varchar2)));
  end loop;

  -- Validate the file headers against ks_load_mapping.
  if not ks_session_load_api.validate_column_names(l_column_names) then
    return;
  end if;

  -- Identify the CLOB columns (file position -> staging column name).
  for m in (
    select display_seq, lower(to_column_name) to_column_name
      from ks_load_mapping
     where table_name = c_session_load_table
       and to_column_name is not null
       and instr(',' || gc_all_clob_columns || ',', ',' || upper(to_column_name) || ',') > 0
  ) loop
    l_clob_cols(m.display_seq) := m.to_column_name;
  end loop;

  -- Build the data-driven INSERT .. SELECT for the NON-CLOB columns. Each
  -- mapped header's file position (display_seq) becomes the matching
  -- APEX_DATA_PARSER COLnnn, so the column list is driven entirely by
  -- ks_load_mapping - no hardcoded chain.
  for m in (
    select display_seq, lower(to_column_name) to_column_name
      from ks_load_mapping
     where table_name = c_session_load_table
       and to_column_name is not null
       and instr(',' || gc_all_clob_columns || ',', ',' || upper(to_column_name) || ',') = 0
     order by display_seq
  ) loop
    l_insert_cols := l_insert_cols || ', ' || m.to_column_name;
    l_select_list := l_select_list || ', t.col' || to_char(m.display_seq, 'FM000');
  end loop;

  ks_log.log('Removing previous load data (if present)', l_scope);
  delete from ks_full_session_load where app_user = p_username;

  -- APEX_DATA_PARSER returns the header row as line_number 1; data starts at 2,
  -- and line_number equals the xlsx row_nr, so load_seq := line_number keeps
  -- the file order and lines up with the AS_READ_XLSX_CLOB cells below.
  ks_log.log('Inserting into ks_full_session_load (non-CLOB columns)', l_scope);
  l_sql :=
    'insert into ks_full_session_load (app_user, load_seq' || l_insert_cols || ')' || chr(10) ||
    'select :b_user, t.line_number' || l_select_list || chr(10) ||
    '  from table(apex_data_parser.parse(' ||
         'p_content => :b_xlsx' ||
       ', p_file_name => ''sessions.xlsx''' ||
       ', p_detect_data_types => ''N'')) t' || chr(10) ||
    ' where t.line_number > 1';
  execute immediate l_sql using p_username, p_xlsx;

  -- Second pass: fill the CLOB columns CLOB-safe from the cells already read,
  -- matching by load_seq (= parser line_number = xlsx row_nr).
  ks_log.log('Populating CLOB columns', l_scope);
  for i in 1 .. l_cells.count loop
    if l_cells(i).row_nr > 1
       and l_clob_cols.exists(l_cells(i).col_nr)
       and l_cells(i).string_val is not null
    then
      execute immediate
        'update ks_full_session_load set ' || l_clob_cols(l_cells(i).col_nr) ||
        ' = :v where app_user = :u and load_seq = :s'
        using l_cells(i).string_val, p_username, l_cells(i).row_nr;
    end if;
  end loop;

  ks_log.log('END', l_scope);
exception
  when others then
    ks_log.log('ERROR ', l_scope);
    raise;
end load_xlsx_data;
/**
 *
 *
 * @example
 *  ks_session_load_api.load_sessions(
 *      p_event_id   => :P5040_EVENT_ID
 *    , x_load_count => :P5041_ROW_COUNT
 *  );
 *
 * @issue
 *
 * @author Jorge Rimblas
 * @created January 6, 2018
 * @param p_event_id
 * @param p_username (optional)
 * @param x_load_count - final load count
 * @return
 */
procedure load_sessions (
    p_event_id   in ks_events.id%TYPE
  , p_username   in varchar2 default v('APP_USER')
  , x_load_count in out number
)
is
  l_scope  ks_log.scope := gc_scope_prefix || 'load_sessions';
begin
  ks_log.log('BEGIN', l_scope);

  ----------------------------------------------------------------------------
  -- 1) One ks_sessions row per distinct session (external_sys_ref). The
  --    session-level values are taken from that session's primary/owner
  --    speaker row (rn = 1: the row whose email matches the Owner Email,
  --    else the first row by load_seq).
  ----------------------------------------------------------------------------
  insert into ks_sessions(
      event_id
    , event_track_id
    , external_sys_ref
    , session_num
    , session_type
    , title
    , presenter
    , company
    , presenter_email
    , session_abstract
    , session_summary
    , target_audience
    , presented_before_ind
    , presented_before_where
    , video_link
    , contains_demo_ind
    , webinar_willing_ind
    , presenter_biography
    , submission_date
    , notes
    , session_length
    , minutes
   )
  -- The flattened export puts the session-level columns (Owner, Title, Track,
  -- Description, dates, ...) only on the FIRST row of each session; the extra
  -- speaker rows carry just the speaker block. So the session comes from that
  -- single header row (the one row per session where Owner is populated).
  select p_event_id
       , e.id
       , substr(h.external_sys_ref, 1, 20)
       , to_number(regexp_substr(h.external_sys_ref, '\d+'))
       , substr(h.session_type, 1, 500)
       , substr(h.title, 1, 500)
       , substr(h.owner, 1, 500)
       , substr(h.company, 1, 500)
       , substr(h.owner_email, 1, 500)
       , h.session_abstract
       , substr(h.session_summary, 1, 4000)
       , substr(h.target_audience, 1, 60)
       , case when h.session_material is null then 'N'
              when instr(upper(h.session_material), 'NEVER PRESENTED') > 0 then 'N'
              else 'Y'
         end
       , substr(
           nullif(
             trim( chr(10) from
                 nvl2(h.experience,       'Experience: '  || h.experience       || chr(10), '')
               || nvl2(h.session_material, 'Material: '    || h.session_material || chr(10), '')
               || nvl2(h.mentorship,       'Mentorship: '  || h.mentorship,                 '')
             )
           , '')
         , 1, 4000)
       , substr(h.video_link, 1, 4000)
       , case when lower(trim(h.contains_demo_ind)) in ('y','yes','true','1') then 'Y' else 'N' end
       , case when lower(trim(h.webinar_willing_ind)) in ('y','yes','true','1') then 'Y' else 'N' end
       , null   -- presenter_biography is set from the primary presenter in step 6
       , coalesce(
           to_date(h.submission_date default null on conversion error, 'DD Mon YYYY HH12:MI AM', 'NLS_DATE_LANGUAGE=AMERICAN')
         , sysdate)
       , substr(h.notes, 1, 4000)
       , substr(h.session_type, 1, 500)
       , to_number(regexp_substr(h.session_type, '\d+', 1,
                     case when regexp_count(h.session_type, '\d+') >= 2 then 2 else 1 end))
    from ks_full_session_load h
         left outer join ks_event_tracks e
           on e.name = h.event_track_id
          and e.event_id = p_event_id
   where h.app_user = p_username
     and h.owner is not null;   -- the per-session header row
  x_load_count := SQL%ROWCOUNT;

  ----------------------------------------------------------------------------
  -- 2) Presenter directory: one row per distinct (event, speaker_guid). The
  --    file carries no per-speaker company; Oracle / First-Time describe the
  --    owner and are attached to the primary presenter in step 6.
  ----------------------------------------------------------------------------
  insert into ks_presenters(
      event_id
    , speaker_guid
    , first_name
    , last_name
    , full_name
    , email
    , tagline
    , bio
    , linkedin
    , facebook
    , profile_picture
    , company
    , oracle_ind
    , first_time_presenter_ind
   )
  with ranked as (
    select f.*
         , row_number() over (partition by f.speaker_guid order by f.load_seq) rn
      from ks_full_session_load f
     where f.app_user = p_username
       and f.speaker_guid is not null
  )
  select p_event_id
       , substr(s.speaker_guid, 1, 36)
       , substr(s.first_name, 1, 500)
       , substr(s.last_name, 1, 500)
       , substr(trim(s.first_name || ' ' || s.last_name), 1, 1000)
       , substr(s.speaker_email, 1, 500)
       , substr(s.tagline, 1, 1000)
       , s.bio
       , substr(s.linkedin, 1, 4000)
       , substr(s.facebook, 1, 4000)
       , substr(s.profile_picture, 1, 4000)
       , null
       , null
       , null
    from ranked s
   where s.rn = 1;

  ----------------------------------------------------------------------------
  -- 3) Links: one row per (session, speaker). presenter_seq puts the owner
  --    first (matched by Owner Email, else Owner name, else the first row),
  --    then the rest in file order. Owner columns live only on the header
  --    row, so MAX() spreads them across the session before matching.
  ----------------------------------------------------------------------------
  insert into ks_session_presenters(session_id, presenter_id, presenter_seq)
  with base as (
    select f.*
         , max(f.owner)       over (partition by f.external_sys_ref) sess_owner
         , max(f.owner_email) over (partition by f.external_sys_ref) sess_owner_email
      from ks_full_session_load f
     where f.app_user = p_username
  )
  select se.id
       , pr.id
       , row_number() over (
           partition by b.external_sys_ref
           order by case
                      when b.speaker_email is not null
                       and lower(trim(b.speaker_email)) = lower(trim(b.sess_owner_email)) then 0
                      when lower(regexp_replace(trim(b.first_name || ' ' || b.last_name), '\s+', ' '))
                         = lower(regexp_replace(trim(b.sess_owner), '\s+', ' ')) then 1
                      else 2
                    end
                  , b.load_seq
         )
    from base b
    join ks_sessions se
      on se.event_id = p_event_id
     and se.external_sys_ref = substr(b.external_sys_ref, 1, 20)
    join ks_presenters pr
      on pr.event_id = p_event_id
     and pr.speaker_guid = b.speaker_guid;

  ----------------------------------------------------------------------------
  -- 4) Primary presenter = the link with seq 1.
  ----------------------------------------------------------------------------
  update ks_sessions se
     set se.primary_presenter_id = (
           select sp.presenter_id
             from ks_session_presenters sp
            where sp.session_id = se.id
              and sp.presenter_seq = 1
         )
       , se.presenter_user_id = (
           select to_char(sp.presenter_id)
             from ks_session_presenters sp
            where sp.session_id = se.id
              and sp.presenter_seq = 1
         )
   where se.event_id = p_event_id
     and exists (select 1 from ks_session_presenters sp where sp.session_id = se.id);

  ----------------------------------------------------------------------------
  -- 5) Backward compatibility: co_presenter = first non-primary presenter
  --    (link seq 2). co_presenter_company stays null (not in the file).
  ----------------------------------------------------------------------------
  update ks_sessions se
     set se.co_presenter = (
           select pr.full_name
             from ks_session_presenters sp
                , ks_presenters pr
            where sp.session_id = se.id
              and sp.presenter_id = pr.id
              and sp.presenter_seq = 2
         )
       , se.co_presenter_user_id = (
           select to_char(sp.presenter_id)
             from ks_session_presenters sp
            where sp.session_id = se.id
              and sp.presenter_seq = 2
         )
   where se.event_id = p_event_id
     and exists (select 1 from ks_session_presenters sp where sp.session_id = se.id and sp.presenter_seq = 2);

  ----------------------------------------------------------------------------
  -- 6) Owner-sourced attributes: the primary presenter's biography, and the
  --    owner's Oracle / First-Time flags (carried on the header row).
  ----------------------------------------------------------------------------
  update ks_sessions se
     set se.presenter_biography = (
           select pr.bio from ks_presenters pr where pr.id = se.primary_presenter_id )
   where se.event_id = p_event_id
     and se.primary_presenter_id is not null;

  update ks_presenters pr
     set ( oracle_ind, first_time_presenter_ind ) = (
           select max(case when lower(trim(h.oracle_ind)) in ('y','yes','true','1') then 'Y'
                           when h.oracle_ind is null then null else 'N' end)
                , max(case when lower(trim(h.first_time_ind)) in ('y','yes','true','1') then 'Y'
                           when h.first_time_ind is null then null else 'N' end)
             from ks_sessions se
                , ks_full_session_load h
            where se.primary_presenter_id = pr.id
              and se.event_id = p_event_id
              and h.app_user = p_username
              and h.owner is not null
              and substr(h.external_sys_ref, 1, 20) = se.external_sys_ref )
   where pr.event_id = p_event_id
     and exists ( select 1 from ks_sessions se
                   where se.primary_presenter_id = pr.id and se.event_id = p_event_id );

  ks_log.log('END', l_scope);
  exception
    when OTHERS then
      ks_log.log_error('Unhandled Exception', l_scope);
      raise;
end load_sessions;
/**
 * Process to purge votes, sessions and tags from and event and/or track.
 *
 * @example
 *
 * @issue
 *
 * @author Guillermo Hernandez
 * @created October 25, 2017
 * @param p_event_id id of the specific event.
 * @param p_track_id id of a specific track.
 * @param p_votes_only_ind to specify that only votes should be deleted.
 * @param p_force_ind to force the execution of the process even when votes
 *                    are present.
 */
procedure purge_event(
  p_event_id          in ks_sessions.event_id%TYPE
  , p_track_id        in ks_sessions.event_track_id%TYPE default null
  , p_votes_only_ind  in varchar2
  , p_force_ind       in varchar2
)
is
  l_scope  ks_log.scope := gc_scope_prefix || 'purge_event';
  no_action exception;
  l_votes_count number := 0;
begin
  ks_log.log('BEGIN', l_scope);
  -- This count is for pretection.
  -- We don't want to delete when there are votes present.
  select count(1)
    into l_votes_count
    from ks_session_votes v
       , ks_sessions s
   where v.session_id = s.id
     and s.event_id = p_event_id
     and (p_track_id is null or s.event_track_id = p_track_id)
     and p_votes_only_ind = 'N';
  if l_votes_count > 0 then
    -- if this parameter equals No 'N' then the process raises an error indicating no action will be done.
    raise no_action;
  end if;
  -- Delete the votes when the user selects "Votes Only" or "Force Purge"
  delete
    from ks_session_votes v
   where v.session_id in (
      select ss.id
        from ks_sessions ss
       where ss.event_id = p_event_id
         and (p_track_id is null or ss.event_track_id = p_track_id)
   )
     and (p_votes_only_ind = 'Y' or p_force_ind = 'Y');
  -- Only delete sessions when the there are no votes and user selected Votes Only
  -- OR
  -- Delete when user selected "Force Purge"
  delete
    from ks_sessions
   where event_id = p_event_id
     and (p_track_id is null or event_track_id = p_track_id)
     and ( (l_votes_count = 0 and p_votes_only_ind = 'N')
         or p_force_ind = 'Y'
       );
  -- Remove presenters that are no longer linked to any session. Their
  -- ks_session_presenters rows were removed by the ON DELETE CASCADE when the
  -- sessions above were deleted; a presenter who still presents in a session
  -- that survived the purge is kept. This lets a purge + reload re-insert the
  -- presenters without hitting the (event_id, speaker_guid) unique key.
  delete
    from ks_presenters pr
   where pr.event_id = p_event_id
     and not exists (
           select 1 from ks_session_presenters sp where sp.presenter_id = pr.id);
  -- Remove unused tags after the "delete ks_sessions"
  --   When the there are no votes and user selected Votes Only
  --   OR
  --   Delete when user selected "Force Purge"
  delete
    from ks_tag_type_sums ts
   where exists (
    select 1
     from ks_tag_type_sums s
        , ks_event_tracks t
    where s.content_type = 'SESSION' || ':' || t.id
      and s.tag_count = 0
      and s.rowid = ts.rowid
      and t.event_id = p_event_id
      and (p_track_id is null or t.id = p_track_id)
   )
    and ( (l_votes_count = 0 and p_votes_only_ind = 'N')
        or p_force_ind = 'Y'
      );
  ks_log.log('END', l_scope);
  exception
    when no_action then
      raise_application_error (-20000,'Votes are present. Purge action aborted.');

end purge_event;
/**
 * Create collection session loaded having
 *    - The name of the track
 *    - The number of loaded sessions by track
 *    - The checked flag (set Y by default)
 *
 * @example
 *
 * @issue
 *
 * @author Juan Wall (Insum Solutions)
 * @created Nov/07/2019
 * @param
 */
procedure create_loaded_session_coll (
    p_event_id   in ks_events.id%TYPE
  , p_username   in varchar2 default v('APP_USER')
)
is
  l_scope ks_log.scope := gc_scope_prefix || 'create_loaded_session_coll';
  l_sql varchar2 (32000);
  l_param_names apex_application_global.vc_arr2;
  l_param_values apex_application_global.vc_arr2;
begin
  ks_log.log('START', l_scope);

  l_sql := q'[select e.id track_id
          ,count(*) session_count
          ,null
          ,null
          ,null
          ,null
          ,null
          ,null
          ,null
          ,null
          ,s.event_track_id track_name
          ,'Y' notify_ind
  from    ks_full_session_load s
  left    outer join ks_event_tracks e
  on      s.event_track_id = e.name
  and     e.event_id = :p_event_id
  where   s.app_user = :p_username
  and     s.owner is not null
  group   by s.event_track_id
         ,e.id]';
  if apex_collection.collection_exists (p_collection_name => c_loaded_session_coll) then
    apex_collection.delete_collection (p_collection_name  => c_loaded_session_coll);
  end if;
  l_param_names(l_param_names.count + 1) := 'p_event_id';
  l_param_values(l_param_values.count + 1) := p_event_id;

  l_param_names(l_param_names.count + 1) := 'p_username';
  l_param_values(l_param_values.count + 1) := p_username;
  apex_collection.create_collection_from_queryb2 (
    p_collection_name => c_loaded_session_coll
   ,p_query           => l_sql
   ,p_names           => l_param_names
   ,p_values          => l_param_values
  );
  ks_log.log('END', l_scope);
exception
  when others then
    ks_log.log('Unhandled Exception', l_scope);
    raise;
end create_loaded_session_coll;
/**
 * Toggle the notification status of a loaded track
 *
 * @example
 *
 * @issue
 *
 * @author Juan Wall (Insum Solutions)
 * @created Nov/08/2019
 * @param p_seq_id position in the collection
 * @param p_notification_ind Y|N
 */
procedure toggle_track_notification(p_seq_id in number)
is
  l_scope ks_log.scope := gc_scope_prefix || 'toggle_track_notification';
  l_notification_ind varchar2(1);
begin
  ks_log.log('START', l_scope);
  ks_log.log('p_seq_id:' || p_seq_id, l_scope);

  -- Get the new value
  select decode(notify_ind, 'Y', 'N', 'Y')
    into l_notification_ind
    from ks_session_load_coll_v
   where seq_id = p_seq_id;
  ks_log.log('l_notification_ind:' || l_notification_ind, l_scope);
  apex_collection.update_member_attribute  (
      p_collection_name => c_loaded_session_coll
    , p_seq => p_seq_id
    , p_attr_number => 2
    , p_attr_value  => l_notification_ind
  );
  ks_log.log('END', l_scope);
exception
  when others then
    ks_log.log('Unhandled Exception:' || sqlerrm, l_scope);
    raise;
end toggle_track_notification;
end ks_session_load_api;
/
