-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
 SP_POST_PAGE  for szbms
 Created by: Pony  95.12.15
 History:
 96.6.7  Add the process to the error code returned by post_tran: -3,
         Timeout error.
 96.10.17 Add caller id in file message to trace caller activaty.
 96.10.19 changed the file msg
 96.11.06 skip the stn_id = 'D' 
 96.12.18 skip A226809, A226048 to test.
 97.01.03 skip 5505
 97.03.12 not skip 5505
 97.05.28 use stratus stnid(such as A88, A22) to get reg_pag_sys
          and async_code
 97.07.14 undo above
 97.12.19 extent length, 20 -> 80
 98.01.04 process special case 'C0' and 'C4'
 98.01.05 force 'C0'/'C4' to post_sysid='C'
 98.02.06 when user_id = 'UP' then page msg is to upgrade
 98.02.13 when user_id = 'UP' then set user_id = 'NOWAIT'
 98.04.10 loging to table POST_PAGE_LOG...|now disable
 98.09.10 support long message up to 600 characters!(channel msg, file msg still max=40) 
 98.09.24 for file msg(use NOWAIT), 
          alpha pager: @message, numeric format: @000@filemsg_content
 98.11.17 this script is same in all BMS system.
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

ls_content postdata.content%TYPE;
ls_repeat_flag VARCHAR2(1);
ls_long_repeat VARCHAR2(1);
--ls_stn_type stn.stn_type%TYPE;
--li_len     NUMBER;
ls_site_name VARCHAR2(40);
ls_user_name VARCHAR2(40);
ls_file_msg  VARCHAR2(40);
ls_stnid     VARCHAR2(4); -- 98.01.04+
ls_pageno    VARCHAR2(8); -- 98.01.04+
ls_temp	     VARCHAR2(100); 
li_stnid_respcode NUMBER;
ls_stnid_resptext VARCHAR2(100);
ls_upgrd_stnid    VARCHAR2(5); -- 98.2.9 Jonson
ls_userid         VARCHAR2(20); -- 98.2.13 Jonson
-- 98.9.24+ pony
ls_cust_id   pag_ser_det.cust_id%TYPE;
ls_serial_no pag_ser.serial_no%TYPE;
ls_model_code pager.model_code%TYPE;
ls_pager_class pager_model.pager_class%TYPE;

post_sysid       VARCHAR2(1);
post_actcode     VARCHAR2(1);
post_operator    postdata.operator%TYPE;
post_pagerid     postdata.pagerid%TYPE;
post_content     postdata.content%TYPE;
post_cont_out    postdata.content%TYPE;
post_respcode    VARCHAR2(2);
post_resp_out    VARCHAR2(2);


BEGIN

-- 98.01.04+
ls_stnid := as_stnid;
ls_pageno := as_pageno;
-- 98.02.13+
ls_userid := as_userid;

-- 96.11.6 for 金融信息台
if ls_stnid = 'D' or substr(ls_stnid,1,1)='Z' then
   ai_respcode := 0;
   as_resptext := '';
   return;
end if;

post_actcode := 'P';
post_operator := SubStr(ls_userid, 1, 8);

sp_stnid(ls_stnid, ls_pageno,
	 post_pagerid, ls_temp, post_sysid, ls_temp,
	 li_stnid_respcode, ls_stnid_resptext);

if li_stnid_respcode <> 0 then
   ai_respcode := li_stnid_respcode;
   as_resptext := ls_stnid_resptext;
end if;

ls_repeat_flag := Upper(SubStr(as_repeat_flag, 1, 1));
ls_long_repeat := Upper(SubStr(as_long_repeat, 1, 1));

if ls_userid = 'NOWAIT' then
   if as_content = '000' then
      ls_file_msg := RPAD('台费已经到期, 请速交台费', 40);
      post_content := ls_repeat_flag || ls_long_repeat || 
         ls_file_msg || RPAD(as_content, 80) || as_tone_type;
   else
      post_content := ls_repeat_flag || ls_long_repeat || 
         RPAD(as_content, 40) ||  
         RPAD(as_content, 80) || as_tone_type;
   end if;

/***********
elsif ls_userid = 'UP' and as_content = '000' then
   ls_userid := 'NOWAIT'; -- 98.2.13+ Jonson
   IF ls_stnid = 'C' THEN
      ls_upgrd_stnid := '95952';
   ELSIF ls_stnid = 'E' THEN
      ls_upgrd_stnid := '95953';
   ELSE
       ls_upgrd_stnid := '94996';
   END IF;  
   ls_file_msg := RPAD('您的柯机号已升级为全省联网台'||
                      ls_upgrd_stnid||'-'||ls_pageno,40);
   post_content := ls_repeat_flag || ls_long_repeat ||
         ls_file_msg || RPAD(as_content, 80) || as_tone_type; 

elsif ls_userid = 'UP1' and as_content = '000' then
   ls_userid := 'NOWAIT'; -- 98.2.13+ Jonson
   ls_file_msg := RPAD('请到润迅营业处办理免费升级至95952台手续',40);
   post_content := ls_repeat_flag || ls_long_repeat ||
         ls_file_msg || RPAD(as_content, 80) || as_tone_type; 
*******/

-- Pony + 98.09.24 for Numberic file msg, format: 000@filemsg_content
elsif SUBSTRB(as_content, 1, 1) = '@' then
   ls_userid := 'NOWAIT';

   SELECT cust_id INTO ls_cust_id FROM pag_ser_det
      WHERE stn_id = as_stnid AND page_no = as_pageno;
   SELECT serial_no INTO ls_serial_no FROM pag_ser
      WHERE cust_id = ls_cust_id;
   SELECT model_code INTO ls_model_code FROM pager
      WHERE serial_no = ls_serial_no;
   SELECT pager_class INTO ls_pager_class FROM pager_model
      WHERE model_code = ls_model_code;
   
   if ls_pager_class = 'D' then --- numeric pager
      post_content := ls_repeat_flag || ls_long_repeat ||
                      RPAD(SUBSTRB(as_content, 2, 40), 40) || 
                      RPAD('000', 80) || 
                      as_tone_type; 
   else -- alpha pager
      post_content := ls_repeat_flag || ls_long_repeat || 
                      RPAD(SUBSTRB(as_content, 2, 40), 40) || 
                      RPAD(SUBSTRB(as_content, 2, 80), 80) || 
                      as_tone_type;
   end if;

else -- Normal call
   SELECT tran_site.site_name, bms_user.user_name
      INTO ls_site_name, ls_user_name
      FROM bms_user, tran_site 
      WHERE bms_user.user_id = ls_userid AND 
         bms_user.tran_site = tran_site.tran_site;
   ls_file_msg := RPAD(SUBSTRB(ls_site_name,1,10) || ls_user_name, 19) || ':';
   post_content := ls_repeat_flag || ls_long_repeat || 
                   RPAD(ls_file_msg || as_content, 40) ||  
                   RPAD(as_content, 80) || as_tone_type;
end if;

post_cont_out := '  ';  -- NOTE: this must not empty!
if ls_userid = 'NOWAIT' then
   post_respcode := '-1';
else
   post_respcode := '  ';
end if;
post_resp_out := '  ';

if lengthb(as_content) < 80 then
   post_tran(post_sysid, post_actcode, post_pagerid, post_operator,
          post_content, post_respcode, post_cont_out, post_resp_out);
else 
   post_tran(post_sysid, 'L', post_pagerid, post_operator,
     as_content, post_respcode, post_cont_out, post_resp_out);
end if;

if post_resp_out = '00' then
   /* pony+ 98.04.10 loging */
   /* Noted 99.05.31 by Lauhwa */
/*
   INSERT INTO post_page_log VALUES (
     sysdate, as_userid, as_stnid, as_pageno, as_content);
   COMMIT;
*/
   ai_respcode := 0;
   as_resptext := 'OK';
elsif post_resp_out = '-3' then
     as_resptext := '传输线路有问题，请尽快通知问题人员!';
else
   ai_respcode := TO_NUMBER(post_resp_out);
   as_resptext := 'FAIL from sp_postp.sql. post_cont_out=' || post_cont_out;
end if;


EXCEPTION
   WHEN OTHERS THEN
      ai_respcode := SQLCODE;
      as_resptext := 'sp_post_page() exception';
END;
/

alter procedure sp_post_write compile;
alter procedure sp_post_write_silent compile;
alter procedure sp_post_modify compile;
alter procedure send_all_call compile;
alter procedure reco_pager compile;
alter procedure stop_pager compile;
alter procedure service_stop compile;
alter procedure release_page_no compile;

