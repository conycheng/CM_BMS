-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    SP_POST_PAGE
*    Created by: Pony  95.12.15
*    Last Updated: 96.4.23
***********************************************/
CREATE OR REPLACE PROCEDURE sp_post_page(
      as_stnid  IN VARCHAR2,
      as_pageno IN VARCHAR2,
      as_content IN postdata.content%TYPE,
      as_repeat_flag IN VARCHAR2,
      as_long_repeat IN VARCHAR2,
      as_tone_type IN VARCHAR2,
      as_userid IN postdata.operator%TYPE,
      ai_respcode OUT NUMBER,
      as_resptext OUT VARCHAR2
) IS

ls_stnid   VARCHAR2(4);
ls_pageno  VARCHAR2(6);
ls_content postdata.content%TYPE;
ls_repeat_flag VARCHAR2(1);
ls_long_repeat VARCHAR2(1);
ls_stn_type stn.stn_type%TYPE;
li_len     NUMBER;

post_sysid       VARCHAR2(1);
post_actcode     VARCHAR2(1);
post_operator    postdata.operator%TYPE;
post_pagerid     postdata.pagerid%TYPE;
post_content     postdata.content%TYPE;
post_cont_out    postdata.content%TYPE;
post_respcode    VARCHAR2(2);
post_resp_out    VARCHAR2(2);

BEGIN

SELECT async_code INTO post_sysid
   FROM reg_pag_sys, stn
   WHERE reg_pag_sys.reg_pag_sys = stn.reg_pag_sys AND
         stn.stn_id = as_stnid;
if post_sysid < 'A' or post_sysid > 'D' then
   ai_respcode := -101;
   as_resptext := 'Invalid post_sysid:' || post_sysid;
   return;
end if;
post_actcode := 'P';
post_operator := SubStr(as_userid, 1, 8);
/* get post_pagerid */
SELECT stn_type, len INTO ls_stn_type, li_len FROM stn
   WHERE stn_id = as_stnid;
if ls_stn_type = 'V' then  -- virtual station
   post_pagerid := RPAD(as_stnid || SubStr(as_pageno, 1, li_len), 4) ||
                   LPAD(SubStr(as_pageno, li_len+1, Length(as_pageno) - li_len),
                        6, '0');
else -- normal station
   post_pagerid := RPAD(as_stnid, 4) || LPAD(as_pageno, 6, '0');
end if;


ls_repeat_flag := Upper(SubStr(as_repeat_flag, 1, 1));
ls_long_repeat := Upper(SubStr(as_long_repeat, 1, 1));

post_content := ls_repeat_flag || ls_long_repeat || 
   RPAD(as_content, 40) || RPAD(as_content, 20) || as_tone_type;

post_cont_out := '  ';  -- NOTE: this must not empty!
if as_userid = 'NOWAIT' then
   post_respcode := '-1';
else
   post_respcode := '  ';
end if;
post_resp_out := '  ';

post_tran(post_sysid, post_actcode, post_pagerid, post_operator,
          post_content, post_respcode, post_cont_out, post_resp_out );

if post_resp_out = '00' then
   ai_respcode := 0;
   as_resptext := 'OK';
else   
   ai_respcode := TO_NUMBER(post_resp_out);
   as_resptext := 'FAIL from sp_postp.sql. post_cont_out='; -- || post_cont_out;
end if;

END;
/
