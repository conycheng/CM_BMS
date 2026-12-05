-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.

CREATE OR REPLACE PROCEDURE sp_build_smsc_data(
      as_stnid    IN  VARCHAR2,
      as_pageno   IN  VARCHAR2,
      ai_respcode OUT NUMBER,
      as_resptext OUT VARCHAR2
) IS

ls_stnid	 VARCHAR2(4); 
ls_pageno        VARCHAR2(15); 
ls_stnid_resptext VARCHAR2(100);
li_stnid_respcode NUMBER;
ls_pagerid       VARCHAR2(15);
ls_reg_pag_sys   varchar2(4);
ls_sysid	varchar2(1);
ls_stn_type      varchar2(2);
ls_gsmno         varchar2(20);
ls_pagtype       varchar2(2);
ls_call_word     varchar2(40);
ls_repl_word	 varchar2(40);
ls_format        VARCHAR2(2);
ls_capcode       VARCHAR2(10);
ls_passwd        VARCHAR2(8);
post_content     VARCHAR2(550);
ls_channel 	 varchar2(4);
ls_status        VARCHAR2(1);

CURSOR c_get_cust(this_stnid varchar2, this_pageno varchar2) IS
   SELECT gsm_no,status,repl_pass,gsm_type,call_word,repl_word
      FROM smsc_cust
       WHERE stn_id = this_stnid  AND  page_no = this_pageno;

BEGIN

ls_stnid   := as_stnid; 
ls_pageno  := as_pageno;

open c_get_cust(ls_stnid, ls_pageno);
fetch c_get_cust into ls_gsmno,ls_status,ls_passwd,ls_pagtype,ls_call_word,ls_repl_word;
if c_get_cust%notfound then
   ai_respcode := -100;
   as_resptext := 'Not Found GSM NO';
   return;
end if;
close c_get_cust;

sp_stnid(ls_stnid, ls_pageno,ls_pagerid, ls_reg_pag_sys, ls_sysid, ls_stn_type,
      	   ls_stnid_resptext, li_stnid_respcode);

if li_stnid_respcode <> 0 then
   ai_respcode := li_stnid_respcode;
   as_resptext := ls_stnid_resptext;
   return;
end if;

If ls_call_word is null then
  ls_call_word := SUBSTRB(rpad('ฤ๚บร',40),1,40); 
else
  ls_call_word := SUBSTRB(rpad(ls_call_word,40),1,40);
end if;
If ls_repl_word is null then
  ls_repl_word := ls_call_word;
else
  ls_repl_word := SUBSTRB(rpad(ls_repl_word,40),1,40);
end if;

ls_format := ' 1';
ls_capcode := SUBSTRB(ls_gsmno, 5,7);

if ls_pagtype='C' then
   ls_pagtype := '9'||SUBSTR(ls_gsmno,4,1);
else
   ls_pagtype := '4'||SUBSTR(ls_gsmno,4,1);
end if;

ls_channel := '855'||SUBSTR(ls_gsmno,3,1);


post_content := ls_call_word || ls_repl_word;
post_content := post_content || ls_pagtype;
post_content := post_content || lpad(ls_capcode,10);
post_content := post_content || lpad(ls_capcode,10);
post_content := post_content || lpad(ls_capcode,10);
post_content := post_content || RPAD('1',  8, '1');
post_content := post_content || ls_format;
post_content := post_content || RPAD(ls_reg_pag_sys, 32);
post_content := post_content || RPAD('Y', 8, 'N');
post_content := post_content || 'YNNNNNNN';
post_content := post_content || RPAD(ls_channel, 32);
post_content := post_content || RPAD(' ', 224, ' ');
post_content := post_content || RPAD('Y', 18, 'N');
post_content := post_content || RPAD(' ',32, ' ');
post_content := post_content || RPAD(NVL(ls_passwd,' '),8); 
post_content := post_content || ls_status;
post_content := post_content || '01';
post_content := post_content || rpad(' ',50,' ');
post_content := post_content || 'Y';

if post_content IS NULL or length(post_content) = 0 then
   ai_respcode := -200;
   as_resptext := 'post_content is null or length is 0!';
   return;
else  -- successful!
   ai_respcode := 0;
   as_resptext := post_content; 
end if;

EXCEPTION
   WHEN OTHERS THEN
      ROLLBACK;
      ai_respcode := SQLCODE;
      as_resptext := sqlerrm;
END;
/

show errors;

