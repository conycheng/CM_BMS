-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    SP_POST_DELETE
*    Created by: Pony  95.12.16
*    97.1.3 skip 5505
*    97.3.12 not skip 5505
*    97.12.26 if stn_id = 'C' and roam_pass is '1234' then skip
*    98.01.04 process special case 'C0' and 'C4'
*    98.01.05 force 'C0'/'C4' to post_sysid = 'C'
*    98.11.17 merge gz to sz's script, gz's mainly logic is:
*             2012->F6-5xxxxx, 2015->F6-9xxxxx, send twice
**********************************************/
CREATE OR REPLACE PROCEDURE sp_post_delete(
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

ls_stnid	 VARCHAR2(4); -- 98.01.04+
ls_pageno	 VARCHAR2(8); -- 98.01.04+
ls_temp	 	 VARCHAR2(100);
li_stnid_respcode NUMBER;
ls_stnid_resptext VARCHAR2(100);
ls_stntype       varchar2(2);
li_respcode      number;

BEGIN

-- 98.01.04+
ls_stnid := as_stnid;
ls_pageno := as_pageno;

-- 96.11.6 for 金融信息台
if ls_stnid = 'D' or substr(ls_stnid,1,1)='Z' then
   ai_respcode := 0;
   as_resptext := '';
   return;
end if;

post_actcode := 'D';
post_operator := RPAD(as_userid, 8);

sp_stnid(ls_stnid, ls_pageno,
	 post_pagerid, ls_temp, post_sysid, ls_stntype,
	 li_stnid_respcode, ls_stnid_resptext);
if li_stnid_respcode <> 0 then
   ai_respcode := li_stnid_respcode;
   as_resptext := ls_stnid_resptext;
end if;
 
post_content  := '  ';
post_cont_out := '  ';
if as_userid = 'NOWAIT' then
   post_respcode := '-1';
else
   post_respcode := '  ';
end if;
post_resp_out := '  ';

-- Modified by Lauhwa 1999/05/20

if ls_stntype <> '20' then
   post_tran(post_sysid, post_actcode, post_pagerid, post_operator,
             post_content, post_respcode, post_cont_out, post_resp_out );
else
   sp_build_bpgsm_data(ls_stnid,ls_pageno,'M','-',li_respcode,post_content);
   post_sysid := 'C';   -- send to SZ2
   post_actcode := 'M'; 
   post_tran (
        post_sysid,
        post_actcode,
        post_pagerid,
        post_operator,
        post_content,
        post_respcode,
        post_cont_out,
        post_resp_out
   );
end if;

/* pony+ 98.04.14 for gzbms only, 98.11.17 merge to sz's script */
if SubStrb(post_pagerid, 1, 4) = '2012' or
   SubStrb(post_pagerid, 1, 4) = '2015' then
   if SubStrb(post_pagerid, 1, 4) = '2012' then
      post_pagerid := 'F6  ' || '65' || SubStrb(post_pagerid, 7, 4);
   else
      post_pagerid := 'F6  ' || '69' || SubStrb(post_pagerid, 7, 4);
   end if;

   post_tran (
      post_sysid,
      post_actcode,
      post_pagerid,
      post_operator,
      post_content,
      post_respcode,
      post_cont_out, -- OUT
      post_resp_out  -- OUT
   );
end if;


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
      as_resptext := 'sp_post_delete() exception';
END;
/
show errors;

alter procedure send_all_call compile;
alter procedure reco_pager compile;
alter procedure stop_pager compile;
alter procedure service_stop compile;
alter procedure release_page_no compile;
