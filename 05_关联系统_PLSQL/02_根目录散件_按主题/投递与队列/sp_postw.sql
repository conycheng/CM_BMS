-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    SP_POST_WRITE
*    Created by: Pony  95.12.14
*    96.4.2 changed to use sp_build_async_data()
*    96.12.26 content len 500->postdata.content%TYPE
*    97.1.3 add skip '5505'
*    97.3.12 not skip '5505' 
*    97.12.22 remark C0X-XXXX
*    97.12.26 if stn_id is 'C' and roam_pass is '1234' then skip it.
*    98.01.04 process special case 'C0' and 'C4'
*    98.01.05 force 'C0'/'C4' to post_sysid = 'C'
*    98.11.17 merge sz & gz's bussiness logic process together 
*    00.07.14 Add New station 'Z'
***********************************************/
CREATE OR REPLACE PROCEDURE sp_post_write(
      as_stnid  IN VARCHAR2,
      as_pageno IN VARCHAR2,
      as_userid IN VARCHAR2,
      ai_respcode OUT NUMBER,
      as_resptext OUT VARCHAR2
) IS

ls_pager_class   VARCHAR2(1);
li_respcode      NUMBER;
post_sysid       VARCHAR2(1);
post_actcode     VARCHAR2(1);
post_operator    VARCHAR2(8);
post_pagerid     VARCHAR2(15);
post_content     postdata.content%TYPE;
post_cont_out    postdata.content%TYPE;
post_respcode    VARCHAR2(2);
post_resp_out    VARCHAR2(2);
ls_debug         VARCHAR2(100);
--ls_stn_type      stn.stn_type%TYPE;
--li_len           NUMBER;
ls_roam_pass	 VARCHAR2(8); -- 97.12.26+
ls_stnid   	 VARCHAR2(4); -- 98.01.04+
ls_pageno	 VARCHAR2(8); -- 98.01.04+
--ls_stratus_stnid VARCHAR2(4); -- 98.01.05+
ls_stnid_resptext VARCHAR2(100);
li_stnid_respcode NUMBER;
ls_temp		  VARCHAR2(100);
ls_stntype	  VARCHAR2(2);
ls_hint		  VARCHAR2(300); --99.11.12+

BEGIN

-- 98.01.04+
ls_stnid := as_stnid;
ls_pageno := as_pageno;

-- 96.11.6 for 金融信息台
if ls_stnid = 'D' or substr(ls_stnid,1,1) = 'Z' then
   ai_respcode := 0;
   as_resptext := '';
   return;
end if;

post_actcode  := 'W';
post_operator := substr(as_userid, 1, 8);
-- get post_pagerid 
sp_stnid(ls_stnid, ls_pageno,
	 post_pagerid, ls_temp, post_sysid, ls_stntype,
	 li_stnid_respcode, ls_stnid_resptext);
if li_stnid_respcode <> 0 then
   ai_respcode := li_stnid_respcode;
   as_resptext := ls_stnid_resptext;
   return;
end if;

-- Modified by Lauhwa 1999/05/24

if ls_stntype <> '20' then
   sp_build_async_data(ls_stnid, ls_pageno, 'W', li_respcode, post_content);
else
   sp_build_bpgsm_data(ls_stnid, ls_pageno, 'W', '+',li_respcode, post_content);
   post_sysid := 'C';  -- send to SZ2
end if;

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

if ls_stntype = '20' then
   post_pagerid := substr(post_pagerid,1,3)||substr(post_pagerid,5,7);
end if;

-- call procedure now!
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
   post_actcode,
   post_pagerid,
   post_operator,
   post_content,
   post_respcode,
   post_cont_out, -- OUT
   post_resp_out  -- OUT
);

/* pony+ 98.04.14 for gzbms only, 98.11.17 merge to sz's script from gz's */
if SubStrb(post_pagerid, 1, 4) = '2012' or
   SubStrb(post_pagerid, 1, 4) = '2015' then
   if SubStrb(post_pagerid, 1, 4) = '2012' then
      post_pagerid := 'F6  ' || '65' || SubStrb(post_pagerid, 7, 4);
   else
      post_pagerid := 'F6  ' || '69' || SubStrb(post_pagerid, 7, 4);
   end if;
   /* delete first */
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
   /* then write */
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


if post_resp_out = '00' then
   ls_debug := 'Select pag_ser_det, pag_ser, pager, pager_model ...';
   SELECT pager_model.pager_class
      INTO  ls_pager_class
      FROM  pag_ser_det, pag_ser, pager, pager_model
      WHERE pag_ser_det.stn_id = ls_stnid AND
            pag_ser_det.page_no = ls_pageno AND
            pag_ser.cust_id = pag_ser_det.cust_id AND
            pag_ser.serial_no = pager.serial_no AND
            pager_model.model_code = pager.model_code ;
--Windy+ 1999/11/12
   SELECT name_desc||parm_val INTO ls_hint FROM sys_parm
	WHERE parm_seg='SYSTEM' and parm_name='CALL_HINT_'||ls_pager_class;

   if ls_pager_class = 'D' then
-- '888'
      sp_post_page(ls_stnid, ls_pageno, ls_hint,
         'N', 'N', 'B', post_operator, ai_respcode, as_resptext);
   else
-- '明智的选择--润迅传呼'
      sp_post_page(ls_stnid, ls_pageno, ls_hint,
         'N', 'N', 'B', post_operator, ai_respcode, as_resptext);
   end if;
   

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

