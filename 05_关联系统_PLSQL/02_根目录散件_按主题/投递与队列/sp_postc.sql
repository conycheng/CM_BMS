-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    SP_POST_PAGE_CAPCODE
*    Created by: Pony  96.5.25
* 97.01.15 add flex compatible, check freq_type first
* 97.12.19 extent content from 40 to 200
* 98.04.10 blocking the broadcast capcodes,
*          log to post_page_capcode_log table
* 98.11.17 the script is same in all BMS system
* 98.11.26 for flex
* 00.11.01 freq_capcode_distr (windy+)
***********************************************/
CREATE OR REPLACE PROCEDURE sp_post_page_capcode(
      as_freq  IN VARCHAR2,
      as_capcode IN VARCHAR2,
      as_content IN postdata.content%TYPE,
      as_pager_class IN VARCHAR2,
      as_userid IN postdata.operator%TYPE,
      ai_respcode OUT NUMBER,
      as_resptext OUT VARCHAR2
) IS
ls_channel channel.channel%TYPE;
ls_pager_type VARCHAR2(2);
ls_freq freq.freq%TYPE;
ls_capcode VARCHAR2(10);
ls_content VARCHAR2(1200); -- 97.12.19 100->300 98.11.26 300->1200
ls_local_bms_code bms_code.bms_code%TYPE;
post_sysid       VARCHAR2(1);
post_actcode     VARCHAR2(1);
post_operator    postdata.operator%TYPE;
post_pagerid     postdata.pagerid%TYPE;
post_content     postdata.content%TYPE;
post_cont_out    postdata.content%TYPE;
post_respcode    VARCHAR2(2);
post_resp_out    VARCHAR2(2);
ls_freq_type     VARCHAR2(1);
ls_pager_code    VARCHAR2(2);
ls_cap1		VARCHAR2(10);
ls_cap2		VARCHAR2(10);

CURSOR c_channel IS  
   SELECT channel 
   FROM channel c, reg_pag_sys r   
   WHERE c.reg_pag_sys = r.reg_pag_sys and  
         c.freq = as_freq AND c.reg_pag_sys='SZ4' AND c.char_type = 'G' AND 
         r.bms_code = ls_local_bms_code;
CURSOR c_cap IS 
  SELECT capcode1,capcode2 FROM freq_capcode_distr
  WHERE freq=as_freq;
  
-- add 'SZ4' at 1998/12/24 by lauhwa
-- ADD c.char_type = 'G' BY CONY CHEN AT 1999.09.29
BEGIN

   ai_respcode := 0;
   as_resptext := 'OK';
/* return; */

SELECT parm_val
    INTO ls_local_bms_code
    FROM sys_parm
    WHERE parm_name = 'BMS_CODE';
if ls_local_bms_code is null or Length(ls_local_bms_code) <> 2 then
   ai_respcode := -1;
   as_resptext := 'Invalid local bms_code:' || ls_local_bms_code;
   return;
end if;
--kooni+ 99/6/7 lock testing for car security
if as_freq = '15915' and as_capcode >= '0500000' and as_capcode<= '0549999' then
   ai_respcode := -28;
   as_resptext := '该频点和机身码属于汽车防盗,不能试柯!' ; 
   return ;
end if;
/* pony+ 98.04.10 bloking the broadcast capcodes */
/*if (as_capcode >= '1170000' and as_capcode <= '1170007') or
   (as_capcode >= '1180000' and as_capcode <= '1180007') or 
   (as_capcode >= '1509980' and as_capcode <= '1509987') or 
   (as_capcode >= '1509990' and as_capcode <= '1509997') or 
   (as_capcode >= '1510000' and as_capcode <= '1510007') or
   (as_capcode >= '1730000' and as_capcode <= '1730007') or
   (as_capcode >= '1830000' and as_capcode <= '1830007') or
   (as_capcode >= '1838000' and as_capcode <= '1838007') or
   (as_capcode >= '1840000' and as_capcode <= '1840007') or
   (as_capcode >= '1850000' and as_capcode <= '1850007') or
   (as_capcode >= '1880000' and as_capcode <= '1880007') or
   (as_capcode >= '1890000' and as_capcode <= '1890007') or
   (as_capcode >= '1937000' and as_capcode <= '1937007') or
   (as_capcode >= '1938000' and as_capcode <= '1938007') or
   (as_capcode >= '1939000' and as_capcode <= '1939007') or
   (as_capcode >= '1940000' and as_capcode <= '1940007') or
   (as_capcode >= '1985000' and as_capcode <= '1985007') or
   (as_capcode >= '1986000' and as_capcode <= '1986007') or
   (as_capcode >= '1987000' and as_capcode <= '1987007') or
   (as_capcode >= '1988000' and as_capcode <= '1988007') or
   (as_capcode >= '1989000' and as_capcode <= '1989007') or
   (as_capcode >= '1990000' and as_capcode <= '1990007') or
   (as_capcode >= '1991000' and as_capcode <= '1991007') or
   (as_capcode >= '1993000' and as_capcode <= '1993007') or
   (as_capcode >= '1994000' and as_capcode <= '1994007') or
   (as_capcode >= '1997000' and as_capcode <= '1997007') or
   (as_capcode in ('1933300','2009090','2009091','2009092',
                   '1933304','1933305','1900015','1900007')) or
   (as_capcode >= '2009290' and as_capcode <= '2009299')  then
*/
 OPEN c_cap;
 LOOP
  FETCH c_cap INTO ls_cap1,ls_cap2;
  EXIT WHEN c_cap%NOTFOUND;
  If as_capcode>=ls_cap1 and as_capcode<=ls_cap2 Then
    ai_respcode := -18;
    as_resptext := '不能使用公共地址码！';
    return;
  END IF;
 END LOOP;
 CLOSE c_cap;
    
-- end if;
  
post_sysid := 'D';   -- 1998/12/24  'C' --> 'D' by Lauhwa
post_actcode := 'O';
post_operator := as_userid;

OPEN c_channel;
FETCH c_channel INTO ls_channel;
if SQLCODE < 0 then 
    CLOSE c_channel;
    ai_respcode := -2;
    as_resptext := 'read channel table fail!';
    return;
end if;
CLOSE c_channel;

if Length(ls_channel) <> 4 then
    ai_respcode := -3;
    as_resptext := 'Length(ls_channel) <> 4!';
    return;
end if;

--ls_capcode := '000' || as_capcode;
ls_capcode := RPAD(as_capcode, 10, ' ');
ls_content := RPAD(as_content, 400); -- 97.12.19 40->200 98.11.26 200->400

-- default: PagerType: ' 6':number, ' 9':chinese, flex: 'D'='77', 'C'='76'
--          ToneType: 'B', RptType: '01'
SELECT freq_type INTO ls_freq_type FROM freq WHERE freq = as_freq;
if ls_freq_type = 'F' then -- flex freq
   if as_pager_class = 'C' then
      ls_pager_code := '76';
      ls_channel := '8518';	
   else
      ls_pager_code := '70';
      ls_channel := '8518';
   end if;
-- MODIFY BY CONY CHEN AT 1999.09.29 ADD ls_channel := '8518' AND ls_pager_code := '70' NOT '77'
else
   if as_pager_class = 'C' then
      ls_pager_code := ' 9';
   else
      ls_pager_code := ' 6';
   end if;
end if;

-- add by Lauhwa at 1998/11/26 for Flex
--if ls_pager_code = '76' then
--   ls_channel := '8518';
--end if;

post_content := ls_channel || ls_pager_code || 
                ls_capcode || 'B' || '01' || ls_content;
post_cont_out := '';
post_respcode := '  ';
post_resp_out := '  ';
post_pagerid := substrb(ls_channel,2,3) || substrb(ls_capcode,4,7);

post_tran(post_sysid, post_actcode, post_pagerid, post_operator,
          post_content, post_respcode, post_cont_out, post_resp_out );

if post_resp_out = '00' then
    /* pony+ 98.04.10 loging */
    INSERT INTO post_page_capcode_log VALUES (
      sysdate, as_userid, as_freq, as_capcode, as_content);
    COMMIT;
    ai_respcode := 0;
    as_resptext := '';
    return;
else
   ai_respcode := -4;
   as_resptext := 'Async Hook Error, error code = ' || post_resp_out;
   return;
end if;
END;
/
/*@sp_postm*/
