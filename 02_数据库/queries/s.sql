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

ls_pagerid	 VARCHAR2(10);
ls_reg_pag_sys	 VARCHAR2(4);
ls_post_sysid    VARCHAR2(2);

ls_stnid	 VARCHAR2(4);
ls_pageno	 VARCHAR2(8);
ls_stn_type	 VARCHAR2(4);
li_len		 NUMBER(2);
ls_stratus_stnid VARCHAR2(4);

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
   else
      ls_pagerid := RPAD(ls_stnid || SubStr(ls_pageno, 1, li_len), 4) ||
           LPAD(SubStr(ls_pageno, li_len+1, Length(ls_pageno) - li_len),
           6, '0');
      ls_stratus_stnid := ls_stnid || SubStr(ls_pageno, 1, li_len); --98.01.05+
   end if;
else -- normal station
   ls_pagerid := RPAD(ls_stnid, 4) || LPAD(ls_pageno, 6, '0');
   ls_stratus_stnid := ls_stnid; --98.01.05+
end if;

SELECT async_code 
   INTO ls_post_sysid
   FROM reg_pag_sys, stn
   WHERE reg_pag_sys.reg_pag_sys = stn.reg_pag_sys AND
         stn.stn_id = ls_stratus_stnid; -- 98.01.05-+
if ls_post_sysid is null then
   ai_respcode := -101;
   as_resptext := 'Invalid post_sysid:' || ls_post_sysid;
   return;
end if;

SELECT stn_type 
   INTO ls_stn_type 
   FROM stn
   WHERE stn_id = ls_stratus_stnid;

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
rem @sp_async.sql
rem @sp_postd.sql
rem @sp_postr.sql



