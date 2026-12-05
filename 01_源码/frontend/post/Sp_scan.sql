-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    SP_SCAN    Created by: Pony 97.04.08 
* 97.04.12:  add scan monitor
* 99.01.06 using sp_stnid.sql to change stn (jonson)
***********************************************/
/*
drop table scan_mon cascade constraint;
create table scan_mon(
   scan_date DATE,
   pagerid   VARCHAR2(10),
   success   NUMBER(8),
   fail      NUMBER(8)
);
insert into scan_mon values(sysdate, '', 0, 0);
commit;

drop table scan_log cascade constraint;
create table scan_log(
  scan_date DATE,
  pagerid   VARCHAR2(10),
  respcode  NUMBER(6),
  resptext  VARCHAR2(100)
);
*/

CREATE OR REPLACE PROCEDURE sp_scan(
      as_scanorder     IN NUMBER, 
      as_stnid         IN VARCHAR2,
      as_pageno_begin  IN VARCHAR2,
      as_pageno_end    IN VARCHAR2,
      as_resptext      OUT VARCHAR2,
      ai_respcode      OUT NUMBER
) IS
li_scanorder    NUMBER(5);
ls_stnid 	VARCHAR2(4);
ll_pageno_begin NUMBER(8);
ll_pageno_end   NUMBER(8);
ll_pageno       NUMBER(8);
ls_pageno       VARCHAR2(8);
li_respcode     NUMBER(4);
ls_resptext     VARCHAR2(100);
ls_debug        VARCHAR2(1000);
li_len          NUMBER(1);
ls_stn_type     VARCHAR2(2);
ls_sysid        VARCHAR2(1);
ls_pagerid      VARCHAR2(15);
ls_cont_out     VARCHAR2(800);
ls_resp_out     VARCHAR2(2);
li_check_respcode NUMBER(10);
ls_check_resptext VARCHAR2(100);
ls_stnid_resptext VARCHAR2(100);
li_stnid_respcode NUMBER;
ls_temp           VARCHAR2(100);

BEGIN


-- decode as_content
--- 40+40+2+10+10+10+8+2+32+8+8+256+8+1+1+8 + 1...
--- name    capcode             chan      pw  status
--- 1...    83...               171...    437.446...
  if as_pageno_end < as_pageno_begin then
     as_resptext := 'as_pageno_end must >= as_pageno_begin !';
     ai_respcode := -1;
     return;
  end if;

  ls_debug := 'init...';
  li_scanorder := as_scanorder;
  ls_stnid := as_stnid;
  ll_pageno_begin := TO_NUMBER(as_pageno_begin);
  ll_pageno_end   := TO_NUMBER(as_pageno_end);
  COMMIT;

  ls_debug := 'check...';
  if ll_pageno_begin <= 0 or ll_pageno_end <= 0 then
     as_resptext := 'pageno_begin <= 0 or pageno_end <= 0 !';
     ai_respcode := -1;
     return;
  end if;

  ls_debug := 'Select async_code from reg_pag_sys, stn... as_stnid=' || 
              as_stnid;
  SELECT reg_pag_sys.async_code 
    INTO ls_sysid 
    FROM reg_pag_sys, stn 
    WHERE reg_pag_sys.reg_pag_sys = stn.reg_pag_sys AND
          stn.stn_id = ls_stnid;
  if ls_sysid < 'A' or ls_sysid > 'E' then
     as_resptext := 'Invalid sysid:' || ls_sysid;
     ai_respcode := -101;
     return;
  end if;    
 
  ls_debug := 'Begin to loop...';
  FOR ll_pageno IN ll_pageno_begin..ll_pageno_end LOOP 
    
    ls_debug := 'ls_pageno := TO_CHAR(ll_pageno);';
    ls_pageno := TO_CHAR(ll_pageno);  
    -- 99.01.06 Jonson +
    sp_stnid(ls_stnid, ls_pageno,ls_pagerid,ls_temp,ls_temp,ls_temp,
         li_stnid_respcode, ls_stnid_resptext);
    if li_stnid_respcode <> 0 then
        ai_respcode := li_stnid_respcode;
        as_resptext := ls_stnid_resptext;
        return;
    end if;
    UPDATE scan_schedule
        SET scanning_no = ls_pageno
               WHERE scan_order = li_scanorder;
    COMMIT;
    ls_debug := 'begin call post_tran(' || ls_sysid || ',' || ls_pagerid || ',...)';
    post_tran(ls_sysid, 'R', ls_pagerid, 'SCAN', 
              '  ', 'AA', ls_cont_out, ls_resp_out);
    ls_debug := 'end of call post_tran';
    if length(ls_resp_out) <= 0 then
       ls_debug := 'ls_resp_out is null!';
    end if;
    if ls_resp_out = '00' then
       ls_debug := 'begin of call sp_check' || ls_cont_out;
       if length(ls_pagerid) = 0 then 
          ls_debug := 'ls_pagerid is null!';
       end if;
       sp_check(ls_stnid,ls_pageno,ls_pagerid, ls_cont_out, li_check_respcode, ls_check_resptext);
       ls_debug := 'end of call sp_check';
       if li_check_respcode = 0 then
          UPDATE scan_schedule SET success = success + 1
		WHERE scan_order = li_scanorder;
          COMMIT;
       else
          UPDATE scan_schedule SET fail = fail + 1
		WHERE scan_order = li_scanorder;
          INSERT INTO scan_log VALUES(
             sysdate, ls_pagerid, li_check_respcode, ls_check_resptext);
          COMMIT;
       end if;
    end if; 

  END LOOP;

  EXCEPTION
    WHEN NO_DATA_FOUND then
      ai_respcode := SQLCODE;
      as_resptext := ls_debug;
      return;
    WHEN OTHERS then
      ai_respcode := SQLCODE;
      as_resptext := 'exception others' || 'debug=' || 
                     ls_debug || ls_check_resptext;
      return;

END;
/
