prompt Seed ks_load_mapping

-- Exported from ODTUG.KS_LOAD_MAPPING via Object Browser.
-- Identity and audit columns use their database defaults.
-- Replaces the mapping configuration with the exported 63 rows.
set define off

delete from ks_load_mapping;

insert into ks_load_mapping (table_name, display_seq, to_column_name, header_name) values ('KS_FULL_SESSION_LOAD', 10, 'SESSION_NUM', 'Session Number');
insert into ks_load_mapping (table_name, display_seq, to_column_name, header_name) values ('KS_FULL_SESSION_LOAD', 20, 'TITLE', 'Session Title');
insert into ks_load_mapping (table_name, display_seq, to_column_name, header_name) values ('KS_FULL_SESSION_LOAD', 30, null, 'Session Title Link');
insert into ks_load_mapping (table_name, display_seq, to_column_name, header_name) values ('KS_FULL_SESSION_LOAD', 40, 'EVENT_TRACK_ID', 'Track');
insert into ks_load_mapping (table_name, display_seq, to_column_name, header_name) values ('KS_FULL_SESSION_LOAD', 50, 'SUB_CATEGORY', 'Sub-Categorization');
insert into ks_load_mapping (table_name, display_seq, to_column_name, header_name) values ('KS_FULL_SESSION_LOAD', 60, 'SESSION_TYPE', 'Session Type');
insert into ks_load_mapping (table_name, display_seq, to_column_name, header_name) values ('KS_FULL_SESSION_LOAD', 70, null, 'Role:Submitter Full Name');
insert into ks_load_mapping (table_name, display_seq, to_column_name, header_name) values ('KS_FULL_SESSION_LOAD', 80, null, 'Session Status');
insert into ks_load_mapping (table_name, display_seq, to_column_name, header_name) values ('KS_FULL_SESSION_LOAD', 90, null, 'All roles');
insert into ks_load_mapping (table_name, display_seq, to_column_name, header_name) values ('KS_FULL_SESSION_LOAD', 100, null, 'All roles (with line break)');
insert into ks_load_mapping (table_name, display_seq, to_column_name, header_name) values ('KS_FULL_SESSION_LOAD', 110, 'PRESENTED_ANYTHING_IND', 'Have you ever presented before a live audience?');
insert into ks_load_mapping (table_name, display_seq, to_column_name, header_name) values ('KS_FULL_SESSION_LOAD', 120, 'ACE_LEVEL', 'Are you currently part of the Oracle ACE program?');
insert into ks_load_mapping (table_name, display_seq, to_column_name, header_name) values ('KS_FULL_SESSION_LOAD', 130, null, 'Cross-Listed Tracks');
insert into ks_load_mapping (table_name, display_seq, to_column_name, header_name) values ('KS_FULL_SESSION_LOAD', 140, 'PRESENTED_BEFORE_IND', 'Have you presented this session before?');
insert into ks_load_mapping (table_name, display_seq, to_column_name, header_name) values ('KS_FULL_SESSION_LOAD', 150, null, 'I Agree');
insert into ks_load_mapping (table_name, display_seq, to_column_name, header_name) values ('KS_FULL_SESSION_LOAD', 160, null, 'I Agree');
insert into ks_load_mapping (table_name, display_seq, to_column_name, header_name) values ('KS_FULL_SESSION_LOAD', 170, null, 'I Agree');
insert into ks_load_mapping (table_name, display_seq, to_column_name, header_name) values ('KS_FULL_SESSION_LOAD', 180, 'PRESENTED_ANYTHING_WHERE', 'If yes, at what events?');
insert into ks_load_mapping (table_name, display_seq, to_column_name, header_name) values ('KS_FULL_SESSION_LOAD', 190, 'PRESENTED_BEFORE_WHERE', 'If yes, at what events?');
insert into ks_load_mapping (table_name, display_seq, to_column_name, header_name) values ('KS_FULL_SESSION_LOAD', 200, 'SUBMISSION_DATE', 'Initial Submission');
insert into ks_load_mapping (table_name, display_seq, to_column_name, header_name) values ('KS_FULL_SESSION_LOAD', 210, null, 'Last Update');
insert into ks_load_mapping (table_name, display_seq, to_column_name, header_name) values ('KS_FULL_SESSION_LOAD', 220, 'VIDEO_LINK', 'Link to your optional abstract submission video');
insert into ks_load_mapping (table_name, display_seq, to_column_name, header_name) values ('KS_FULL_SESSION_LOAD', 230, null, 'Review Comments');
insert into ks_load_mapping (table_name, display_seq, to_column_name, header_name) values ('KS_FULL_SESSION_LOAD', 240, null, 'Role:Co-Presenter Biography');
insert into ks_load_mapping (table_name, display_seq, to_column_name, header_name) values ('KS_FULL_SESSION_LOAD', 250, 'CO_PRESENTER_COMPANY', 'Role:Co-Presenter Company');
insert into ks_load_mapping (table_name, display_seq, to_column_name, header_name) values ('KS_FULL_SESSION_LOAD', 260, null, 'Role:Co-Presenter First Name');
insert into ks_load_mapping (table_name, display_seq, to_column_name, header_name) values ('KS_FULL_SESSION_LOAD', 270, 'CO_PRESENTER', 'Role:Co-Presenter Full Name');
insert into ks_load_mapping (table_name, display_seq, to_column_name, header_name) values ('KS_FULL_SESSION_LOAD', 280, null, 'Role:Co-Presenter Last Name');
insert into ks_load_mapping (table_name, display_seq, to_column_name, header_name) values ('KS_FULL_SESSION_LOAD', 290, null, 'Role:Co-Presenter Title');
insert into ks_load_mapping (table_name, display_seq, to_column_name, header_name) values ('KS_FULL_SESSION_LOAD', 300, 'CO_PRESENTER_USER_ID', 'Role:Co-Presenter User Id');
insert into ks_load_mapping (table_name, display_seq, to_column_name, header_name) values ('KS_FULL_SESSION_LOAD', 310, 'PRESENTER_BIOGRAPHY', 'Role:Primary Presenter Biography');
insert into ks_load_mapping (table_name, display_seq, to_column_name, header_name) values ('KS_FULL_SESSION_LOAD', 320, 'COMPANY', 'Role:Primary Presenter Company');
insert into ks_load_mapping (table_name, display_seq, to_column_name, header_name) values ('KS_FULL_SESSION_LOAD', 330, 'PRESENTER_EMAIL', 'Role:Primary Presenter Email');
insert into ks_load_mapping (table_name, display_seq, to_column_name, header_name) values ('KS_FULL_SESSION_LOAD', 340, null, 'Role:Primary Presenter First Name');
insert into ks_load_mapping (table_name, display_seq, to_column_name, header_name) values ('KS_FULL_SESSION_LOAD', 350, 'PRESENTER', 'Role:Primary Presenter Full Name');
insert into ks_load_mapping (table_name, display_seq, to_column_name, header_name) values ('KS_FULL_SESSION_LOAD', 360, null, 'Role:Primary Presenter Last Name');
insert into ks_load_mapping (table_name, display_seq, to_column_name, header_name) values ('KS_FULL_SESSION_LOAD', 370, null, 'Role:Primary Presenter Title');
insert into ks_load_mapping (table_name, display_seq, to_column_name, header_name) values ('KS_FULL_SESSION_LOAD', 380, 'PRESENTER_USER_ID', 'Role:Primary Presenter User Id');
insert into ks_load_mapping (table_name, display_seq, to_column_name, header_name) values ('KS_FULL_SESSION_LOAD', 390, null, 'Role:Submitter Biography');
insert into ks_load_mapping (table_name, display_seq, to_column_name, header_name) values ('KS_FULL_SESSION_LOAD', 400, null, 'Role:Submitter Company');
insert into ks_load_mapping (table_name, display_seq, to_column_name, header_name) values ('KS_FULL_SESSION_LOAD', 410, null, 'Role:Submitter Email');
insert into ks_load_mapping (table_name, display_seq, to_column_name, header_name) values ('KS_FULL_SESSION_LOAD', 420, null, 'Role:Submitter First Name');
insert into ks_load_mapping (table_name, display_seq, to_column_name, header_name) values ('KS_FULL_SESSION_LOAD', 430, null, 'Role:Submitter Last Name');
insert into ks_load_mapping (table_name, display_seq, to_column_name, header_name) values ('KS_FULL_SESSION_LOAD', 440, null, 'Role:Submitter Title');
insert into ks_load_mapping (table_name, display_seq, to_column_name, header_name) values ('KS_FULL_SESSION_LOAD', 450, null, 'Role:Submitter User Id');
insert into ks_load_mapping (table_name, display_seq, to_column_name, header_name) values ('KS_FULL_SESSION_LOAD', 460, 'SESSION_SUMMARY', 'Session Description');
insert into ks_load_mapping (table_name, display_seq, to_column_name, header_name) values ('KS_FULL_SESSION_LOAD', 470, 'EXTERNAL_SYS_REF', 'Session Id');
insert into ks_load_mapping (table_name, display_seq, to_column_name, header_name) values ('KS_FULL_SESSION_LOAD', 480, 'SESSION_ABSTRACT', 'Short Description');
insert into ks_load_mapping (table_name, display_seq, to_column_name, header_name) values ('KS_FULL_SESSION_LOAD', 490, null, 'Status Change');
insert into ks_load_mapping (table_name, display_seq, to_column_name, header_name) values ('KS_FULL_SESSION_LOAD', 500, 'TAGS', 'Tags');
insert into ks_load_mapping (table_name, display_seq, to_column_name, header_name) values ('KS_FULL_SESSION_LOAD', 505, 'TARGET_AUDIENCE', 'Target Audience');
insert into ks_load_mapping (table_name, display_seq, to_column_name, header_name) values ('KS_FULL_SESSION_LOAD', 510, 'TECHNOLOGY_PRODUCT', 'Technologies or Products Used');
insert into ks_load_mapping (table_name, display_seq, to_column_name, header_name) values ('KS_FULL_SESSION_LOAD', 520, 'SESSION_LENGTH', 'My session is best done as...');
insert into ks_load_mapping (table_name, display_seq, to_column_name, header_name) values ('KS_FULL_SESSION_LOAD', 530, null, 'Vote Average');
insert into ks_load_mapping (table_name, display_seq, to_column_name, header_name) values ('KS_FULL_SESSION_LOAD', 540, null, 'Vote Count');
insert into ks_load_mapping (table_name, display_seq, to_column_name, header_name) values ('KS_FULL_SESSION_LOAD', 550, 'CONTAINS_DEMO_IND', 'Will this presentation include a demo?');
insert into ks_load_mapping (table_name, display_seq, to_column_name, header_name) values ('KS_FULL_SESSION_LOAD', 560, 'WEBINAR_WILLING_IND', 'Would you be willing to present this as a webinar?');
insert into ks_load_mapping (table_name, display_seq, to_column_name, header_name) values ('KS_FULL_SESSION_LOAD', 570, null, 'Analytics Personas');
insert into ks_load_mapping (table_name, display_seq, to_column_name, header_name) values ('KS_FULL_SESSION_LOAD', 580, 'APEX_PERSONA', 'APEX Personas');
insert into ks_load_mapping (table_name, display_seq, to_column_name, header_name) values ('KS_FULL_SESSION_LOAD', 590, 'COREDB_PERSONA', 'Core & Database Personas');
insert into ks_load_mapping (table_name, display_seq, to_column_name, header_name) values ('KS_FULL_SESSION_LOAD', 600, 'EMERGINGTECH_PERSONA', 'Emerging Tech Personas');
insert into ks_load_mapping (table_name, display_seq, to_column_name, header_name) values ('KS_FULL_SESSION_LOAD', 610, 'EPM_PERSONA', 'EPM Personas (Includes all EPM tracks)');
insert into ks_load_mapping (table_name, display_seq, to_column_name, header_name) values ('KS_FULL_SESSION_LOAD', 620, 'MAD_PERSONA', 'Modern App Development (PaaS) Pesonas');

commit;
