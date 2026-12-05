-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
 SP_STNID
 Created by: Pony  98.01.05
 History:
 97.12.12 this procedure is used by sp_async.sql,
          sp_postm.sql, sp_postw.sql, sp_postd.sql, sp_postr.sql 
          to return the pager_id, reg_pag_sys, post_sysid
 Example: 'C'+'229138' -> 'C22 009138', 'SZ4', 'D', '11'
	  'C'+'66999'  -> 'C0  066999', 'SZ3', 'C', '11'
	  'C'+'1234'   -> 'C0  001234', 'SZ3', 'C', '11'
	  'C'+'421234' -> 'C4  021234', 'SZ3', 'C', '11'
 	  'C'+'823333' -> 'C82 003333', 'SZ3', 'C', '11'
 98.03.23 fix the bug stn_id ='F', page_no = 70868, should add '0' before
 98.08.14 for 99018(D8)/99019(D9)
 98.10.27 for 95800
 98.11.11 for station 'D5'
***********************************************/
CREATE OR REPLACE PROCEDURE sp_stnid(
      as_stnid  	IN  VARCHAR2,
      as_pageno 	IN  VARCHAR2,
      as_pagerid	OUT VARCHAR2,
      as_reg_pag_sys 	OUT VARCHAR2,
      as_post_sysid  	OUT VARCHAR2,
      as_stn_type	OUT VARCHAR2,
      ai_respcode 	OUT NUMBER,
      as_resptext 	OUT VARCHAR2
) IS

ls_pagerid	 VARCHAR2(15);
ls_reg_pag_sys	 VARCHAR2(4);
ls_post_sysid    VARCHAR2(2);

ls_stnid	 VARCHAR2(4);
ls_pageno	 VARCHAR2(8);
ls_stn_type	 VARCHAR2(4);
li_len		 NUMBER(2);
ls_stratus_stnid VARCHAR2(4);
ls_s1            VARCHAR2(6);
ls_s2            VARCHAR2(6);

BEGIN

ls_stnid := as_stnid;
ls_pageno := as_pageno;

SELECT stn_type, len 
   INTO ls_stn_type, li_len 
   FROM stn
   WHERE stn_id = ls_stnid;

if ls_stn_type = 'V' then  -- virtual station
   if ls_stnid = 'C' and to_number(ls_pageno) < 100000 then
      ls_pagerid := 'C0  ' || LPAD(ls_pageno, 6, '0');
      ls_stratus_stnid := 'C0'; -- 98.01.05+
   elsif ls_stnid = 'C' and to_number(ls_pageno) >= 400000 and
         to_number(ls_pageno) < 500000 then
      ls_pagerid := 'C4  ' || LPAD(SubStrb(ls_pageno, 2, 5), 6, '0');
      ls_stratus_stnid := 'C4'; -- 98.01.05+
   -- pony+ 98.2.5
   elsif ls_stnid = 'E' then
      ls_s1 := SubStr(ls_pageno, 1, 1);
      ls_s2 := SubStr(ls_pageno, 2, 5);
      if ls_s1 = '2' then
         ls_pagerid := '5503' || '0' || ls_s2;
         ls_stratus_stnid := 'E2';
      elsif ls_s1 = '4' then
         ls_pagerid := '5533' || '0' || ls_s2;
         ls_stratus_stnid := 'E4';
      elsif ls_s1 = '6' then
         ls_pagerid := '5510' || '0' || ls_s2;
         ls_stratus_stnid := 'E6';
      elsif ls_s1 = '8' then
         ls_pagerid := '5518' || '0' || ls_s2;
         ls_stratus_stnid := 'E8';
      end if;
    -- Windy+ 2000/01/06
   elsif ls_stnid='H2' then
      ls_pagerid := 'H272'||LPAD(SubStr(ls_pageno,4),6,'0');
      ls_stratus_stnid := 'H272';
   else
      if ls_stnid = 'F' and length(ls_pageno) < 6 then
         ls_pageno := LPAD(ls_pageno, 6, '0'); --pony+98.03.23,3.26
      end if;
      -- add by Lauhwa at 98/10/27 for '95800'
      if ls_stnid = 'H' and length(ls_pageno) < 7 then
        ls_pageno := LPAD(ls_pageno, 7, '0');
      end if;
      if ls_stnid = 'X' then  -- Modified by lauhwa 1999/06/09
         ls_pagerid := RPAD('I' || SubStr(ls_pageno, 1, li_len), 4) ||
           LPAD(SubStr(ls_pageno, li_len+1, Length(ls_pageno) - li_len),
           6, '0');
         --added by kooni at 99/6/4 for car security
          ls_stratus_stnid := ls_stnid || substr(ls_pagerid, 2, 2) ;
      else
         ls_pagerid := RPAD(ls_stnid || SubStr(ls_pageno, 1, li_len), 4) ||
           LPAD(SubStr(ls_pageno, li_len+1, Length(ls_pageno) - li_len),
           6, '0');
         ls_stratus_stnid := ls_stnid || SubStr(ls_pageno, 1, li_len); --98.01.05+
      end if ;
   end if;
elsif ls_stnid = 'D8' or ls_stnid = 'D9' or ls_stnid = 'D6' or ls_stnid='D5' then 
   -- Pony + 98.08.14 for 99018(D8)/99019(D9)/99016(D6)
   ls_pagerid := '9901' || Substrb(ls_stnid, 2, 1) || ls_pageno;
   ls_stratus_stnid := '9901';

else -- normal station
   ls_pagerid := RPAD(ls_stnid, 4) || LPAD(ls_pageno, 6, '0');
   ls_stratus_stnid := ls_stnid; --98.01.05+
end if;

SELECT async_code, stn.reg_pag_sys 
   INTO ls_post_sysid, ls_reg_pag_sys
   FROM reg_pag_sys, stn
   WHERE reg_pag_sys.reg_pag_sys = stn.reg_pag_sys AND
         stn.stn_id = ls_stratus_stnid and async_code is not null; -- 98.01.05-+
if ls_post_sysid is null then
   ai_respcode := -101;
   as_resptext := 'Invalid post_sysid:' || ls_post_sysid;
   return;
end if;

-- test by lauhwa 1999/11/05
/*
if ls_stnid = 'H' and ls_pageno = '1238341' then
  ls_post_sysid='Z';
end if;
*/

-- joan added at 1998.8.18
if ls_stnid <> 'D8' and ls_stnid <> 'D9' and ls_stnid <> 'D6' and ls_stnid <> 'D5' then 
SELECT stn_type 
   INTO ls_stn_type 
   FROM stn
   WHERE stn_id = ls_stratus_stnid;
end if;

if ls_stn_type = '20' then  -- add by lauhwa 1999/05/21 
   ls_pagerid := ls_stnid || ls_pageno;
end if;

as_pagerid 	:= ls_pagerid;
as_reg_pag_sys  := ls_reg_pag_sys;
as_post_sysid   := ls_post_sysid;
as_stn_type     := ls_stn_type;

ai_respcode := 0;
as_resptext := '';
return;


EXCEPTION
   WHEN OTHERS THEN
      ai_respcode := SQLCODE;
      as_resptext := 'sp_stnid() exception';
END;
/
alter procedure sp_stntype compile;
--@sp_async.sql


