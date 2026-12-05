-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    SP_POST_MODIFY_daniel
*    Created by: Pony  95.12.16
* Modified:
* 97.01.03: 5536->5505
* 97.04.18: add 'D' stn_id capcode pageing to activate or stop service
* 97.05.27: change 'D' stn capcode3  
* 97.08.08: add type 'N' for modify NetworkAccess
* 97.12.19: Delete ActName2, modify Instr1: 25->40 
* 97.12.22: process C0X+XXXX
* 97.12.26: if stn_id is 'C' and roam_pass is '1234', then skip it.
* 97.12.29: extent Instr1: 40->50
* 98.01.04: process special case 'C0' and 'C4'
* 98.01.05: force 'C0'/'C4' to post_sysid = 'C'
* 98.07.22: Add roamming modify function
* 98.11.17: merge gz to sz's script
**************************************************
* Usage:
*    as_modify_type   as_modify_content
*-------------------------------------------
* 1. 'S'tatus          'A'ctive/'S'uspend/'R'eserved/'K'eep
*                      'L'atepayment Stop
* 2. 'P'assword        'password'
* 3. 'R'oaming         '010304', area list, or '' to totally update except instr1
* 4. 'I'nstr           '....'
* 5. 'N'etworkAccess   Y/N
***********************************************/
CREATE OR REPLACE  PROCEDURE sp_post_modify_daniel( 
      as_stnid  IN VARCHAR2, 
      as_pageno IN VARCHAR2, 
      as_modify_type IN VARCHAR2, 
      as_modify_content IN VARCHAR2, 
      as_userid IN postdata.operator%TYPE, 
      ai_respcode OUT NUMBER, 
      as_resptext OUT VARCHAR2 
) IS 
post_sysid       VARCHAR2(2); 
post_actcode     postdata.actcode%TYPE; 
post_operator    postdata.operator%TYPE; 
post_pagerid     postdata.pagerid%TYPE; 
post_content     postdata.content%TYPE; 
post_cont_out    postdata.content%TYPE; 
post_respcode    VARCHAR2(2); 
post_resp_out    VARCHAR2(2); 
li_respcode      NUMBER; 
li_count         NUMBER; 
j                NUMBER; 
ls_def_chn       VARCHAR2(8); 
lc_flag          VARCHAR2(1); 
--ls_stn_type      VARCHAR2(2); 
--li_len           NUMBER; 
ls_status        VARCHAR2(1); 
ls_instr         VARCHAR2(50); -- 97.12.19 25->40, 97.12.29 40->50 
ls_modify_content VARCHAR2(1); 
li_resend         NUMBER(1); 
ls_capcode       VARCHAR2(10); 
li_cap_respcode  NUMBER; 
ls_cap_resptext  VARCHAR2(100); 
ls_debug         VARCHAR2(100); 
--ls_roam_pass     VARCHAR2(8);  -- 97.12.26+ 
ls_stnid  VARCHAR2(4);   -- 98.01.04+ 
ls_pageno  VARCHAR2(8);   -- 98.01.04+ 
ls_stratus_stnid VARCHAR2(40); -- 98.01.05+ 
ls_stnid_resptext VARCHAR2(100); 
li_stnid_respcode NUMBER; 
ls_temp    VARCHAR2(100); 
ls_channels    VARCHAR2(256); 
ls_stntype        varchar2(2); 
BEGIN 
-- 98.01.04+ 
ls_stnid := as_stnid; 
ls_pageno := as_pageno; 
if ls_stnid = 'D' then 
   if as_modify_type = 'S' then 
      begin 
      if as_modify_content = 'S' then 
         sp_stock(ls_stnid, ls_pageno, '3', li_cap_respcode, ls_cap_resptext); 
      else 
         sp_stock(ls_stnid, ls_pageno, '2', li_cap_respcode, ls_cap_resptext); 
      end if; 
      ai_respcode := li_cap_respcode; 
      as_resptext := ls_cap_resptext; 
      return; 
      exception when others then 
        ai_respcode := -1; 
        as_resptext := ls_debug; 
        return; 
      end; 
   else 
      ai_respcode := 0; 
      as_resptext := ''; 
      return; 
   end if; 
end if; 
if ls_stnid='Z' then 
   ai_respcode := 0; 
   as_resptext := ''; 
   return; 
end if; 
li_resend := 0; -- 96.9.15 
sp_stnid(ls_stnid, ls_pageno, 
         post_pagerid, ls_temp, post_sysid, ls_stntype, 
         ls_stnid_resptext, li_stnid_respcode); 
if li_stnid_respcode <> 0 then 
   ai_respcode := li_stnid_respcode; 
   as_resptext := ls_stnid_resptext; 
   return; 
end if; 
post_actcode := 'M'; 
post_operator := SubStr(as_userid, 1, 8); 
-- modify status: enable disable 
if as_modify_type = 'S' then  -- modify status 
   -- 'A'ctive, 'S'uspend, 'R'reserved, 'K'eep 
   if as_modify_content not in ('A','S','R','K','L','M') then 
      ai_respcode := -103; 
      as_resptext := 'Invalid status!'; 
      return; 
   end if; 
   /*  total is 473 bytes!, 473+15=488(97.12.19), 473+25=498(97.12.29) 
   *   96.12.23 Note: now total is 513 bytes! 
   *                  add RoamCH(8),RoamStart(16),RoamEnd(16) 
   * post_content := Fill('$', 40+40+2+10*3+8 
   *                        +2+4*8+8+8+4*8*8+8+(8+16+16)+1+1+8) || 
   *                        as_modify_content || Fill('$', 2+50+1); 
   */ 
   if as_modify_content = 'A' then 
      ls_instr := RPAD(' ', 50); 
   elsif as_modify_content = 'S' then 
      ls_instr := '机主要求停机'; 
      ls_instr := RPAD(ls_instr, 50); 
   elsif as_modify_content = 'L' then 
      ls_instr := '机主欠费停机'; 
      ls_instr := RPAD(ls_instr, 50); 
   elsif as_modify_content='M' then  --kevin 99.3.19 for 行管办停机 
      ls_instr :='行管办停机'; 
      ls_instr :=RPAD(ls_instr,50); 
   else 
      ls_instr := RPAD('$',50,'$'); 
   end if; 
   if as_modify_content<>'A' then  --modify kevin 99.3.19 ole is if as_modify_content = 'L' then 
      ls_modify_content := 'S'; 
   else 
      ls_modify_content := as_modify_content; 
   end if; 
   -- pony+ 96.12.23 +40 
   post_content := RPAD('$',444+40,'$') || ls_modify_content || 
                   '$$' || ls_instr || '$'; 
   if ls_stntype = '20' then   -- Add by Lauhwa 1999/05/20 
     if as_modify_content = 'A' then 
       sp_build_bpgsm_data(ls_stnid,ls_pageno,'M','+',li_respcode,post_content); 
     else 
       sp_build_bpgsm_data(ls_stnid,ls_pageno,'M','-',li_respcode,post_content); 
     end if; 
     post_sysid := 'C';   -- send to SZ2 
   end if; 
elsif as_modify_type = 'P' then -- modify password 
   /* 
   * post_content := Fill('$', 40+40+20+2+10*3+8+2+4*8+8+8+4*8*8+8+1+1) || 
   *                ls_content || Fill('$', 1+2+40+1); 
   */ 
   -- pony_ 96.12.28 '+40', 97.12.19 +15, 97.12.29 +10 
   post_content := RPAD('$',436+40,'$') || 
                   RPAD(as_modify_content, 8) || RPAD('$',54/*29*/,'$'); 
elsif as_modify_type = 'R' then -- modify roaming 
   sp_build_async_data(ls_stnid, ls_pageno, 'M', li_respcode, post_content); 
   /* 
   *  if content is null, then use the original info, else modify the default 
   *  channel from the as_modify_content, '010407' -> 'YNNNYNNYN' 
   */ 
   if li_respcode <> 0 then 
      ai_respcode := li_respcode; 
      as_resptext := 'Call sp_build_async_data fail, return: ' || post_content; 
      return; 
   end if; 
   if length(as_modify_content) > 0 then 
      li_count := Length(as_modify_content) / 2; 
      ls_def_chn := ''; 
      for li_chn_num in 1..8 loop 
         lc_flag := 'N'; 
         for i in 1..li_count loop 
            if to_number( SubStr(as_modify_content, 
                  li_count*2 - 1, 2) ) = li_chn_num then 
               lc_flag := 'Y'; 
            end if; 
         end loop; 
         ls_def_chn := ls_def_chn || lc_flag; 
      end loop; 
      post_content := SubStr(post_content, 1, 298) || ls_def_chn || 
                      SubStr(post_content, 307+25, 39); 
      -- 97.12.19 +15, 97.12.29 +10 
      /*** pony+ 98.07.22, 08.26 for roam_plan for BJ only 
      SELECT channels INTO ls_channels FROM roam_plan 
         WHERE roam_plan = as_modify_content; 
      post_content := RPAD('$', 170, '$') || RPAD('85129452', 256, '$') || 
                      RPAD('$', 112, '$'); 
      --post_content := RPAD('$', 537, '$') || 'N'; 
      delete from debug; 
      insert into debug values(sysdate, ls_channels); 
      insert into debug values(sysdate, post_content); 
      commit; 
      ****/ 
   end if; 
elsif as_modify_type = 'I' then -- modify Instr1 
   /*  Total are 473 bytes! 
   * post_content := Fill('$', 40+40+2+10*3+8 
   *                        +2+4*8+8+8+4*8*8+8+1+1+8+1+2) || 
   *                        as_modify_content || '$'); 
   */ 
   -- pony+ 96.12.28 '+40', 97.12.19 +15, 97.12.29 +10 
   post_content := RPAD('$', 447+40,'$') || 
                   RPAD(as_modify_content, 50) || '$'; 
elsif as_modify_type = 'N' then -- modify NetworkAccess 
   -- 97.12.19 +15, 97.12.29 +25 
   post_content := RPAD('$', 512+25, '$') || as_modify_content;
elsif as_modify_type = '6' then -- modify NetworkAccess 
   -- daniel 2000.07.28
   post_content := RPAD('$', 485, '$') || '06' || RPAD('$', 51, '$'); 
else 
   ai_respcode := -999; 
   as_resptext := 'Invalid modify_type: ' || as_modify_type; 
   return; 
end if; 
post_cont_out := '  '; 
if as_userid = 'NOWAIT' then 
   post_respcode := '-1'; 
else 
   post_respcode := '  '; 
end if; 
post_resp_out := '  '; 
/*debug 
as_resptext := post_content; 
return; 
*/ 
<<LAB_RESEND>> 
-- call procedure now! 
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
/* pony+ 98.04.14 for gzbms only */ 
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
if post_resp_out = '00' then 
   as_resptext := 'OK'; 
elsif post_resp_out = '-3' then 
   as_resptext := '传输线路有问题, 超时出错. 请尽快通知维护人员!'; 
elsif li_resend = 0 and (post_resp_out = '30' or post_resp_out = '43') then 
   li_resend := 1; 
   sp_build_async_data(ls_stnid, ls_pageno, 'M', li_respcode, post_content); 
   if li_respcode <> 0 then 
      ai_respcode := li_respcode; 
      as_resptext := 'Call sp_build_async_data fail, return: ' || post_content; 
      return; 
   end if; 
   post_cont_out := '  '; 
   post_respcode := '  '; 
   post_resp_out := '  '; 
   goto LAB_RESEND; 
elsif post_resp_out = '10' then   -- or (post_resp_out = '28') then 
                                 -- add '28' by Lauhwa at 1998/12/02 
   sp_post_write(ls_stnid, ls_pageno, 'WAIT', li_respcode, post_content); 
   ai_respcode := li_respcode; 
   as_resptext := 'Record not found, force to call sp_post_write, return: ' || post_content; 
   return; 
/* 
else 
   as_resptext := post_content; 
*/ 
end if; 
ai_respcode := TO_NUMBER(post_resp_out); 
END;
/
show errors
/*
alter procedure send_all_call compile;
alter procedure reco_pager compile;
alter procedure stop_pager compile;
alter procedure service_stop compile;
alter procedure release_page_no compile;
alter procedure sp_read_bank_pay compile;
alter procedure send_fina_call compile;
alter procedure send_fina_stop compile;
*/


