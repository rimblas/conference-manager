begin
   KV_fw.set_preference_value (
      p_preference_name => 'SEND_EMAIL_YN',
      p_preference_value => 'Y' );
end;
/

begin
   KV_fw.set_preference_value (
      p_preference_name => 'EMAILS_FROM',
      p_preference_value => null );
end;
/


declare
   l_full_template_html  varchar2(32000);
begin
l_full_template_html := '<!DOCTYPE HTML>
<html>
<head>
  <meta http-equiv="Content-Type" content="text/html; charset=utf-8">
  <meta name="viewport" content="width=device-width">
  <title>Email</title>
  <style>
    body { background-color: #FFFFFF; margin: 0; padding: 0; min-width: 100%; -webkit-text-size-adjust: none; -ms-text-size-adjust: none;
    text-size-adjust: none; font-family: Helvetica, Arial, sans-serif; mso-line-height-rule: exactly; -webkit-font-smoothing: antialiased; -moz-osx-font-smoothing: grayscale; }
    table { border: 0; border-spacing: 0; border-collapse: collapse; mso-table-lspace: 0pt; mso-table-rspace: 0pt; }
    table td { padding: 0; vertical-align: top; border-collapse: collapse; }
    img { vertical-align: middle; text-decoration: none; outline: none; border: 0; -ms-interpolation-mode: bicubic; }
    .img { display: block; vertical-align: inherit; }
    p { margin: 0 0 12px 0; }
    table.container { margin-right: auto; margin-left: auto; width: 600px; }
    .main a { color: #146FB8; }
    body, th, td { line-height: 1.5; }
    @media only screen and (max-width: 640px) {
      .mobile-hide { display: none !important; }
      .stack { display: block !important; width: 100% !important; }
      .stack-table {width: 100% !important;}
      .stack-top-spacer { padding-top: 12px !important; }
      .stack-force-left { text-align: left !important; }
      .stack-reduced-padding { padding: 12px !important; }
      .stack-reduced-padding-main { padding: 16px 0 !important; }
      .stack-reduced-padding-top { padding-top: 0 !important; }
      .sub-heading .stack-reduced-padding { padding: 6px 12px; }
      .sub-heading .stack-reduced-padding-main { padding: 8px 0 !important; }
      table.container { width: 100% !important; }
      td.container-inner { padding-right: 4px !important; padding-left: 4px !important; }
      .stack-centered {text-align: center !important;}
      .wrapper { padding: 0 !important; }
      .clear-radius {border-radius: 0 !important;}
    }
  </style>
</head>
<body yahoo="fix" bgcolor="#E2E5E8" style="font-family: Helvetica, Arial, sans-serif; background-color: #E2E5E8;">
<table class="body" border="0" width="100%" style="font-family: Helvetica, Arial, sans-serif">
  <tr>
    <td align="center" valign="top" style="background-color: #E2E5E8;" bgcolor="#E2E5E8">
      <center>
        <table width="600" class="stack"><tr><td style="padding: 12px;" class="wrapper">

        <!-- Header Wrapper -->
        <table width="100%" bgcolor="#F7F7F7" style="background-color: #F7F7F7; border-radius: 4px 4px 0 0" class="clear-radius">
          <tr>
            <td>

              <!-- Content Wrapper -->
              <table align="center" class="container" width="600">
                <tr>
                  <td class="container-inner" style="text-align: left;" align="left">

                    <!-- Header -->
                    <!-- // Header -->

                  </td>
                </tr>
              </table>
              <!-- // Content Wrapper -->

            </td>
          </tr>
          <tr>
            <td class="stack" style="height: 1px; background-color: #E8E8E8" bgcolor="#E8E8E8"></td>
          </tr>
        </table>
        <!-- // Header Wrapper -->

        <!-- Sub Heading Wrapper -->
        <table width="100%" bgcolor="#FFFFFF" style="background-color: #FFFFFF; color: #000;">
          <tr>
            <td>

              <!-- Content Wrapper -->
              <table align="center" class="container" width="600">
                <tr>
                  <td class="container-inner" style="text-align: left;" align="left">

                    <!-- Sub Heading -->
                    <table class="sub-heading" width="100%">
                      <tr>
                        <td class="stack-reduced-padding" style="padding: 12px; vertical-align: middle; font-size: 16px; font-weight: 700; color: #808080">
                          <a href="#APP_LINK#">#APP_NAME#</a>
                        </td>
                      </tr>
                    </table>
                    <!-- // Sub Heading -->

                  </td>
                </tr>
              </table>
              <!-- // Content Wrapper -->

            </td>
          </tr>
          <tr>
            <td class="stack" style="height: 1px; background-color: #F8F8F8" bgcolor="#F8F8F8"></td>
          </tr>
        </table>
        <!-- // Sub Heading Wrapper -->

        <!-- Body Wrapper -->
        <table width="100%" bgcolor="#ffffff" style="background-color: #ffffff; border-radius: 0 0 4px 4px;" class="clear-radius">
          <tr>
            <td>

              <!-- Content Wrapper -->
              <table align="center" class="container" width="600">
                <tr>
                  <td class="container-inner" style="text-align: left;" align="left">

                    <!-- Main Content Body -->
                    <table class="main" width="100%">
                      <tr>
                        <td class="stack-reduced-padding" style="padding: 12px; font-size: 14px;">
                          <p>#BODY1#</p>
                          #TABLE#
                          <br />
                          <p>#BODY2#</p>
                          <br />
                          #ACTION#
                        </td>
                      </tr>
                    </table>
                    <!-- // Main Content Body -->

                  </td>
                </tr>
              </table>
              <!-- Content Wrapper -->

            </td>
          </tr>
        </table>
        <!-- // Body Wrapper -->

        <!-- Footer Wrapper -->
        <table width="100%" bgcolor="#E2E5E8" style="background-color: #E2E5E8;">
          <tr>
            <td>

              <!-- Content Wrapper -->
              <table align="center" class="container" width="600">
                <tr>
                  <td class="container-inner" style="text-align: left;" align="left">

                    <!-- Footer -->
                    <table width="100%">
                      <tr>
                        <td class="stack-reduced-padding" style="font-size: 11px; padding: 24px 12px; color: #666666;">

                          <table width="100%">
                            <tr>
                              <td style="font-size: 11px; color: #666666;">
                                Copyright &copy; '||to_char(sysdate,'YYYY')||'. All rights reserved.
                              </td>
                            </tr>
                          </table>

                          <table width="100%">
                            <tr>
                              <td style="padding-top: 8px; font-size: 11px; color: #666666;">
                                This is a system generated message. Do not reply to this message.
                              </td>
                            </tr>
                            <tr>
                              <td style="padding-top: 8px; font-size: 11px; color: #666666;">
                                To opt out of optional emails, update your <a href="#APP_LINK#:20400">Preferences</a>.
                          </table>

                        </td>
                      </tr>
                    </table>
                    <!-- // Footer -->

                  </td>
                </tr>
              </table>
              <!-- // Content Wrapper -->

            </td>
          </tr>
        </table>

        </td></tr></table>
      </center>
    </td>
  </tr>
</table>

</body>
</html>';

Insert into KV_email_templates
   (ID, TEMPLATE_NAME, FULL_TEMPLATE_HTML, TEXT_TEMPLATE,
    BEFORE_ROWS_HTML, ROW_TEMPLATE_HTML, AFTER_ROWS_HTML, ACTION_HTML)
values
   (1,'Default',l_full_template_html,
'#APP_NAME#

#BODY1#

#TABLE#

#BODY2#

#ACTION#

Copyright © 2017. All rights reserved.
This is a system generated message. Do not reply to this message.
To opt out of optional emails, update your Preferences at #APP_LINK#:20400',
'<table width="100%" bgcolor="#F5F5F5" style="background-color: #F5F5F5; border-radius: 4px;" class="clear-radius">',
'   <tr>
     <td style="padding: 0 12px 12px 12px; font-size: 14px;">
       <span style="color: #707070; font-size: 12px;">#LABEL#: </span>#VALUE#
     </td>
   </tr>',
'</table>',
'<table style="background-color: #006DCD; border-radius: 2px; box-shadow: 0 1px 2px rgba(0,0,0,.1), 0 0 0 1px rgba(0,0,0,.05) inset;" bgcolor="#006DCD" class="stack-table stack-centered">
   <tr><td style="padding: 12px 24px">
     <a href="#ACTION_LINK#" style="color: #FFFFFF; text-decoration: none; font-weight: bold; font-size: 16px;">#ACTION_TEXT#</a>
   </td></tr>
</table>'
);
commit;
end;
/
show errors
