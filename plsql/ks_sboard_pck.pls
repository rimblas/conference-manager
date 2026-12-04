create or replace package ks_sboard_pck 
is 
 
   c_sb_eventid_kscope24   constant ks_sboard_raw_json.sb_eventid%type := 4507; 
   c_sb_eventid_kscope25   constant ks_sboard_raw_json.sb_eventid%type := 5136; 
   c_sb_eventid_kscope26   constant ks_sboard_raw_json.sb_eventid%type := 5866; 
 
   -- 

    procedure setup_session_error_table;
    
   procedure get_endpoint_raw_json ( 
      p_sb_eventid   in ks_sboard_raw_json.sb_eventid%type 
    , p_endpoint  in ks_sboard_raw_json.endpoint%type 
   ); 
 
   procedure get_all_raw_json( 
      p_sb_eventid   in ks_sboard_raw_json.sb_eventid%type 
   ); 
    
   -- 
    
   procedure merge_rooms( 
      p_sb_eventid   in ks_sboard_raw_json.sb_eventid%type 
   ); 
    
   procedure merge_levels( 
      p_sb_eventid   in ks_sboard_raw_json.sb_eventid%type 
   ); 
    
   procedure merge_tags( 
      p_sb_eventid   in ks_sboard_raw_json.sb_eventid%type 
   ); 
    
   procedure merge_formats( 
      p_sb_eventid   in ks_sboard_raw_json.sb_eventid%type 
   ); 
    
   procedure merge_speakers( 
      p_sb_eventid   in ks_sboard_raw_json.sb_eventid%type 
   ); 
    
   procedure merge_sessions( 
      p_sb_eventid   in ks_sboard_raw_json.sb_eventid%type 
   ); 
    
   procedure merge_files( 
      p_sb_eventid   in ks_sboard_raw_json.sb_eventid%type 
   ); 
    
   procedure merge_all( 
      p_sb_eventid   in ks_sboard_raw_json.sb_eventid%type 
   ); 
    
   -- 
    
   procedure get_and_merge_all( 
      p_sb_eventid   in ks_sboard_raw_json.sb_eventid%type 
   ); 
   
   --
   /*
   procedure postmerge_slots( 
      p_sb_eventid   in ks_sboard_raw_json.sb_eventid%type 
   ); 
    
   procedure postmerge_gridslots( 
      p_sb_eventid   in ks_sboard_raw_json.sb_eventid%type 
   ); 
   */

   procedure postmerge_sessiontypes( 
      p_sb_eventid   in ks_sboard_raw_json.sb_eventid%type 
   ); 
    
   procedure postmerge_audiences( 
      p_sb_eventid   in ks_sboard_raw_json.sb_eventid%type 
   ); 
    
   procedure postmerge_companies( 
      p_sb_eventid   in ks_sboard_raw_json.sb_eventid%type 
   ); 
    
   procedure postmerge_tags_used( 
      p_sb_eventid   in ks_sboard_raw_json.sb_eventid%type 
   ); 

   -- 
    
   procedure postmerge_all( 
      p_sb_eventid   in ks_sboard_raw_json.sb_eventid%type 
   ); 

   -- 
    
   procedure refresh_ks_sessions( 
      p_sb_eventid   in ks_sboard_raw_json.sb_eventid%type 
   );
   
   procedure refresh_ks_users( 
      p_sb_eventid   in ks_sboard_raw_json.sb_eventid%type 
   );
   
   --
   
   procedure refresh_ks_all( 
      p_sb_eventid   in ks_sboard_raw_json.sb_eventid%type 
   );
   
   --
   
   -- COMMITS !!
   procedure refresh_all_action( 
      p_sb_eventid   in ks_sboard_raw_json.sb_eventid%type default null
   ); 

end ks_sboard_pck;
/