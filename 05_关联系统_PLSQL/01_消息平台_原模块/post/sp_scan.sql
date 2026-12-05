-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    SP_SCAN    Created by: Pony 97.04.08 
* 97.04.12:  add scan monitor
***********************************************/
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

CREATE OR REPLACE PROCEDURE sp_scan(
      as_stnid         IN VARCHAR2,
      as_pageno_begin  IN VARCHAR2,
      as_pageno_end    IN VARCHAR2,
      as_resptext      OUT VARCHAR2,
      ai_respcode      OUT NUMBER
) IS
ls_stnid 	VARCHAR2(4);
ll_pageno_begin NUMBER(8);
ll_pageno_end   NUMBER(8);
ll_pageno       NUMBER(8);
ls_pageno       VARCHAR2(8);
li_respcode     NUMBER(4);
ls_resptext     VARCHAR2(100);
ls_debug        VARCHAR2(100);
li_len          NUMBER(1);
ls_stn_type     VARCHAR2(2);
ls_sysid        VARCHAR2(1);
ls_pagerid      VARCHAR2(15);
ls_cont_out     VARCHAR2(800);
ls_resp_out     VARCHAR2(2);
li_check_respcode NUMBER(10);
ls_check_resptext VARCHAR2(100);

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
  ls_stnid := as_stnid;
  ll_pageno_begin := TO_NUMBER(as_pageno_begin);
  ll_pageno_end   := TO_NUMBER(as_pageno_end);
  UPDATE scan_mon SET scan_date = sysdate, success = 0, fail = 0;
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
  
  ls_debug := 'Select stn, stn_id='||ls_stnid||'.';
  SELECT stn_type, len 
    INTO ls_stn_type, li_len
    FROM stn
    WHERE stn_id = ls_stnid;
  
  ls_debug := 'Begin to loop...';
  FOR ll_pageno IN ll_pageno_begin..ll_pageno_end LOOP 
    
    ls_debug := 'ls_pageno := TO_CHAR(ll_pageno);';
    ls_pageno := TO_CHAR(ll_pageno);  
    
    if ls_stn_type = 'V' then 
      ls_debug := 'stn_type = V...';
      ls_pagerid := RPAD(ls_stnid || SubStr(ls_pageno, 1, li_len), 4) ||
                     LPAD(SubStr(ls_pageno, li_len+1, 
                                 Length(ls_pageno) - li_len), 6, '0'); 
    else
       ls_debug := 'stn_type <> V...';
       ls_pagerid := RPAD(ls_stnid, 4) || LPAD(ls_pageno, 6, '0');
    end if;
    ls_debug := 'post_tran()...';
    post_tran(ls_sysid, 'R', ls_pagerid, 'SCAN', 
              '  ', 'AA', ls_cont_out, ls_resp_out);
    if ls_resp_out = '00' then
       ls_debug := 'sp_check()...';
       sp_check(ls_pagerid, ls_cont_out, li_check_respcode, ls_check_resptext);
       if li_check_respcode = 0 then
          UPDATE scan_mon SET pagerid = ls_pagerid, success = success + 1;
          COMMIT;
       else
          UPDATE scan_mon SET pagerid = ls_pagerid, fail = fail + 1;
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
