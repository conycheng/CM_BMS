-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    SP_SMSC_WRITE
*    Created by: Windy 2001.03.13
*    GD Province add a input parameter "as_flag"
***********************************************/
CREATE OR REPLACE PROCEDURE sp_smsc_write(
      as_stnid  IN VARCHAR2,
      as_pageno IN VARCHAR2,
      as_userid IN VARCHAR2,
      as_flag   IN VARCHAR2 default 'N',
      ai_respcode OUT NUMBER,
      as_resptext OUT VARCHAR2
) IS

ls_stnid   	 VARCHAR2(4); 
ls_pageno	 VARCHAR2(8);
post_operator    VARCHAR2(8);
post_pagerid     VARCHAR2(15);
ls_stnid_resptext VARCHAR2(100);
li_stnid_respcode NUMBER;
ls_stntype	  VARCHAR2(2);
ls_temp		  VARCHAR2(100);
li_respcode      NUMBER;
post_content     postdata.content%TYPE;
ls_debug         VARCHAR2(100);
post_respcode    VARCHAR2(2);
post_cont_out    postdata.content%TYPE;
post_resp_out    VARCHAR2(2);
post_sysid       VARCHAR2(1);
ls_content	 VARCHAR2(100);

BEGIN

ls_stnid := as_stnid;
ls_pageno := as_pageno;

post_operator := substr(as_userid, 1, 8);

sp_stnid(ls_stnid, ls_pageno,
	 post_pagerid, ls_temp, post_sysid, ls_stntype,
	 li_stnid_respcode, ls_stnid_resptext);
if li_stnid_respcode <> 0 then
   ai_respcode := li_stnid_respcode;
   as_resptext := ls_stnid_resptext;
   return;
end if;

If as_flag='O' Then
  sp_build_smsc_paging(ls_stnid, ls_pageno,'W',li_respcode, post_content);
Else
  sp_build_smsc_data(ls_stnid, ls_pageno, li_respcode, post_content);
End If;

if li_respcode < 0 or li_respcode = 100 then
   ai_respcode := li_respcode;
   as_resptext := ls_debug || post_content;
   return;
elsif post_content IS NULL or post_content = '' then
   ai_respcode := -300;
   as_resptext := ls_debug || 'post_content is null!';
   return;
end if;

post_cont_out := '  ';
if as_userid = 'NOWAIT' then
   post_respcode := '-1';
else
   post_respcode := '  ';
end if;
post_resp_out := '  ';

ls_debug := 'Call post_tran()...';

post_tran (
   post_sysid,
   'D',
   post_pagerid,
   post_operator,
   post_content,
   post_respcode,
   post_cont_out, -- OUT
   post_resp_out  -- OUT
);
post_tran (
   post_sysid,
   'W',
   post_pagerid,
   post_operator,
   post_content,
   post_respcode,
   post_cont_out, -- OUT
   post_resp_out  -- OUT
);

if post_resp_out = '00' then  
   ls_content := '“中国移动润迅呼”已开通';
   sp_post_page(ls_stnid, ls_pageno, ls_content,
         'N', 'N', 'A', post_operator, ai_respcode, as_resptext);
   ai_respcode := 0;
   as_resptext := 'OK';
elsif post_resp_out = '-3' then
   ai_respcode := TO_NUMBER(post_resp_out);
   as_resptext := '~r传输线路有问题, 超时出错. ~r请尽快通知维护人员!';
else
   ai_respcode := -2;
   as_resptext := 'post_resp_out is ' || post_resp_out;
end if;

EXCEPTION
   WHEN NO_DATA_FOUND  then
   ai_respcode := -10;
   as_resptext := ls_debug;
END;
/
show errors;

