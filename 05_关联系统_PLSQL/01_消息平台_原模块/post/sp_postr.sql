-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    SP_POST_RELEASE
*    Created by: Pony  97.01.15
*   98.01.04: process special case 'C0' and 'C4'
*   98.01.05: force 'C0'/'C4' to post_sysid = 'C'
***********************************************/
CREATE OR REPLACE PROCEDURE sp_post_release(
      as_stnid  IN VARCHAR2,
      as_pageno IN VARCHAR2,
      as_userid IN postdata.content%TYPE,
      ai_respcode OUT NUMBER,
      as_resptext OUT VARCHAR2
) IS

post_sysid       VARCHAR2(1);
post_actcode     VARCHAR2(1);
post_operator    postdata.operator%TYPE;
post_pagerid     postdata.pagerid%TYPE;
post_content     postdata.content%TYPE;
post_cont_out    postdata.content%TYPE;
post_respcode    VARCHAR2(2);
post_resp_out    VARCHAR2(2);

/* new */
ls_stn_type      stn.stn_type%TYPE;
li_len           NUMBER;
ls_stnid 	 VARCHAR2(4); -- 98.01.04+
ls_pageno	 VARCHAR2(8); -- 98.01.04+

BEGIN

-- 98.01.04+
ls_stnid := as_stnid;
ls_pageno := as_pageno;

SELECT async_code INTO post_sysid
   FROM reg_pag_sys, stn
   WHERE reg_pag_sys.reg_pag_sys = stn.reg_pag_sys AND
         stn.stn_id = ls_stnid;
if post_sysid < 'A' or post_sysid > 'D' or post_sysid IS NULL then
   ai_respcode := -101;
   as_resptext := 'Invalid post_sysid:' || post_sysid;
   return;
end if;

post_actcode := 'U';
post_operator := RPAD(as_userid, 8);
/* get post_pagerid */
SELECT stn_type, len INTO ls_stn_type, li_len FROM stn
   WHERE stn_id = ls_stnid;
if ls_stn_type = 'V' then  -- virtual station
   if ls_stnid = 'C' and to_number(ls_pageno) < 100000 then
      post_pagerid := 'C0  ' || LPAD(ls_pageno, 6, '0');
      post_sysid := 'C'; -- 98.01.05+
   elsif ls_stnid = 'C' and to_number(ls_pageno) >= 400000 and
         to_number(ls_pageno) < 500000 then
      post_pagerid := 'C4  ' || LPAD(SubStrb(ls_pageno, 2, 5), 6, '0');
      post_sysid := 'C'; -- 98.01.05+
   else
      post_pagerid := RPAD(ls_stnid || SubStr(ls_pageno, 1, li_len), 4) ||
                   LPAD(SubStr(ls_pageno, li_len+1, Length(ls_pageno) - li_len),
                        6, '0');
   end if;
else -- normal station
   post_pagerid := RPAD(ls_stnid, 4) || LPAD(ls_pageno, 6, '0');
end if;
/* debug 
insert into debug values(sysdate, post_pagerid);
commit;
*/

post_content  := '  ';
post_cont_out := '  ';
if as_userid = 'NOWAIT' then
   post_respcode := '-1';
else
   post_respcode := '  ';
end if;
post_resp_out := '  ';
post_tran(post_sysid, post_actcode, post_pagerid, post_operator,
          post_content, post_respcode, post_cont_out, post_resp_out );

if post_resp_out = '00' or post_resp_out = '10' then
   ai_respcode := 0;
   as_resptext := 'OK';
elsif post_resp_out = '-3' then
   ai_respcode := TO_NUMBER(post_resp_out);
   as_resptext := '传输线路有问题, 超时出错. 请尽快通知维护人员!';
else   
   ai_respcode := -1;
   as_resptext := 'FAIL post_resp_out = ' || post_resp_out ||
                  ' post_cont_out = ' || post_cont_out;
end if;

EXCEPTION
   WHEN OTHERS THEN
      ai_respcode := SQLCODE;
      as_resptext := 'sp_post_release() exception';
END;
/
