create or replace package KV_email as
    --EXAMPLE
    --declare
    --   l_status        varchar2(30);
    --   l_error_code    varchar2(255);
    --begin
    --
    --KV_email.send (
    --   p_email_addresses   => 'someone@theemail.com',
    --   p_template_id       => 1,
    --   p_subject           => 'Testing',
    --   p_body1_text        => 'This is where the body1 text goes',
    --   p_rows_content      => '"label 1":"value 1","label 2":"value 2"',
    --   p_body2_text        => 'This is where the body2 text goes',
    --   p_action_label      => 'Click to do Something',
    --   p_action_link       => 'www.oracle.com',
    --   p_allow_opt_out_yn  => 'N',
    --   p_from_who          => 'setting',
    --   p_from_email        => null,
    --   p_status            => l_status,
    --   p_error_code        => l_error_code );
    --
    --end;
    --
    --Note: Use prep_for_email to wrap labels and values passed to p_rows_content to avoid issues
    --      with commas and double quotes (which are used as delimiters)
    --      e.g. '"'||KV_email.prep_for_email(c1.your_column)||'"'

procedure send (
   p_email_addresses   in   varchar2,  -- comma separated list
   p_template_id       in   number,
   p_subject           in   varchar2,
   p_body1_text        in   varchar2  default null,
   p_rows_content      in   varchar2  default null, -- format is '"Label 1":"Value 1","Label 2":"Value 2"'
   p_body2_text        in   varchar2  default null,
   p_action_label      in   varchar2  default null, -- not too long, used on a button
   p_action_link       in   varchar2  default null, -- url for action button
   p_allow_opt_out_yn  in   varchar2  default 'N',  -- Y or N, if Y then checks for users RECEIVE_EMAILS_YN preference
   p_from_who          in   varchar2  default 'setting', -- setting uses the EMAILS_FROM app pref, from_email requires you provide p_from_email, send_to means the from will be set the same as the to
   p_from_email        in   varchar2  default null,
   p_status            out  varchar2,  -- SUCCESS or FAILURE
   p_error_code        out  varchar2 ); -- if status is FAILURE, this will contain error message to translate

procedure validate_email (
   p_email_address    in   varchar2,
   p_status           out  varchar2,
   p_validated_email  out  varchar2 );

function prep_for_email (
   p_value  in  varchar2)
   return varchar2;

end KV_email;
/
